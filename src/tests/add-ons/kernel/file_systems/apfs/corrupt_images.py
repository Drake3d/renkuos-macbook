#!/usr/bin/env python3
# Copyright 2026, RenkuOS contributors.
# Distributed under the terms of the MIT License.
# SPDX-License-Identifier: MIT
#
# Damages APFS images in known ways (with valid checksums, so that the damage
# reaches the code behind the checksum test) and at random, and lets
# apfs_shell read them. The driver must refuse the damage: no crash, no
# sanitizer report, no endless loop.
#
#   corrupt_images.py <apfs_shell> <image folder> [random runs [seed]]
#
# The folder holds the images of make_test_images.sh. Build apfs_shell with
# -fsanitize=address,undefined to see reads outside a buffer, with
# -fno-sanitize=pointer-overflow for lzfse/: Apple's decoder steps back from a
# pointer by adding wrapped unsigned offsets, also for intact files. The
# images themselves are not changed.

import os
import random
import re
import shutil
import struct
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

BS = 4096
TIMEOUT = 60


def checksum(block):
    low = high = 0
    for word in struct.unpack('<%dI' % ((BS - 8) // 4), block[8:BS]):
        low = (low + word) % 0xffffffff
        high = (high + low) % 0xffffffff
    first = 0xffffffff - (low + high) % 0xffffffff
    return struct.pack('<II', first,
        0xffffffff - (low + first) % 0xffffffff)


class Image:
    def __init__(self, path):
        with open(path, 'rb') as f:
            self.data = bytearray(f.read())
        self.touched = set()
        self.path = path
        count = len(self.data) // BS
        # Blocks by object type, for the newest version of each object.
        self.nodes = []
        self.supers = []
        self.volumes = []
        for n in range(count):
            block = self.block(n)
            oid, xid, kind, sub = struct.unpack_from('<QQII', block, 8)
            kind &= 0xffff
            if kind not in (1, 2, 3, 13) or not any(block[:8]):
                continue
            if checksum(block) != bytes(block[:8]):
                continue
            if kind == 1:
                self.supers.append((xid, n))
            elif kind == 13:
                self.volumes.append((xid, n))
            else:
                self.nodes.append((xid, oid, n, kind, sub & 0xffff))
        self.supers.sort()
        self.volumes.sort()
        newest = {}
        for node in sorted(self.nodes):
            newest[(node[1], node[4])] = node
        self.files = []
        self.live = sorted(newest.values(), key=lambda node: node[2])

        for n, i, k, kl, v, vl in self.records(8):
            size, at = struct.unpack_from('<QQ', self.block(n), v)
            self.files += range(at, at + min(size // BS, 2))

    def block(self, n):
        self.touched.add(n)
        return memoryview(self.data)[n * BS:(n + 1) * BS]

    def put(self, n, offset, form, *values):
        struct.pack_into('<' + form, self.data, n * BS + offset, *values)
        self.seal(n)

    def seal(self, n):
        self.block(n)[:8] = checksum(self.block(n))

    def fs_nodes(self):
        return [node[2] for node in self.live if node[4] == 14]

    def entries(self, n):
        # Yields (index, key, key length, value, value length), as offsets in
        # the block, of a node with variable-size entries.
        block = self.block(n)
        flags, _, count, start, length = struct.unpack_from('<HHIHH', block,
            32)
        if flags & 4:
            return
        table = 56 + start
        end = BS - (40 if flags & 1 else 0)
        for i in range(count):
            k, kl, v, vl = struct.unpack_from('<HHHH', block, table + i * 8)
            yield i, table + length + k, kl, end - v, vl

    def records(self, kind):
        for n in self.fs_nodes():
            block = self.block(n)
            if struct.unpack_from('<H', block, 34)[0] != 0:
                continue
            for i, k, kl, v, vl in self.entries(n):
                if struct.unpack_from('<Q', block, k)[0] >> 60 == kind:
                    yield n, i, k, kl, v, vl

    def inner(self):
        return [n for n in self.fs_nodes()
            if struct.unpack_from('<H', self.block(n), 34)[0] > 0]


def each_super(image, change):
    # Block zero and every checkpoint.
    for _, n in image.supers:
        change(n)


# Every function below damages one image, or returns False if it has nothing
# to damage.

def key_size(image):
    for _, _, n, kind, sub in image.live:
        if kind == 2 and sub == 11:
            image.put(n, BS - 40 + 8, 'I', 0xfffffff0)

def root_flag_on_child(image):
    for _, _, n, kind, sub in image.live:
        if kind == 3:
            flags = struct.unpack_from('<H', image.block(n), 32)[0]
            struct.pack_into('<I', image.data, n * BS + 24, 2)
            struct.pack_into('<IIII', image.data, (n + 1) * BS - 40, 0, BS,
                0xfffffff0, 0xfffffff0)
            image.put(n, 32, 'H', flags | 1)

def checkpoint_length(image):
    _, n = image.supers[-1]
    for _, n in image.supers:
        if n != 0:
            image.put(n, 104, 'I', 0x7fffffff)
            image.put(n, 140, 'I', 0x30000000)

def checkpoint_area(image):
    each_super(image, lambda n: image.put(n, 104, 'I', 0x7ffffff0))

def grown_container(image):
    for _, n in image.supers:
        image.put(n, 40, 'Q', 16 if n == 0 else 1 << 40)

def too_many_blocks(image):
    each_super(image, lambda n: image.put(n, 40, 'Q', (1 << 63) + 5))

def volume_name(image):
    for _, n in image.volumes:
        image.block(n)[704:BS] = b'A' * (BS - 704)
        image.seal(n)

def short_keys(image):
    for n in image.fs_nodes():
        for i, k, kl, v, vl in list(image.entries(n)):
            start = 56 + struct.unpack_from('<H', image.block(n), 40)[0]
            struct.pack_into('<HH', image.data, n * BS + start + i * 8,
                BS - 40 - (k - kl) % 8 - (k - i) % 64, 2)
        image.seal(n)

def extent_address(value):
    def change(image):
        found = False
        for n, i, k, kl, v, vl in list(image.records(8)):
            image.put(n, v + 8, 'Q', value)
            found = True
        return found
    return change

def extent_length(image):
    for n, i, k, kl, v, vl in list(image.records(8)):
        image.put(n, v, 'Q', 0x00fffffffffff000)

def missing_nodes(image):
    if not image.inner():
        return False
    for n in image.inner():
        for i, k, kl, v, vl in list(image.entries(n)):
            if i > 0:
                image.put(n, v, 'Q', 0x0123456789)

def repeated_children(step):
    # Makes every link after one into a large directory lead back to the same
    # leaves: to one leaf (step 1), or to several in turn.
    def change(image):
        live = {node[1]: node[2] for node in image.live if node[4] == 14}
        for n in image.inner():
            entries = list(image.entries(n))
            children = [struct.unpack_from('<Q', image.block(n), e[3])[0]
                for e in entries]
            for at, child in enumerate(children):
                types = {struct.unpack_from('<Q', image.block(live[child]),
                    e[1])[0] >> 60 for e in image.entries(live[child])} \
                    if child in live else set()
                if types == {9} and at + step < len(children):
                    for i in range(at + step, len(entries)):
                        image.put(n, entries[i][3], 'Q',
                            children[at + (i - at) % step])
                    return True
        return False
    return change


def inode_field(offset, form, value, mask=False):
    def change(image):
        for n, i, k, kl, v, vl in list(image.records(3)):
            mode = struct.unpack_from('<H', image.block(n), v + 80)[0]
            if mode & 0o170000 != 0o100000:
                continue
            old = struct.unpack_from('<' + form, image.block(n), v + offset)[0]
            image.put(n, v + offset, form, old | value if mask else value)
    return change

def file_size(image):
    for n, i, k, kl, v, vl in list(image.records(3)):
        block = image.block(n)
        count = struct.unpack_from('<H', block, v + 92)[0]
        data = v + 96 + count * 4
        for f in range(count):
            kind, _, size = struct.unpack_from('<BBH', block, v + 96 + f * 4)
            if kind == 8:
                image.put(n, data, 'Q', (1 << 64) - 5)
            data += (size + 7) & ~7

def attribute_streams(image):
    found = False
    for n, i, k, kl, v, vl in list(image.records(4)):
        if struct.unpack_from('<H', image.block(n), v)[0] & 1:
            image.put(n, v + 12, 'Q', (1 << 64) - 4096)
            found = True
    return found

def decmpfs(form, offset, *values, only=None):
    def change(image):
        found = False
        for n, i, k, kl, v, vl in list(image.records(4)):
            at = image.block(n)
            if bytes(at[v + 4:v + 8]) != b'fpmc':
                continue
            if only and struct.unpack_from('<I', at, v + 8)[0] not in only:
                continue
            image.put(n, v + 4 + offset, form, *values)
            found = True
        return found
    return change

def decmpfs_data(kind, data, size=4096):
    # Replaces the contents of attributes kept in a stream of their own.
    data = struct.pack('<4sIQ', b'fpmc', kind, size) + data
    def change(image):
        blocks = {}
        for n, i, k, kl, v, vl in image.records(8):
            stream = struct.unpack_from('<Q', image.block(n), k)[0]
            start = struct.unpack_from('<Q', image.block(n), k + 8)[0]
            if start == 0:
                blocks[stream & (1 << 60) - 1] = struct.unpack_from('<Q',
                    image.block(n), v + 8)[0]
        found = False
        for n, i, k, kl, v, vl in list(image.records(4)):
            at = image.block(n)
            if bytes(at[k + 10:k + kl]) != b'com.apple.decmpfs\0' \
                    or struct.unpack_from('<H', at, v)[0] & 1 == 0:
                continue
            block = blocks[struct.unpack_from('<Q', at, v + 4)[0]]
            image.block(block)[:len(data)] = data
            image.put(n, v + 12, 'Q', len(data))
            found = True
        return found
    return change


def volume_flag(bit):
    def change(image):
        for _, n in image.volumes:
            old = struct.unpack_from('<Q', image.block(n), 56)[0]
            image.put(n, 56, 'Q', old | bit)
    return change


def bvx1():
    # An uncompressed LZFSE header whose payload sizes wrap around in 32 bits.
    return b'bvx1' + struct.pack('<IIIIII', 4096, 0xffffffff, 4, 0xffffffff, 4,
        0xfffffff0) + bytes(600)


# name, image, damage, what the shell must print (or None)
CASES = [
    ('key size', 'attrs', key_size, 'damaged|cannot read'),
    ('root flag on a child', 'stress', root_flag_on_child, 'damaged'),
    ('checkpoint length', 'plain', checkpoint_length, 'no valid checkpoint'),
    ('checkpoint area', 'plain', checkpoint_area, 'bad checkpoint'),
    ('container grown', 'plain', grown_container, None),
    ('block count', 'plain', too_many_blocks, 'larger than the device'),
    ('volume name', 'plain', volume_name, 'mounted volume'),
    ('short keys', 'stress', short_keys, None),
    ('extent at 2^63', 'attrs', extent_address((1 << 63) - 1), 'bad extent'),
    ('extent at 2^51', 'attrs', extent_address(1 << 51), 'bad extent'),
    ('extent at -1', 'stress', extent_address((1 << 64) - 1), 'bad extent'),
    ('extent length', 'stress', extent_length, 'bad extent'),
    ('missing nodes', 'stress', missing_nodes, 'is missing'),
    ('one leaf repeated', 'stress', repeated_children(1), 'not in order'),
    ('three leaves repeated', 'stress', repeated_children(3), 'not in order'),
    ('negative size', 'stress', file_size, 'bad size'),
    ('attribute stream size', 'attrs', attribute_streams, None),
    ('dataless files', 'plain', inode_field(68, 'I', 0x40000000, True),
        'Error'),
    ('decmpfs size 2^47', 'comp', decmpfs('Q', 8, 1 << 47), 'Error'),
    ('decmpfs size 2^46', 'comp', decmpfs('Q', 8, (1 << 46) - 65536), 'Error'),
    ('decmpfs size 2^40', 'comp', decmpfs('Q', 8, 1 << 40), 'Error'),
    ('decmpfs size 2^20', 'comp', decmpfs('Q', 8, 1 << 20), 'Error'),
    ('decmpfs type', 'comp', decmpfs('I', 4, 99), 'not supported'),
    ('LZVN match first', 'comp',
        decmpfs_data(7, b'\xf0\xff' * 40 + b'\xff' * 16), 'damaged compressed'),
    ('LZFSE ends early', 'comp',
        decmpfs_data(11, b'bvxn' + struct.pack('<II', 4096, 2000) + b'\xe4abcd'),
        'damaged compressed'),
    ('LZFSE bvx1 sizes', 'comp', decmpfs_data(11, bvx1()),
        'damaged compressed'),
    ('sealed volume', 'plain', volume_flag(0x20), 'sealed volumes are not'),
    ('unfinished restore', 'plain', volume_flag(0x10), 'was not finished'),
    ('unknown feature', 'plain', volume_flag(1 << 40), 'newer driver'),
]


def clone(source, target):
    # Without copying the data, where the file system can.
    option = '-c' if sys.platform == 'darwin' else '--reflink=auto'
    if subprocess.run(['cp', option, source, target],
            stderr=subprocess.DEVNULL).returncode != 0:
        shutil.copyfile(source, target)


def list_files(shell, image, folder):
    # The files of an intact image, to read one by one: "cp -r" stops at the
    # first error.
    subprocess.run([shell, image.path], check=True,
        input=('cp -r /myfs/. :%s\nexit\n' % folder).encode(),
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    files = []
    for path, _, names in sorted(os.walk(folder)):
        files += [os.path.relpath(os.path.join(path, name), folder)
            for name in sorted(names)]
    return [name for name in files if ' ' not in name and name.isascii()][:40]


def run(shell, image, folder):
    path = os.path.join(folder, 'image')
    out = os.path.join(folder, 'out')
    os.mkdir(out)
    clone(image.path, path)
    with open(path, 'r+b') as f:
        for n in sorted(image.touched):
            f.seek(n * BS)
            f.write(image.data[n * BS:(n + 1) * BS])
    size = os.path.getsize(path)
    commands = ['ls /myfs', 'ls /myfs/many', 'cp -r /myfs/. :' + out]
    for i, name in enumerate(image.names):
        commands += ['cp /myfs/%s :%s/copy%d' % (name, out, i),
            'listattr /myfs/' + name]
    commands.append('exit\n')
    try:
        # Damage can turn a file into a huge one with a hole; copying it is
        # correct, but must not fill the disk.
        result = subprocess.run(['sh', '-c',
            'trap "" XFSZ; ulimit -f 1048576; exec "$0" "$1"', shell, path],
            timeout=TIMEOUT,
            input='\n'.join(commands).encode(),
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    except subprocess.TimeoutExpired:
        return 'TIMEOUT', ''
    text = result.stdout.decode('utf-8', 'replace')
    problem = re.search(r'ERROR: AddressSanitizer.*|runtime error: .*|PANIC.*'
        r'|panic.*', text)
    if problem:
        return 'FAIL ' + problem.group(0)[:110], text
    if result.returncode < 0:
        return 'CRASH signal %d' % -result.returncode, text
    if os.path.getsize(path) != size:
        return 'FAIL image changed', text
    return 'ok', text


def random_damage(image, rng):
    nodes = image.live
    blocks = [n for _, n in image.supers[-2:] + image.volumes[-2:]]
    if image.files and rng.random() < .4:
        # File contents, which have no checksum: compressed data.
        for _ in range(rng.choice((1, 5, 50))):
            at = rng.choice(image.files) * BS + min(
                int(rng.expovariate(1 / 300)), BS - 1)
            image.block(at // BS)[at % BS] = rng.randrange(256)
        return
    for _ in range(rng.choice((1, 2, 5, 20))):
        n = rng.choice(blocks) if rng.random() < .15 else rng.choice(nodes)[2]
        if rng.random() < .6:
            # Headers, tables and the tree information decide the most.
            offset = rng.choice((rng.randrange(8, 160),
                BS - rng.randrange(1, 41)))
        else:
            offset = rng.randrange(8, BS)
        offset = min(offset, BS - 8)
        kind = rng.randrange(4)
        block = image.block(n)
        if kind == 0:
            block[offset] ^= 1 << rng.randrange(8)
        elif kind == 1:
            block[offset] = rng.choice((0, 1, 0x7f, 0x80, 0xff))
        elif kind == 2:
            struct.pack_into('<I', block, offset, rng.choice((0, 0xffffffff,
                0x7fffffff, 0xfffffff0, rng.getrandbits(32))))
        else:
            struct.pack_into('<Q', block, offset, rng.choice((0, (1 << 64) - 1,
                (1 << 63) - 1, 1 << 51, rng.getrandbits(64))))
        image.seal(n)


def main():
    shell = os.path.abspath(sys.argv[1])
    folder = sys.argv[2]
    runs = int(sys.argv[3]) if len(sys.argv) > 3 else 0
    seed = int(sys.argv[4]) if len(sys.argv) > 4 else 1

    base = tempfile.mkdtemp(prefix='apfs-images-')
    try:
        images = {}
        for name in ('plain', 'attrs', 'comp', 'stress'):
            path = os.path.join(base, name + '.dmg')
            clone(os.path.join(folder, name + '.dmg'), path)
            images[name] = Image(path)
            images[name].names = list_files(shell, images[name],
                tempfile.mkdtemp(dir=base))
        return test(shell, images, runs, seed)
    finally:
        shutil.rmtree(base)


def test(shell, images, runs, seed):

    def copy_of(name):
        original = images[name]
        image = Image.__new__(Image)
        image.__dict__.update(original.__dict__)
        image.data = bytearray(original.data)
        image.touched = set()
        return image

    def one(job):
        kind, value = job
        work = tempfile.mkdtemp(prefix='apfs-corrupt-')
        try:
            if kind == 'case':
                name, base, change, expected = value
                image = copy_of(base)
                if change(image) is False:
                    return name, 'FAIL nothing to damage'
                result, text = run(shell, image, work)
                if result == 'ok' and expected is not None \
                        and not re.search(expected, text):
                    result = 'FAIL did not report "%s"' % expected
                return name, result
            rng = random.Random(value)
            base = rng.choice(('plain', 'attrs', 'comp'))
            image = copy_of(base)
            random_damage(image, rng)
            return 'random %d (%s)' % (value, base), run(shell, image, work)[0]
        finally:
            shutil.rmtree(work)

    jobs = [('case', case) for case in CASES] \
        + [('random', seed * 1000000 + i) for i in range(runs)]
    failed = 0
    with ThreadPoolExecutor(max(1, (os.cpu_count() or 2) - 2)) as pool:
        for name, result in pool.map(one, jobs):
            if result != 'ok':
                failed += 1
            if result != 'ok' or not name.startswith('random'):
                print('%-28s %s' % (name, result), flush=True)
    print('%d cases and %d random runs, %d failed'
        % (len(CASES), runs, failed))
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())

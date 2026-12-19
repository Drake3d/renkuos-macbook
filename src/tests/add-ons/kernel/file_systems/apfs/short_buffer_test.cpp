/*
 * Copyright 2026, RenkuOS contributors.
 * Distributed under the terms of the MIT License.
 * SPDX-License-Identifier: MIT
 *
 * Reads a symlink into buffers that are too small, and a file into memory that
 * cannot be written. Both used to kill a userlandfs server, so the test checks
 * that the volume still answers afterwards.
 *
 * usage: short_buffer_test <symlink, target at least 2 bytes> <non-empty file>
 */


#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>

#include <syscalls.h>


static int sFailures;


static void
check(bool ok, const char* what)
{
	printf("%s: %s\n", ok ? "ok" : "FAILED", what);
	if (!ok)
		sFailures++;
}


int
main(int argc, char** argv)
{
	if (argc != 3) {
		fprintf(stderr, "usage: %s <symlink> <file>\n", argv[0]);
		return 1;
	}

	char whole[B_PATH_NAME_LENGTH];
	size_t length = sizeof(whole);
	status_t status = _kern_read_link(AT_FDCWD, argv[1], whole, &length);
	if (status != B_OK || length < 2 || length > sizeof(whole)) {
		fprintf(stderr, "cannot read %s: %s\n", argv[1], strerror(status));
		return 1;
	}

	const size_t sizes[] = { 1, length / 2, length - 1, length };
	for (size_t i = 0; i < sizeof(sizes) / sizeof(sizes[0]); i++) {
		char part[B_PATH_NAME_LENGTH];
		memset(part, '#', sizeof(part));
		size_t size = sizes[i];
		status = _kern_read_link(AT_FDCWD, argv[1], part, &size);
		check(status == B_OK && size == length, "whole length returned");
		check(memcmp(part, whole, sizes[i]) == 0 && part[sizes[i]] == '#',
			"buffer filled, and no more");
	}

	void* readOnly = mmap(NULL, B_PAGE_SIZE, PROT_READ,
		MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
	int file = open(argv[2], O_RDONLY);
	if (readOnly == MAP_FAILED || file < 0) {
		fprintf(stderr, "cannot prepare: %s\n", strerror(errno));
		return 1;
	}
	check(read(file, readOnly, B_PAGE_SIZE) < 0,
		"read into read-only memory fails");
	close(file);

	// Any request now would have met a server still waiting for its receipt.
	struct stat stat;
	for (int i = 0; i < 20; i++) {
		size_t size = sizeof(whole);
		if (lstat(argv[1], &stat) != 0
			|| _kern_read_link(AT_FDCWD, argv[1], whole, &size) != B_OK) {
			check(false, "volume still answers");
			return 1;
		}
	}
	check(true, "volume still answers");
	return sFailures == 0 ? 0 : 1;
}

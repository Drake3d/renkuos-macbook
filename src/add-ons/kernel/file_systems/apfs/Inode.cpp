/*
 * Copyright 2026, RenkuOS contributors.
 * Distributed under the terms of the MIT License.
 * SPDX-License-Identifier: MIT
 *
 * Inodes, file data and directories.
 * Source: Apple File System Reference, revision 2020-06-22: "File-System
 * Objects" (j_key_t, j_inode_val_t, j_drec_hashed_key_t, j_drec_val_t,
 * j_xattr_key_t, j_xattr_val_t), "File-System Constants", "Data Streams"
 * (j_file_extent_key_t, j_file_extent_val_t, j_dstream_t), "Extended
 * Fields" (xf_blob_t, x_field_t: data follows the x_field_t array, each
 * item aligned to 8 bytes).
 */


#include "Inode.h"

#include "BTree.h"
#include "Container.h"
#include "Decmpfs.h"
#include "Unicode.h"
#include "Volume.h"



// Longest file-system key: a hashed directory entry with a 1023-byte name
// (10-bit length) after its 12-byte header.
static const size_t kMaxKeyLength = 12 + 1024;


static status_t
copy_to_buffer(void* to, const void* from, size_t length)
{
#ifndef FS_SHELL
	if (IS_USER_ADDRESS(to))
		return user_memcpy(to, from, length);
#endif
	memcpy(to, from, length);
	return B_OK;
}


static status_t
fill_buffer_with_zeros(void* to, size_t length)
{
#ifndef FS_SHELL
	if (IS_USER_ADDRESS(to))
		return user_memset(to, 0, length);
#endif
	memset(to, 0, length);
	return B_OK;
}


int
apfs_compare_j_key(const void* _key, uint16 keyLength, const void* _target,
	void* /*context*/)
{
	if (keyLength < sizeof(apfs_j_key))
		return -1;

	const apfs_j_key* key = (const apfs_j_key*)_key;
	const apfs_j_key* target = (const apfs_j_key*)_target;

	if (key->ObjectID() != target->ObjectID())
		return key->ObjectID() < target->ObjectID() ? -1 : 1;
	if (key->Type() != target->Type())
		return key->Type() < target->Type() ? -1 : 1;
	return keyLength > sizeof(apfs_j_key) ? 1 : 0;
}


int
apfs_compare_file_extent_key(const void* _key, uint16 keyLength,
	const void* _target, void* context)
{
	if (keyLength < sizeof(apfs_j_key))
		return -1;
	int result = apfs_compare_j_key(_key, sizeof(apfs_j_key), _target,
		context);
	if (result != 0)
		return result;
	if (keyLength < sizeof(apfs_j_file_extent_key))
		return -1;

	const apfs_j_file_extent_key* key = (const apfs_j_file_extent_key*)_key;
	const apfs_j_file_extent_key* target
		= (const apfs_j_file_extent_key*)_target;
	if (key->LogicalAddress() != target->LogicalAddress())
		return key->LogicalAddress() < target->LogicalAddress() ? -1 : 1;
	return 0;
}


//!	Orders keys that hold a 16-bit name length and a name after the j_key_t.
static int
order_names(const uint8* a, uint16 aLength, const uint8* b, uint16 bLength)
{
	const size_t kNameOffset = sizeof(apfs_j_key) + sizeof(uint16);
	if (aLength < kNameOffset || bLength < kNameOffset)
		return 1;

	aLength -= kNameOffset;
	bLength -= kNameOffset;
	int result = memcmp(a + kNameOffset, b + kNameOffset,
		aLength < bLength ? aLength : bLength);
	if (result != 0)
		return result;
	return (int)aLength - (int)bLength;
}


static int
order_fs_keys(const uint8* a, uint16 aLength, const uint8* b, uint16 bLength,
	bool hashedNames)
{
	// A key without a whole j_key_t has no place in the tree.
	if (aLength < sizeof(apfs_j_key) || bLength < sizeof(apfs_j_key))
		return 1;

	int result = apfs_compare_j_key(a, sizeof(apfs_j_key), b, NULL);
	if (result != 0)
		return result;

	switch (((const apfs_j_key*)a)->Type()) {
		case APFS_TYPE_FILE_EXTENT:
			if (bLength < sizeof(apfs_j_file_extent_key))
				return 1;
			return apfs_compare_file_extent_key(a, aLength, b, NULL);

		case APFS_TYPE_XATTR:
			return order_names(a, aLength, b, bLength);

		case APFS_TYPE_DIR_REC:
		{
			if (!hashedNames)
				return order_names(a, aLength, b, bLength);

			// Names with the same hash and length compare equal.
			if (aLength < sizeof(apfs_j_drec_hashed_key)
				|| bLength < sizeof(apfs_j_drec_hashed_key))
				return 1;
			uint32 aHash = B_LENDIAN_TO_HOST_INT32(
				((const apfs_j_drec_hashed_key*)a)->name_len_and_hash);
			uint32 bHash = B_LENDIAN_TO_HOST_INT32(
				((const apfs_j_drec_hashed_key*)b)->name_len_and_hash);
			if (aHash != bHash)
				return aHash < bHash ? -1 : 1;
			return 0;
		}

		default:
			return 0;
	}
}


static int
order_fs_keys_plain(const void* a, uint16 aLength, const void* b,
	uint16 bLength)
{
	return order_fs_keys((const uint8*)a, aLength, (const uint8*)b, bLength,
		false);
}


static int
order_fs_keys_hashed(const void* a, uint16 aLength, const void* b,
	uint16 bLength)
{
	return order_fs_keys((const uint8*)a, aLength, (const uint8*)b, bLength,
		true);
}


static apfs_key_order
key_order_for(Volume* volume)
{
	return volume->HasHashedNames()
		? order_fs_keys_hashed : order_fs_keys_plain;
}


// #pragma mark - Inode


Inode::Inode(Volume* volume, ino_t id)
	:
	fVolume(volume),
	fID(id),
	fParentID(0),
	fPrivateID(0),
	fMode(0),
	fBSDFlags(0),
	fInternalFlags(0),
	fUserID(0),
	fGroupID(0),
	fLinkCount(1),
	fSize(0),
	fAllocatedSize(0),
	fCreationTime(0),
	fModificationTime(0),
	fChangeTime(0),
	fAccessTime(0),
	fReportedCompressed(false),
	fCache(NULL),
	fMap(NULL),
	fDecmpfs(NULL)
{
}


Inode::~Inode()
{
	if (fCache != NULL)
		file_cache_delete(fCache);
	if (fMap != NULL)
		file_map_delete(fMap);
	delete fDecmpfs;
}


/*static*/ void
Inode::_ToTimespec(uint64 nanoseconds, struct timespec& time)
{
	// "nanoseconds since January 1, 1970 at 0:00 UTC"
	time.tv_sec = nanoseconds / 1000000000;
	time.tv_nsec = nanoseconds % 1000000000;
}


status_t
Inode::Init()
{
	uint32 blockSize = fVolume->BlockSize();
	uint8* value = (uint8*)malloc(blockSize);
	if (value == NULL)
		return B_NO_MEMORY;
	MemoryDeleter valueDeleter(value);

	apfs_j_key key;
	key.Set(fID, APFS_TYPE_INODE);
	uint16 valueLength = blockSize < UINT16_MAX ? blockSize : UINT16_MAX;
	status_t status = fVolume->FileSystemTree()->FindExact(&key,
		apfs_compare_j_key, NULL, value, &valueLength);
	if (status != B_OK)
		return status;

	if (valueLength < sizeof(apfs_j_inode_val)) {
		ERROR("inode %" B_PRIdINO ": record too short (%u bytes)\n", fID,
			valueLength);
		return B_BAD_DATA;
	}

	const apfs_j_inode_val* inode = (const apfs_j_inode_val*)value;
	fParentID = B_LENDIAN_TO_HOST_INT64(inode->parent_id);
	fPrivateID = B_LENDIAN_TO_HOST_INT64(inode->private_id);
	fCreationTime = B_LENDIAN_TO_HOST_INT64(inode->create_time);
	fModificationTime = B_LENDIAN_TO_HOST_INT64(inode->mod_time);
	fChangeTime = B_LENDIAN_TO_HOST_INT64(inode->change_time);
	fAccessTime = B_LENDIAN_TO_HOST_INT64(inode->access_time);
	fInternalFlags = B_LENDIAN_TO_HOST_INT64(inode->internal_flags);
	fLinkCount = B_LENDIAN_TO_HOST_INT32(inode->nchildren_or_nlink);
	fBSDFlags = B_LENDIAN_TO_HOST_INT32(inode->bsd_flags);
	fUserID = B_LENDIAN_TO_HOST_INT32(inode->owner);
	fGroupID = B_LENDIAN_TO_HOST_INT32(inode->group);
	fMode = B_LENDIAN_TO_HOST_INT16(inode->mode);

	if (IsDirectory()) {
		// nchildren counts entries; links are those plus "." and "..".
		fLinkCount += 2;
	}

	_ParseExtendedFields(inode->xfields,
		valueLength - sizeof(apfs_j_inode_val));

	if (IsCompressed()
		&& (fInternalFlags & APFS_INODE_HAS_UNCOMPRESSED_SIZE) != 0)
		fSize = B_LENDIAN_TO_HOST_INT64(inode->uncompressed_size);

	if (IsSymlink()) {
		// The size of a symlink is the length of its target.
		fSize = 0;
		char* target = (char*)malloc(B_PATH_NAME_LENGTH);
		if (target == NULL)
			return B_NO_MEMORY;
		size_t length = B_PATH_NAME_LENGTH;
		if (ReadLink(target, &length) == B_OK)
			fSize = length;
		free(target);
	}

	// Compressed files (decmpfs): the size is in their compression header;
	// their pages are decompressed by the io/read_pages hooks.
	if (IsFile() && IsCompressed()) {
		fDecmpfs = new(std::nothrow) Decmpfs(this);
		if (fDecmpfs == NULL)
			return B_NO_MEMORY;
		status = fDecmpfs->Init();
		if (status == B_OK) {
			fSize = fDecmpfs->Size();
		} else {
			// Keep the node usable (stat, attributes); reads fail.
			delete fDecmpfs;
			fDecmpfs = NULL;
		}
	}

	if (fSize < 0) {
		ERROR("inode %" B_PRIdINO ": bad size\n", fID);
		return B_BAD_DATA;
	}

	// The contents are not on this disk; the holes must not pass for them.
	if (IsDataless()) {
		delete fDecmpfs;
		fDecmpfs = NULL;
		return B_OK;
	}

	// The file map needs the data on disk as is: uncompressed files only.
	if (IsFile() && (!IsCompressed() || fDecmpfs != NULL)) {
		fCache = file_cache_create(fVolume->ID(), fID, fSize);
		if (fCache == NULL)
			return B_NO_MEMORY;
	}
	if (IsFile() && !IsCompressed()) {
		fMap = file_map_create(fVolume->ID(), fID, fSize);
		if (fMap == NULL)
			return B_NO_MEMORY;
	}

	return B_OK;
}


/*!	Finds the extent of a data stream that covers pos, and checks it.
	Returns B_ENTRY_NOT_FOUND when there is none: a hole.
*/
status_t
Inode::_FindExtentRecord(uint64 streamID, off_t pos, uint64* _start,
	uint64* _length, uint64* _block)
{
	// Other records can have longer keys than an extent.
	uint8* key = (uint8*)malloc(kMaxKeyLength);
	if (key == NULL)
		return B_NO_MEMORY;
	MemoryDeleter keyDeleter(key);

	apfs_j_file_extent_key target;
	target.hdr.Set(streamID, APFS_TYPE_FILE_EXTENT);
	target.logical_addr = B_HOST_TO_LENDIAN_INT64(pos);

	// The key alone first: the value can belong to any kind of record.
	uint16 keyLength = kMaxKeyLength;
	status_t status = fVolume->FileSystemTree()->FindLessOrEqual(&target,
		apfs_compare_file_extent_key, NULL, key, &keyLength, NULL, NULL);
	if (status == B_BUFFER_OVERFLOW)
		return B_BAD_DATA;
	if (status != B_OK)
		return status;

	const apfs_j_file_extent_key* found = (const apfs_j_file_extent_key*)key;
	if (keyLength < sizeof(apfs_j_key)
		|| found->hdr.ObjectID() != (streamID & APFS_OBJ_ID_MASK)
		|| found->hdr.Type() != APFS_TYPE_FILE_EXTENT)
		return B_ENTRY_NOT_FOUND;
	if (keyLength != sizeof(apfs_j_file_extent_key))
		return B_BAD_DATA;

	apfs_j_file_extent_val value;
	uint16 valueLength = sizeof(value);
	status = fVolume->FileSystemTree()->FindExact(found,
		apfs_compare_file_extent_key, NULL, &value, &valueLength);
	if (status == B_ENTRY_NOT_FOUND || status == B_BUFFER_OVERFLOW)
		return B_BAD_DATA;
	if (status != B_OK)
		return status;
	if (valueLength != sizeof(value))
		return B_BAD_DATA;

	uint32 blockSize = fVolume->BlockSize();
	uint64 start = found->LogicalAddress();
	uint64 length = value.Length();
	uint64 block = value.PhysicalBlock();
	uint64 blockCount = fVolume->GetContainer().BlockCount();
	if (start % blockSize != 0 || length % blockSize != 0
		|| start > (uint64)pos || length > (uint64)INT64_MAX - start
		|| (block != 0 && (block >= blockCount
			|| length / blockSize > blockCount - block))) {
		ERROR("inode %" B_PRIdINO ": bad extent at %" B_PRIu64 "\n", fID,
			start);
		return B_BAD_DATA;
	}

	if ((uint64)pos >= start + length)
		return B_ENTRY_NOT_FOUND;

	*_start = start;
	*_length = length;
	*_block = block;
	return B_OK;
}


status_t
Inode::FindExtent(off_t pos, off_t* _diskOffset, off_t* _length)
{
	if (pos < 0 || pos >= fSize)
		return B_BAD_VALUE;

	off_t remaining = fSize - pos;

	uint64 start;
	uint64 extentLength;
	uint64 block;
	status_t status = _FindExtentRecord(fPrivateID, pos, &start,
		&extentLength, &block);
	if (status == B_OK) {
		uint64 within = pos - start;
		off_t length = extentLength - within;
		if (length > remaining)
			length = remaining;

		// An extent without blocks reads as zeros.
		*_diskOffset = block == 0
			? -1 : (off_t)(block * fVolume->BlockSize() + within);
		*_length = length;
		return B_OK;
	}
	if (status != B_ENTRY_NOT_FOUND)
		return status;

	// A hole: it lasts until the next extent, or to the end of the file. An
	// error here must not turn the rest of the file into zeros.
	apfs_j_file_extent_key target;
	target.hdr.Set(fPrivateID, APFS_TYPE_FILE_EXTENT);
	target.logical_addr = B_HOST_TO_LENDIAN_INT64(pos);

	off_t holeLength = remaining;
	BTreeIterator iterator(fVolume->FileSystemTree(),
		key_order_for(fVolume));
	status = iterator.InitCheck();
	if (status == B_OK)
		status = iterator.Seek(&target, apfs_compare_file_extent_key, NULL);
	if (status != B_OK)
		return status;

	const uint8* nextKey;
	const uint8* nextValue;
	uint16 nextKeyLength;
	uint16 nextValueLength;
	status = iterator.GetNext(&nextKey, &nextKeyLength, &nextValue,
		&nextValueLength);
	if (status != B_OK && status != B_ENTRY_NOT_FOUND)
		return status;
	if (status == B_OK && nextKeyLength >= sizeof(apfs_j_file_extent_key)) {
		const apfs_j_file_extent_key* next
			= (const apfs_j_file_extent_key*)nextKey;
		if (next->hdr.ObjectID() == (fPrivateID & APFS_OBJ_ID_MASK)
			&& next->hdr.Type() == APFS_TYPE_FILE_EXTENT) {
			if (next->LogicalAddress() <= (uint64)pos)
				return B_BAD_DATA;
			if (next->LogicalAddress() - pos < (uint64)holeLength)
				holeLength = next->LogicalAddress() - pos;
		}
	}

	*_diskOffset = -1;
	*_length = holeLength;
	return B_OK;
}


status_t
Inode::ReadCompressed(off_t pos, uint8* buffer, size_t* _length)
{
	if (fDecmpfs == NULL) {
		*_length = 0;
		return B_NOT_SUPPORTED;
	}
	return fDecmpfs->Read(pos, buffer, _length);
}


status_t
Inode::Read(off_t pos, void* buffer, size_t* _length)
{
	if (fCache == NULL)
		return ReadAt(pos, buffer, _length);
	if (pos < 0)
		return B_BAD_VALUE;
	return file_cache_read(fCache, NULL, pos, buffer, _length);
}


void
Inode::_ParseExtendedFields(const uint8* data, size_t length)
{
	if (length < sizeof(apfs_xf_blob))
		return;

	// xf_used_data counts the field data only, not the x_field_t table in
	// front of it: on macOS-made volumes it equals the sum of the 8-byte
	// aligned data sizes. (The reference says it includes the table; real
	// records disagree, e.g. 2 fields with 10 + 40 bytes of data: 56.)
	const apfs_xf_blob* blob = (const apfs_xf_blob*)data;
	uint16 count = B_LENDIAN_TO_HOST_INT16(blob->xf_num_exts);
	size_t used = B_LENDIAN_TO_HOST_INT16(blob->xf_used_data);
	size_t tableSize = count * sizeof(apfs_x_field);
	if (sizeof(apfs_xf_blob) + tableSize + used > length) {
		ERROR("inode %" B_PRIdINO ": bad extended fields\n", fID);
		return;
	}

	const apfs_x_field* fields = (const apfs_x_field*)blob->xf_data;
	const uint8* fieldStart = blob->xf_data + tableSize;
	size_t offset = 0;
	for (uint16 i = 0; i < count; i++) {
		size_t size = B_LENDIAN_TO_HOST_INT16(fields[i].x_size);
		if (offset + size > used)
			return;

		const uint8* fieldData = fieldStart + offset;
		if (fields[i].x_type == APFS_INO_EXT_TYPE_DSTREAM
			&& size >= sizeof(apfs_j_dstream)) {
			apfs_j_dstream stream;
			memcpy(&stream, fieldData, sizeof(stream));
			fSize = B_LENDIAN_TO_HOST_INT64(stream.size);
			fAllocatedSize = B_LENDIAN_TO_HOST_INT64(stream.alloced_size);
		}

		offset += (size + 7) & ~(size_t)7;
	}
}


status_t
Inode::CheckPermissions(int accessMode) const
{
	if ((accessMode & W_OK) != 0)
		return B_READ_ONLY_DEVICE;

	return check_access_permissions(accessMode, fMode, fGroupID, fUserID);
}


status_t
Inode::ReadAt(off_t pos, void* buffer, size_t* _length)
{
	if (IsDirectory()) {
		*_length = 0;
		return B_IS_A_DIRECTORY;
	}
	if (IsDataless()) {
		*_length = 0;
		return B_NOT_SUPPORTED;
	}
	if (IsCompressed()) {
		*_length = 0;
		if (!fReportedCompressed) {
			INFORM("inode %" B_PRIdINO " is compressed and its compression "
				"header could not be read\n", fID);
			fReportedCompressed = true;
		}
		return B_NOT_SUPPORTED;
	}
	return _ReadStream(fPrivateID, fSize, pos, buffer, _length);
}


/*!	Reads from a data stream: the file extents keyed by streamID (a file's
	private_id, or a stream-backed attribute's xattr_obj_id).
*/
status_t
Inode::_ReadStream(uint64 streamID, off_t size, off_t pos, void* buffer,
	size_t* _length)
{
	size_t wanted = *_length;
	*_length = 0;

	if (pos < 0)
		return B_BAD_VALUE;
	if (pos >= size || wanted == 0)
		return B_OK;

	off_t end = wanted < (uint64)(size - pos) ? pos + (off_t)wanted : size;

	Container& container = fVolume->GetContainer();
	uint32 blockSize = container.BlockSize();
	uint8* block = (uint8*)malloc(blockSize);
	if (block == NULL)
		return B_NO_MEMORY;
	MemoryDeleter blockDeleter(block);

	// The extent that covers the current position, if any.
	bool haveExtent = false;
	uint64 extentStart = 0;
	uint64 extentLength = 0;
	uint64 extentBlock = 0;

	uint8* to = (uint8*)buffer;
	status_t status = B_OK;
	while (pos < end) {
		if (!haveExtent || (uint64)pos < extentStart
			|| (uint64)pos >= extentStart + extentLength) {
			status = _FindExtentRecord(streamID, pos, &extentStart,
				&extentLength, &extentBlock);
			haveExtent = status == B_OK;
			if (status != B_OK && status != B_ENTRY_NOT_FOUND)
				break;
			status = B_OK;
		}

		size_t within = pos % blockSize;
		size_t chunk = blockSize - within;
		if ((off_t)chunk > end - pos)
			chunk = end - pos;

		if (haveExtent && extentBlock != 0) {
			if ((uint64)pos + chunk > extentStart + extentLength)
				chunk = extentStart + extentLength - pos;
			uint64 blockIndex = (pos - extentStart) / blockSize;
			status = container.ReadBlock(extentBlock + blockIndex, block);
			if (status != B_OK)
				break;
			status = copy_to_buffer(to, block + within, chunk);
		} else {
			// A hole in a sparse file, or an extent without blocks.
			if (haveExtent && (uint64)pos + chunk > extentStart + extentLength)
				chunk = extentStart + extentLength - pos;
			status = fill_buffer_with_zeros(to, chunk);
		}
		if (status != B_OK)
			break;

		to += chunk;
		pos += chunk;
		*_length += chunk;
	}

	// Report what was read; an error only if nothing was.
	if (*_length > 0)
		return B_OK;
	return status;
}


status_t
Inode::GetEmbeddedAttribute(const char* name, uint8* data, size_t* _length)
{
	apfs_attribute* attribute
		= (apfs_attribute*)malloc(sizeof(apfs_attribute));
	if (attribute == NULL)
		return B_NO_MEMORY;
	MemoryDeleter attributeDeleter(attribute);

	status_t status = FindAttribute(name, attribute);
	if (status != B_OK)
		return status;
	if (!attribute->embedded)
		return B_NOT_SUPPORTED;
	if ((size_t)attribute->size > *_length)
		return B_BUFFER_OVERFLOW;

	memcpy(data, attribute->data, attribute->size);
	*_length = attribute->size;
	return B_OK;
}


status_t
Inode::ReadAttribute(const apfs_attribute& attribute, off_t pos,
	void* buffer, size_t* _length)
{
	if (!attribute.embedded) {
		return _ReadStream(attribute.stream_id, attribute.size, pos, buffer,
			_length);
	}

	size_t wanted = *_length;
	*_length = 0;
	if (pos < 0)
		return B_BAD_VALUE;
	if (pos >= attribute.size)
		return B_OK;
	if ((off_t)wanted > attribute.size - pos)
		wanted = attribute.size - pos;

	status_t status = copy_to_buffer(buffer, attribute.data + pos, wanted);
	if (status != B_OK)
		return status;
	*_length = wanted;
	return B_OK;
}


status_t
Inode::FindAttribute(const char* name, apfs_attribute* attribute)
{
	BTreeIterator iterator(fVolume->FileSystemTree(),
		key_order_for(fVolume));
	status_t status = iterator.InitCheck();
	if (status != B_OK)
		return status;

	apfs_j_key target;
	target.Set(fID, APFS_TYPE_XATTR);
	status = iterator.Seek(&target, apfs_compare_j_key, NULL);
	if (status != B_OK)
		return status;

	size_t nameLength = strlen(name) + 1;
	while (true) {
		const uint8* key;
		const uint8* value;
		uint16 keyLength;
		uint16 valueLength;
		status = iterator.GetNext(&key, &keyLength, &value, &valueLength);
		if (status != B_OK)
			return status == B_ENTRY_NOT_FOUND ? B_ENTRY_NOT_FOUND : status;

		const apfs_j_xattr_key* xattrKey = (const apfs_j_xattr_key*)key;
		if (keyLength < sizeof(apfs_j_xattr_key)
			|| xattrKey->hdr.ObjectID() != (uint64)fID
			|| xattrKey->hdr.Type() != APFS_TYPE_XATTR)
			return B_ENTRY_NOT_FOUND;

		if (xattrKey->NameLength() != nameLength
			|| sizeof(apfs_j_xattr_key) + nameLength > keyLength
			|| memcmp(xattrKey->name, name, nameLength) != 0)
			continue;

		const apfs_j_xattr_val* xattr = (const apfs_j_xattr_val*)value;
		if (value == NULL || valueLength < sizeof(apfs_j_xattr_val))
			return B_BAD_DATA;

		if ((xattr->Flags() & APFS_XATTR_DATA_EMBEDDED) != 0) {
			size_t length = xattr->DataLength();
			if (sizeof(apfs_j_xattr_val) + length > valueLength
				|| length > sizeof(attribute->data))
				return B_BAD_DATA;
			attribute->embedded = true;
			attribute->stream_id = 0;
			attribute->size = length;
			memcpy(attribute->data, xattr->xdata, length);
			return B_OK;
		}

		if ((xattr->Flags() & APFS_XATTR_DATA_STREAM) != 0) {
			// xdata holds a j_xattr_dstream_t.
			apfs_j_xattr_dstream stream;
			if (sizeof(apfs_j_xattr_val) + sizeof(stream) > valueLength)
				return B_BAD_DATA;
			memcpy(&stream, xattr->xdata, sizeof(stream));
			attribute->embedded = false;
			attribute->stream_id
				= B_LENDIAN_TO_HOST_INT64(stream.xattr_obj_id);
			attribute->size = B_LENDIAN_TO_HOST_INT64(stream.dstream.size);
			if (attribute->size < 0)
				return B_BAD_DATA;
			return B_OK;
		}
		return B_BAD_DATA;
	}
}


status_t
Inode::ReadLink(char* buffer, size_t* _bufferSize)
{
	if (!IsSymlink())
		return B_BAD_VALUE;

	// The target is the SYMLINK_EA_NAME attribute: a null-terminated path.
	char* target = (char*)malloc(B_PATH_NAME_LENGTH + 1);
	if (target == NULL)
		return B_NO_MEMORY;
	MemoryDeleter targetDeleter(target);
	size_t length = B_PATH_NAME_LENGTH;
	status_t status = GetEmbeddedAttribute(APFS_SYMLINK_EA_NAME,
		(uint8*)target, &length);
	if (status == B_BUFFER_OVERFLOW)
		return B_NAME_TOO_LONG;
	if (status != B_OK)
		return status;

	target[length] = '\0';
	length = strnlen(target, length);

	size_t copy = length < *_bufferSize ? length : *_bufferSize;
	memcpy(buffer, target, copy);
	*_bufferSize = length;
	return B_OK;
}


// #pragma mark - DirectoryIterator


// Lookup() finds its own position, so rewind can be false for it.
DirectoryIterator::DirectoryIterator(Inode* directory, bool rewind)
	:
	fDirectory(directory),
	fIterator(NULL),
	fStatus(B_OK),
	fLastLength(0),
	fLastID(0),
	fLastHash(0),
	fHaveLast(false),
	fPending(false)
{
	// Directory entries use hashed keys (j_drec_hashed_key_t) on volumes
	// that are case- or normalization-insensitive, which every volume made
	// by macOS 10.13 and later is; otherwise j_drec_key_t.
	fHashedNames = directory->GetVolume()->HasHashedNames();

	if (!directory->IsDirectory()) {
		fStatus = B_NOT_A_DIRECTORY;
		return;
	}

	fIterator = new(std::nothrow) BTreeIterator(
		directory->GetVolume()->FileSystemTree(),
		key_order_for(directory->GetVolume()));
	if (fIterator == NULL) {
		fStatus = B_NO_MEMORY;
		return;
	}
	fStatus = fIterator->InitCheck();
	if (fStatus == B_OK && rewind)
		fStatus = Rewind();
}


DirectoryIterator::~DirectoryIterator()
{
	delete fIterator;
}


status_t
DirectoryIterator::Rewind()
{
	fHaveLast = false;
	fPending = false;

	apfs_j_key target;
	target.Set(fDirectory->ID(), APFS_TYPE_DIR_REC);
	return fIterator->Seek(&target, apfs_compare_j_key, NULL);
}


status_t
DirectoryIterator::GetNext(char* name, size_t* _length, ino_t* _id)
{
	if (fStatus != B_OK)
		return fStatus;

	if (!fPending) {
		status_t status = _ReadEntry();
		if (status != B_OK) {
			fHaveLast = false;
			return status;
		}
	}
	fPending = false;

	if (fLastLength + 1 > *_length) {
		fPending = true;
		return B_BUFFER_OVERFLOW;
	}

	memcpy(name, fLastName, fLastLength);
	name[fLastLength] = '\0';
	*_length = fLastLength;
	*_id = fLastID;
	return B_OK;
}


status_t
DirectoryIterator::_ReadEntry()
{
	const uint8* key;
	const uint8* value;
	uint16 keyLength;
	uint16 valueLength;
	status_t status = fIterator->GetNext(&key, &keyLength, &value,
		&valueLength);
	if (status != B_OK)
		return status;

	const apfs_j_key* header = (const apfs_j_key*)key;
	if (keyLength < sizeof(apfs_j_key)
		|| header->ObjectID() != (uint64)fDirectory->ID()
		|| header->Type() != APFS_TYPE_DIR_REC)
		return B_ENTRY_NOT_FOUND;

	const uint8* entryName;
	size_t nameLength;
	if (fHashedNames) {
		const apfs_j_drec_hashed_key* drec
			= (const apfs_j_drec_hashed_key*)key;
		if (keyLength < sizeof(apfs_j_drec_hashed_key))
			return B_BAD_DATA;
		entryName = drec->name;
		nameLength = drec->NameLength();
		fLastHash = B_LENDIAN_TO_HOST_INT32(drec->name_len_and_hash)
			>> APFS_J_DREC_HASH_SHIFT;
		if (sizeof(apfs_j_drec_hashed_key) + nameLength > keyLength)
			return B_BAD_DATA;
	} else {
		// j_drec_key_t: j_key_t, then a 16-bit length.
		if (keyLength < sizeof(apfs_j_key) + sizeof(uint16))
			return B_BAD_DATA;
		uint16 length;
		memcpy(&length, key + sizeof(apfs_j_key), sizeof(length));
		nameLength = B_LENDIAN_TO_HOST_INT16(length);
		entryName = key + sizeof(apfs_j_key) + sizeof(uint16);
		if (sizeof(apfs_j_key) + sizeof(uint16) + nameLength > keyLength)
			return B_BAD_DATA;
	}

	// The stored length counts the final null.
	if (nameLength > 0 && entryName[nameLength - 1] == '\0')
		nameLength--;
	if (nameLength >= sizeof(fLastName))
		return B_BAD_DATA;

	if (value == NULL || valueLength < sizeof(apfs_j_drec_val))
		return B_BAD_DATA;
	const apfs_j_drec_val* drecValue = (const apfs_j_drec_val*)value;

	memcpy(fLastName, entryName, nameLength);
	fLastName[nameLength] = '\0';
	fLastLength = nameLength;
	fLastID = drecValue->FileID();
	fHaveLast = true;
	return B_OK;
}


// Hashed directory keys sort by object id, type, then name_len_and_hash as
// a number (so by hash, then length); seen in the test images.
static int
compare_drec_hashed(const void* _key, uint16 keyLength, const void* _target,
	void* context)
{
	if (keyLength < sizeof(apfs_j_key))
		return -1;
	int result = apfs_compare_j_key(_key, sizeof(apfs_j_key), _target,
		context);
	if (result != 0)
		return result;
	if (keyLength < sizeof(apfs_j_drec_hashed_key))
		return -1;

	uint32 key = B_LENDIAN_TO_HOST_INT32(
		((const apfs_j_drec_hashed_key*)_key)->name_len_and_hash);
	uint32 target = B_LENDIAN_TO_HOST_INT32(
		((const apfs_j_drec_hashed_key*)_target)->name_len_and_hash);
	if (key != target)
		return key < target ? -1 : 1;
	return 0;
}


status_t
DirectoryIterator::Lookup(const char* name, ino_t* _id)
{
	if (fStatus != B_OK)
		return fStatus;

	if (fHashedNames) {
		status_t status = _LookupHashed(name, _id);
		if (status != B_BAD_VALUE)
			return status;
		// Not valid UTF-8: no hash to look for, only an exact match.
	}
	return _LookupScan(name, _id);
}


/*!	Finds \a name through the name hash, comparing names as macOS does
	(see Unicode.h): all entries with the same hash follow each other in
	the tree.
*/
status_t
DirectoryIterator::_LookupHashed(const char* name, ino_t* _id)
{
	bool fold = !fDirectory->GetVolume()->IsCaseSensitive();
	uint32* wanted = (uint32*)malloc(2 * APFS_NORMALIZED_NAME_MAX
		* sizeof(uint32));
	if (wanted == NULL)
		return B_NO_MEMORY;
	MemoryDeleter deleter(wanted);
	uint32* candidate = wanted + APFS_NORMALIZED_NAME_MAX;

	size_t wantedCount;
	status_t status = apfs_normalize_name(name, fold, wanted, &wantedCount);
	if (status == B_NAME_TOO_LONG)
		return B_ENTRY_NOT_FOUND;
	if (status != B_OK)
		return status;
	uint32 hash = apfs_name_hash(wanted, wantedCount);

	apfs_j_drec_hashed_key target;
	target.hdr.Set(fDirectory->ID(), APFS_TYPE_DIR_REC);
	target.name_len_and_hash = B_HOST_TO_LENDIAN_INT32(
		hash << APFS_J_DREC_HASH_SHIFT);

	fHaveLast = false;
	fPending = false;
	status = fIterator->Seek(&target, compare_drec_hashed, NULL);
	if (status != B_OK)
		return status;

	char entry[B_FILE_NAME_LENGTH];
	while (true) {
		size_t length = sizeof(entry);
		ino_t id;
		status = GetNext(entry, &length, &id);
		if (status == B_BUFFER_OVERFLOW) {
			fPending = false;
			if (fLastHash != hash)
				return B_ENTRY_NOT_FOUND;
			continue;
		}
		if (status != B_OK)
			return status;
		if (fLastHash != hash)
			return B_ENTRY_NOT_FOUND;

		size_t candidateCount;
		if (apfs_normalize_name(entry, fold, candidate, &candidateCount)
				== B_OK
			&& candidateCount == wantedCount
			&& memcmp(candidate, wanted, wantedCount * sizeof(uint32)) == 0) {
			*_id = id;
			return B_OK;
		}
	}
}


/*!	Finds \a name by reading the whole directory and comparing bytes: for
	volumes without hashed names (case- and normalization-sensitive), and
	for names that are not valid UTF-8.
*/
status_t
DirectoryIterator::_LookupScan(const char* name, ino_t* _id)
{
	status_t status = Rewind();
	if (status != B_OK)
		return status;

	char entry[B_FILE_NAME_LENGTH];
	while (true) {
		size_t length = sizeof(entry);
		ino_t id;
		status = GetNext(entry, &length, &id);
		if (status == B_BUFFER_OVERFLOW) {
			// Longer than any name the caller can ask for; skip it.
			fPending = false;
			continue;
		}
		if (status != B_OK)
			break;

		if (strcmp(entry, name) == 0) {
			*_id = id;
			return B_OK;
		}
	}
	return status;
}


// #pragma mark - AttributeIterator


AttributeIterator::AttributeIterator(Inode* inode)
	:
	fInode(inode),
	fIterator(NULL),
	fStatus(B_OK)
{
	fIterator = new(std::nothrow) BTreeIterator(
		inode->GetVolume()->FileSystemTree(),
		key_order_for(inode->GetVolume()));
	if (fIterator == NULL) {
		fStatus = B_NO_MEMORY;
		return;
	}
	fStatus = fIterator->InitCheck();
	if (fStatus == B_OK)
		fStatus = Rewind();
}


AttributeIterator::~AttributeIterator()
{
	delete fIterator;
}


status_t
AttributeIterator::Rewind()
{
	apfs_j_key target;
	target.Set(fInode->ID(), APFS_TYPE_XATTR);
	return fIterator->Seek(&target, apfs_compare_j_key, NULL);
}


status_t
AttributeIterator::GetNext(char* name, size_t* _length)
{
	if (fStatus != B_OK)
		return fStatus;

	while (true) {
		const uint8* key;
		const uint8* value;
		uint16 keyLength;
		uint16 valueLength;
		status_t status = fIterator->GetNext(&key, &keyLength, &value,
			&valueLength);
		if (status != B_OK)
			return status;

		const apfs_j_xattr_key* xattrKey = (const apfs_j_xattr_key*)key;
		if (keyLength < sizeof(apfs_j_xattr_key)
			|| xattrKey->hdr.ObjectID() != (uint64)fInode->ID()
			|| xattrKey->hdr.Type() != APFS_TYPE_XATTR)
			return B_ENTRY_NOT_FOUND;

		size_t nameLength = xattrKey->NameLength();
		if (sizeof(apfs_j_xattr_key) + nameLength > keyLength)
			return B_BAD_DATA;
		const apfs_j_xattr_val* xattr = (const apfs_j_xattr_val*)value;
		if (value != NULL && valueLength >= sizeof(apfs_j_xattr_val)
			&& (xattr->Flags() & APFS_XATTR_FILE_SYSTEM_OWNED) != 0)
			continue;

		// The stored length counts the final null.
		if (nameLength > 0 && xattrKey->name[nameLength - 1] == '\0')
			nameLength--;

		// A compressed file's data lives in these two; macOS does not show
		// them either.
		if (fInode->IsCompressed()
			&& ((nameLength == strlen(APFS_DECMPFS_ATTRIBUTE_NAME)
					&& memcmp(xattrKey->name, APFS_DECMPFS_ATTRIBUTE_NAME,
						nameLength) == 0)
				|| (nameLength == strlen(APFS_RESOURCE_FORK_NAME)
					&& memcmp(xattrKey->name, APFS_RESOURCE_FORK_NAME,
						nameLength) == 0)))
			continue;

		if (nameLength + 1 > *_length) {
			// Longer than an attribute name can be here; skip it.
			continue;
		}

		memcpy(name, xattrKey->name, nameLength);
		name[nameLength] = '\0';
		*_length = nameLength;
		return B_OK;
	}
}

/*
 * Copyright 2026, RenkuOS contributors.
 * Distributed under the terms of the MIT License.
 * SPDX-License-Identifier: MIT
 *
 * Several threads read and rewind the same open directory. The VFS lets them
 * into the file system at the same time, so its cookie needs a lock.
 *
 * usage: shared_dir_test <directory, or file for its attributes> [seconds]
 */


#include <dirent.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#include <set>
#include <string>

#include <OS.h>

#include <syscalls.h>


static const int32 kThreadCount = 8;

static int sDirectory;
static bool sAttributes;
static std::set<std::string> sNames;
static bigtime_t sEnd;
static int32 sReads;
static int32 sErrors;


//!	Returns the number of entries read, or an error.
static ssize_t
read_entries(std::set<std::string>* collect)
{
	char buffer[4096];
	ssize_t count = _kern_read_dir(sDirectory, (struct dirent*)buffer,
		sizeof(buffer), 16);

	struct dirent* entry = (struct dirent*)buffer;
	for (ssize_t i = 0; i < count; i++) {
		size_t space = buffer + sizeof(buffer) - (char*)entry;
		if (entry->d_reclen < offsetof(struct dirent, d_name) + 2
			|| entry->d_reclen > space
			|| strnlen(entry->d_name, space) == space) {
			printf("bad entry, length %u\n", entry->d_reclen);
			return B_BAD_DATA;
		}

		if (collect != NULL)
			collect->insert(entry->d_name);
		else if (sNames.find(entry->d_name) == sNames.end()) {
			printf("unknown name \"%s\"\n", entry->d_name);
			return B_BAD_DATA;
		}
		entry = (struct dirent*)((char*)entry + entry->d_reclen);
	}
	return count;
}


static int32
reader(void* data)
{
	int32 self = (int32)(addr_t)data;
	for (int32 i = 0; system_time() < sEnd; i++) {
		ssize_t count = read_entries(NULL);
		if (count < 0) {
			printf("read failed: %s\n", strerror(count));
			atomic_add(&sErrors, 1);
			break;
		}
		atomic_add(&sReads, 1);
		if (count == 0 || i % (7 + self) == 0)
			_kern_rewind_dir(sDirectory);
	}
	return 0;
}


int
main(int argc, char** argv)
{
	if (argc < 2) {
		fprintf(stderr, "usage: %s <directory or file> [seconds]\n", argv[0]);
		return 1;
	}

	struct stat stat;
	if (lstat(argv[1], &stat) != 0) {
		perror(argv[1]);
		return 1;
	}
	sAttributes = !S_ISDIR(stat.st_mode);
	sDirectory = sAttributes
		? _kern_open_attr_dir(AT_FDCWD, argv[1], false)
		: _kern_open_dir(AT_FDCWD, argv[1]);
	if (sDirectory < 0) {
		fprintf(stderr, "cannot open: %s\n", strerror(sDirectory));
		return 1;
	}

	ssize_t count;
	while ((count = read_entries(&sNames)) > 0)
		;
	if (count < 0) {
		fprintf(stderr, "cannot read: %s\n", strerror(count));
		return 1;
	}

	sEnd = system_time() + (argc > 2 ? atoi(argv[2]) : 10) * 1000000LL;
	thread_id threads[kThreadCount];
	for (int32 i = 0; i < kThreadCount; i++) {
		threads[i] = spawn_thread(reader, "reader", B_NORMAL_PRIORITY,
			(void*)(addr_t)i);
		resume_thread(threads[i]);
	}
	for (int32 i = 0; i < kThreadCount; i++)
		wait_for_thread(threads[i], NULL);

	printf("%s: %d names, %d reads, %d threads failed\n", argv[1],
		(int)sNames.size(), (int)sReads, (int)sErrors);
	close(sDirectory);
	return sErrors == 0 ? 0 : 1;
}

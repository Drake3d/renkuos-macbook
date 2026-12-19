/*
 * Copyright 2026, RenkuOS contributors.
 * Distributed under the terms of the MIT License.
 * SPDX-License-Identifier: MIT
 */
#ifndef APFS_DEBUG_H
#define APFS_DEBUG_H


#ifdef USER
// The output of userlandfs_server goes nowhere, so write to the syslog.
#	include <syslog.h>
#	define APFS_LOG(x...)	syslog(LOG_INFO, "apfs: " x)
#else
#	define APFS_LOG(x...)	dprintf("apfs: " x)
#endif

#ifdef TRACE_APFS
#	define TRACE(x...)	APFS_LOG(x)
#else
#	define TRACE(x...)
#endif

// Messages worth keeping in the syslog: mount results, refused volumes,
// and damaged metadata.
#define INFORM(x...)	APFS_LOG(x)
#define ERROR(x...)		APFS_LOG("error: " x)


#endif	// APFS_DEBUG_H

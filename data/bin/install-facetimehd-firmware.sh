#!/bin/bash
#
# Copyright 2026, RenkuOS Contributors.
# Distributed under the terms of the MIT License.
# SPDX-License-Identifier: MIT
#
# Synopsis:
#	Gets the firmware and the calibration files of the FaceTime HD camera
#	from Apple's own servers and installs them for the facetimehd driver.
#	They belong to Apple and cannot be part of RenkuOS.
#
# Both downloads are small parts of much larger ones (about 2 GB and 410 MB):
# the files are always at the same place in them, so the rest isn't needed.
# Every part and every installed file is checked with its SHA-256.
#
# Where the files are:
# - firmware.bin: macOS 10.12.6 Combo Update (disk image, stored as is)
#	> package > payload ("pbzx": pieces of 16 MB, each an xz stream behind a
#	header of 16 bytes) > AppleCameraInterface > gzip data. It starts in one
#	piece and ends in the next one.
# - *_01XX.dat: Boot Camp package > payload (bzip2) > disk image (pieces of
#	1 MB, zlib) > AppleCamera64.exe (RAR) > AppleCamera.sys. Which package it
#	is, and the places in AppleCamera.sys, are from the wiki of the Linux
#	driver (https://github.com/patjak/facetimehd/wiki). No code was taken.

appleUpdatePage=https://support.apple.com/en-us/106425
appleLicensePage=https://www.apple.com/legal/sla/

firmwareURL=https://updates.cdn-apple.com/2019/cert/041-90765-20191011-837e856d-b522-4865-b64c-641048ed77c4/macOSUpdCombo10.12.6.dmg
firmwarePart=facetimehd-firmware.part
firmwarePartStart=699186570
firmwarePartSize=8800404
firmwarePartSum=55aec6754dedc7dccb49f6106943d0bbf3fc136ea792f669e8a7f4b3a32c633f

calibrationURL=https://swcdn.apple.com/content/downloads/32/09/041-89042-A_XVZ2U8XKG2/06ub1qfep6wv3g8bb68smwt3ac25xyng83/BootCampESD.pkg
calibrationPart=facetimehd-calibration.part
calibrationPartStart=298365200
calibrationPartSize=2704991
calibrationPartSum=26d4b0830ac402acfca870eb07c59fdef6ef68219320145c0d4e0574866ef25e

# name, SHA-256, and for the calibration files the place in AppleCamera.sys
# and the size. A camera needs only one of them, by its sensor.
firmwareFile="firmware.bin 240ef2e991f1d089d8228ce11d92b66bfa4b3d7289ec4fee228b64a713024330"
calibrationFiles="\
1222_01XX.dat 04a6aa0d67c0353505a56187c573b27dfdef703dfb4b98329b1ee74f59e4ba7e 1887504 20076
1571_01XX.dat 0f73f550b65121115fe0b999f016fb3be3d109057597863df9fe01fd4678c300 1937824 18652
1575_01XX.dat 31068eab65ba25a480fd4d0463e86f8e2807828a2e251a20b6f107499e0f7936 1956480 18652
1671_01XX.dat 0b90133936bf0bbcdde4b85df8d3fc18722b58d2f8a1afc2564c6c242b6c57fa 1836384 18044
1674_01XX.dat 32377ac603d764f33f1466b5e4a7e3e08780d7becc50ad5b00292e29e2dd0374 1800288 18044
1675_01XX.dat b7a38aef2755721bb28c92d84a15654b17e9fb3b0a0f088a384a981fc8fe16d6 1818336 18044
1771_01XX.dat 756c2bb7c5e55b395449e43a0be1cb7c40c37dfc6c2b5abfaffb8ae70ff0fc4b 1781248 19040
1871_01XX.dat bf36fbde0668ab7e44368b584f9fa64b5945b01003d04c6e3c6f22c0be0fd5f3 1743168 19040
1874_01XX.dat ffde89e7819ac16a9eb1c8f0bc6dba0e980b508b2022507679d901c190f7cef8 1762208 19040
8221_01XX.dat 2e041686cf2484345b08b18207266abe725f41f8869e04d427aa092071d9edde 1907584 30240
9112_01XX.dat 4dd756fa8460d8dc3d78d0d76944b2f92275d1fe9c83181bbc8292c81c005f1a 1854432 33060"

program=${0##*/}
tempDir=
assumeYes=false


usage()
{
	cat <<EOF
Installs Apple's firmware for the FaceTime HD camera of the MacBook Pro.

usage: $program [install] [-y] [--from FOLDER] [--to FOLDER]
       $program download FOLDER [-y]
       $program check [--to FOLDER]
       $program remove [-y] [--to FOLDER]

  install    download the files from Apple (11.5 MB) and install them
  download   only download, to install later without a network; this also
             works on Linux and macOS
  check      show whether the camera and its files are there
  remove     remove the files that this program installed

  -y         do not ask
  --from     use a folder made with "download" instead of the network
  --to       the firmware folder, if it is not the one of this system
EOF
}


die()
{
	echo "$program: $*" >&2
	exit 1
}


cleanup()
{
	[ -z "$tempDir" ] || rm -rf "${tempDir:?}"
}


confirm()
{
	$assumeYes && return 0
	local answer
	read -r -p "$1 [y/N] " answer || return 1
	case "$answer" in
		y|Y|yes|Yes|YES) return 0 ;;
	esac
	return 1
}


show_terms()
{
	cat <<EOF
The camera only works with firmware that belongs to Apple. It is not part of
RenkuOS and not covered by its license. Apple's license terms apply:
  $appleLicensePage
Don't pass the files on to others.

EOF
}


sha256()
{
	if type sha256sum > /dev/null 2>&1; then
		sha256sum < "$1" | cut -d ' ' -f 1
	else
		shasum -a 256 < "$1" | cut -d ' ' -f 1
	fi
}


# has_sum FILE SUM
has_sum()
{
	[ -f "$1" ] && [ "$(sha256 "$1")" = "$2" ]
}


# need_tools TOOL... ("tool:package")
need_tools()
{
	local tool packages=
	for tool in "$@"; do
		type "${tool%%:*}" > /dev/null 2>&1 && continue
		case "$packages " in
			*" ${tool##*:} "*) ;;
			*) packages="$packages ${tool##*:}" ;;
		esac
	done
	[ -z "$packages" ] && return 0

	echo "Some programs are missing. On RenkuOS, this installs them:" >&2
	echo "  pkgman install$packages" >&2
	exit 1
}


# from_offset FILE OFFSET SIZE
from_offset()
{
	tail -c +$(($2 + 1)) "$1" | head -c "$3"
}


# download_part URL START SIZE SUM FILE
download_part()
{
	local file=$5
	if has_sum "$file" "$4"; then
		echo "Already there: ${file##*/}"
		return 0
	fi

	echo "Downloading ${file##*/} ($(($3 / 1000)) kB)..."
	# With --max-filesize, a server that sends everything instead of the part
	# doesn't get to do so.
	if ! curl -f -L -sS --retry 3 --connect-timeout 30 --max-filesize "$3" \
			-r "$2-$(($2 + $3 - 1))" -o "$file.new" "$1"; then
		rm -f "${file:?}.new"
		echo "The download from ${1%/*} failed." >&2
		return 1
	fi
	if ! has_sum "$file.new" "$4"; then
		rm -f "${file:?}.new"
		echo "The download is not the expected file. Some networks want you" \
			"to sign in first; Apple may also have changed it." >&2
		return 1
	fi
	mv -f "$file.new" "$file"
}


download_firmware()
{
	download_part "$firmwareURL" $firmwarePartStart $firmwarePartSize \
		$firmwarePartSum "$1/$firmwarePart"
}


download_calibration()
{
	download_part "$calibrationURL" $calibrationPartStart \
		$calibrationPartSize $calibrationPartSum "$1/$calibrationPart"
}


# extract_firmware PART FOLDER
extract_firmware()
{
	# the two xz streams in the part, and the gzip data in what they unpack to
	local size1=4129656 start2=4129672 size2=4670732
	local gzipStart=16609417 gzipSize=602903

	{
		from_offset "$1" 0 $size1 | xz -dc | tail -c +$((gzipStart + 1))
		from_offset "$1" $start2 $size2 | xz -dc
	} 2> /dev/null | head -c $gzipSize | gzip -dc > "$2/firmware.bin"

	has_sum "$2/firmware.bin" "${firmwareFile#* }"
}


# unpack_zlib FILE OFFSET SIZE
unpack_zlib()
{
	# gzip only takes its own header. It complains about the missing trailer
	# after everything is unpacked.
	{
		printf '\037\213\010\000\000\000\000\000\000\003'
		from_offset "$1" $(($2 + 2)) $(($3 - 2))
	} | gzip -dc 2> /dev/null
}


# extract_calibration PART FOLDER
extract_calibration()
{
	# the two pieces of the disk image in the unpacked bzip2 blocks, and the
	# place of AppleCamera64.exe in them
	local start1=429828 size1=735151 size2=997182
	local exeStart=481280 exeSize=1321504

	local work=$2/calibration
	mkdir -p "$work" || return 1

	# The part is cut out of a larger bzip2 file. bzip2recover makes a file of
	# each complete block in it.
	cp "$1" "$work/part.bz2" || return 1
	(cd "$work" && bzip2recover part.bz2) > /dev/null 2>&1
	bzip2 -dc "$work"/rec*part.bz2 > "$work/image" 2> /dev/null

	{
		unpack_zlib "$work/image" $start1 $size1
		unpack_zlib "$work/image" $((start1 + size1)) $size2
	} > "$work/iso"
	from_offset "$work/iso" $exeStart $exeSize > "$work/AppleCamera64.exe"
	7z e -y -o"$work" "$work/AppleCamera64.exe" AppleCamera.sys \
		> /dev/null 2>&1

	local name sum offset size
	while read -r name sum offset size; do
		from_offset "$work/AppleCamera.sys" $offset $size > "$2/$name" \
			2> /dev/null
		has_sum "$2/$name" $sum || return 1
	done <<< "$calibrationFiles"
}


# install_file FILE SUM: copies it to the target folder
# Returns 1 on an error, and 2 if a different file is already there.
install_file()
{
	local target=$targetDir/${1##*/}
	if [ -e "$target" ]; then
		if has_sum "$target" "$2"; then
			echo "  ${1##*/}: already installed"
			return 0
		fi
		echo "  ${1##*/}: a different one is there, left as it is"
		return 2
	fi

	# The driver never gets to see half a file.
	if cp "$1" "$target.new" && has_sum "$target.new" "$2" \
		&& mv "$target.new" "$target"; then
		echo "  ${1##*/}: installed"
		return 0
	fi
	rm -f "${target:?}.new"
	echo "  ${1##*/}: could not be written" >&2
	return 1
}


installed()
{
	local name sum rest
	while read -r name sum rest; do
		has_sum "$targetDir/$name" $sum || return 1
	done <<< "$1"
}


do_download()
{
	[ -n "$folder" ] \
		|| die "download needs a folder, for example: $program download /STICK"
	need_tools curl:curl
	show_terms
	confirm "Download 11.5 MB from Apple to $folder?" || die "nothing done"

	mkdir -p "$folder" || die "can't create $folder"
	download_firmware "$folder" || die "no firmware"
	download_calibration "$folder" || die "no calibration files"
	cat <<EOF

Done. Take the folder to the MacBook, and run there:
  install-facetimehd-firmware.sh --from FOLDER
EOF
}


do_install()
{
	if installed "$firmwareFile" && installed "$calibrationFiles"; then
		echo "The camera's files are already installed in $targetDir."
		return 0
	fi

	need_tools xz:xz_utils gzip:gzip bzip2:bzip2 bzip2recover:bzip2 7z:p7zip
	[ -n "$fromDir" ] || need_tools curl:curl
	if [ -n "$fromDir" ] && [ ! -f "$fromDir/$firmwarePart" ]; then
		die "there is no $firmwarePart in $fromDir"
	fi

	show_terms
	local question="Download 11.5 MB from Apple and install the files?"
	[ -n "$fromDir" ] && question="Install the files from $fromDir?"
	confirm "$question" || die "nothing done"

	tempDir=$(mktemp -d "${TMPDIR:-/tmp}/facetimehd.XXXXXX") \
		|| die "can't create a temporary folder"

	local parts=$tempDir
	if [ -n "$fromDir" ]; then
		parts=$fromDir
		has_sum "$parts/$firmwarePart" $firmwarePartSum \
			|| die "$parts/$firmwarePart is damaged; download it again"
	else
		download_firmware "$parts" || die "nothing installed.
If this keeps failing, see $appleUpdatePage for the update."
	fi
	echo "Unpacking the firmware..."
	extract_firmware "$parts/$firmwarePart" "$tempDir" \
		|| die "can't unpack the firmware, nothing installed. Is the disk full?"

	# The camera works without them, so they are not worth giving up for.
	local calibration=false
	[ -n "$fromDir" ] || download_calibration "$parts"
	if has_sum "$parts/$calibrationPart" $calibrationPartSum; then
		echo "Unpacking the calibration files..."
		extract_calibration "$parts/$calibrationPart" "$tempDir" \
			&& calibration=true
	fi

	echo "Installing in $targetDir:"
	mkdir -p "$targetDir" || die "can't create $targetDir"

	local failed=false different=false name sum rest files=$firmwareFile
	$calibration && files="$files
$calibrationFiles"
	while read -r name sum rest; do
		install_file "$tempDir/$name" $sum
		case $? in
			1) failed=true ;;
			2) different=true ;;
		esac
	done <<< "$files"
	sync

	echo
	$failed && die "not everything could be installed. Is the disk full?"
	if $different; then
		echo "To replace a file that was left as it is, move it away and run" \
			"this again."
	fi
	if ! $calibration; then
		echo "The calibration files are missing. The camera works, but its" \
			"colors are off. Run this again to try once more."
	fi
	echo "Restart the computer to use the camera."
	$calibration
}


do_check()
{
	local missing=false name sum rest

	if type listdev > /dev/null 2>&1; then
		if listdev 2> /dev/null | grep -A 1 "vendor 14e4" \
			| grep -q "device 1570"; then
			echo "Camera: found"
			if [ -e /dev/video/facetimehd/0 ]; then
				echo "Driver: running"
			else
				echo "Driver: not running; is the facetimehd package installed?"
			fi
		else
			echo "Camera: this computer has no FaceTime HD camera that the" \
				"driver knows"
		fi
	fi

	echo "Files in $targetDir:"
	while read -r name sum rest; do
		if [ ! -e "$targetDir/$name" ]; then
			echo "  $name: missing"
			missing=true
		elif has_sum "$targetDir/$name" $sum; then
			echo "  $name: right"
		else
			echo "  $name: a different one"
		fi
	done <<< "$firmwareFile
$calibrationFiles"
	! $missing
}


do_remove()
{
	confirm "Remove Apple's camera files from $targetDir?" \
		|| die "nothing done"

	local failed=false name sum rest
	while read -r name sum rest; do
		[ -e "$targetDir/$name" ] || continue
		if ! has_sum "$targetDir/$name" $sum; then
			echo "  $name: a different one, left as it is"
		elif rm -f "${targetDir:?}/${name:?}"; then
			echo "  $name: removed"
		else
			failed=true
		fi
	done <<< "$firmwareFile
$calibrationFiles"
	rmdir "$targetDir" 2> /dev/null
	$failed && die "not everything could be removed"
	echo "Done. The camera stops working after the next restart."
}


command=
folder=
fromDir=
targetDir=
while [ $# -gt 0 ]; do
	case "$1" in
		-y|--yes) assumeYes=true ;;
		-h|--help|help) usage; exit 0 ;;
		--from|--to)
			[ -n "$2" ] || die "$1 needs a folder"
			[ "$1" = --from ] && fromDir=${2%/} || targetDir=${2%/}
			shift
			;;
		install|download|check|remove)
			if [ -n "$command" ]; then
				usage >&2
				exit 1
			fi
			command=$1
			;;
		*)
			if [ "$command" != download ] || [ -n "$folder" ] \
				|| [ "${1#-}" != "$1" ]; then
				usage >&2
				exit 1
			fi
			folder=${1%/}
			;;
	esac
	shift
done
command=${command:-install}

if [ -z "$targetDir" ] && [ $command != download ]; then
	dataDir=$(finddir B_SYSTEM_NONPACKAGED_DATA_DIRECTORY 2> /dev/null)
	[ -n "$dataDir" ] || die "this is not RenkuOS; only \"download\" works here"
	targetDir=$dataDir/firmware/facetimehd
fi

trap cleanup EXIT
trap 'exit 1' HUP INT TERM

do_$command

#!/bin/bash
# SPDX-License-Identifier: MIT
# count.sh <result folder> <tag>: counts the SPI lines of each part.
# parts.txt: name|switches sent|charger before|charger after
printf '%-22s %8s %6s %8s %8s %8s  %s\n' part switches good garbled dropped other charger
while IFS='|' read -r name sent before after; do
	awk -v b="$2 begin $name" -v e="$2 end $name" -v name="$name" \
		-v sent="$sent" -v ac="$before>$after" '
		index($0, b) { on = 1; found++; next }
		index($0, e) { on = 0; found++ }
		!on { last = ""; next }
		/Last message repeated [0-9]+ time/ {
			match($0, /repeated [0-9]+/)
			n[last] += substr($0, RSTART + 9, RLENGTH - 9)
			next
		}
		{ last = "" }
		/apple_spi: command .* sent/ { last = "good" }
		/apple_spi: command .*unexpected status/ { last = "garbled" }
		/apple_spi: dropped/ { last = "dropped" }
		/(pch_spi|apple_spi).*(timed out|overrun|failed|no reply)/ { last = "other" }
		{ if (last != "") n[last]++ }
		END {
			if (found != 2) { print name ": NOT USABLE, markers missing"; exit }
			printf "%-22s %8s %6d %8d %8d %8d  %s\n", name, sent,
				n["good"], n["garbled"], n["dropped"], n["other"], ac
		}' "$1/syslog.txt"
done < "$1/parts.txt"
echo "--- garbled answers by value, whole log"
grep -aoE 'unexpected status .*' "$1/syslog.txt" | sort | uniq -c
# with time stamps on in the syslog, this shows how close the two are
echo "--- charger changes and garbled answers, in order"
grep -aE 'acpi_ac: |unexpected status|apple_spi: dropped|light-[0-9]+ (begin|end)' "$1/syslog.txt" | tail -150

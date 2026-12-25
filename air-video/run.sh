#!/bin/bash
# MacBook Air 2011: tries the Intel driver with the tile fix for one start.
# bash run.sh           installs the test driver, turns fail-safe video off, restarts nothing
# bash run.sh result    copies the result next to this script
# bash run.sh keep      keeps the test driver, with fail-safe video off
# bash run.sh remove    removes the test driver, and turns fail-safe video on
HERE=$(cd "$(dirname "$0")" && pwd); D=/boot/home/airtest
N=/boot/system/non-packaged/add-ons/accelerants; F=$N/intel_extreme.accelerant
K=/boot/home/config/settings/kernel/drivers/kernel; J=/boot/system/settings/launch/airtest
restore() { # fail-safe video on, test start off
	grep -qE '^[[:space:]]*fail_safe_video_mode[[:space:]]+true' $K 2>/dev/null || { mkdir -p "${K%/*}"; echo 'fail_safe_video_mode true' >> $K; }
	rm -f $J
}
case "$1" in
result)
	[ -f $D/result.txt ] || { echo "No result yet: the test start has not run for a minute."; exit 1; }
	mkdir -p "$HERE/result"; cp $D/result.txt $D/syslog* "$HERE/result/" && sync && cat $D/result.txt && echo "COPIED to the stick. Unmount it before you pull it.";;
remove)
	restore; rm -f $F; rm -rf $D; sync; echo "REMOVED. The next start uses fail-safe video.";;
failsafe)
	restore; sync;;
keep)
	sed -i -E 's/^([[:space:]]*fail_safe_video_mode)/#\1/' $K; rm -f $J; sync; echo "KEPT: the test driver stays, and the next starts use it.";;
"")
	REV=$(uname -v); echo "$REV"
	B=$(echo "$REV" | sed -n 's/.*hrev60072+\([0-9]*\).*/\1/p')
	[ "$WANT" = any ] || { [ "${B:-0}" -ge 3779 ] && [ "$B" -le 4223 ]; } || { echo "STOPPED: this driver fits hrev60072+3779 to +4223. Nothing was changed."; exit 1; }
	[ -e $F ] && [ ! -d $D ] && { echo "STOPPED: $F exists already. Nothing was changed."; exit 1; }
	mkdir -p $D $N /boot/system/settings/launch || exit 1
	cp "$HERE/intel_extreme.accelerant" $F && cmp "$HERE/intel_extreme.accelerant" $F || { rm -f $F; echo "STOPPED: could not copy the driver."; exit 1; }
	cp "$HERE/run.sh" $D/run.sh; rm -f $D/result.txt
	# after the next start: save the log, then turn fail-safe video on again
	cat > $D/after.sh <<'A'
#!/bin/bash
export PATH=/bin:/boot/system/bin; D=/boot/home/airtest; K=/boot/home/config/settings/kernel/drivers/kernel
sleep 60
bash $D/run.sh failsafe
cp /var/log/syslog $D/syslog.txt; [ -f /var/log/syslog.1 ] && cp /var/log/syslog.1 $D/syslog.1.txt
{ date; uname -v; cat /var/log/syslog.1 /var/log/syslog 2>/dev/null | grep -a -E 'AIRTEST|No ports connected|intel_set_display_mode\(|framebuffer.accelerant' | tail -12; screenmode; echo "test start saved"; } > $D/result.txt 2>&1
sync
A
	printf 'job x-vnd.airtest {\n\tlaunch /bin/bash /boot/home/airtest/after.sh\n}\n' > $J
	if grep -qE '^[[:space:]]*fail_safe_video_mode' $K 2>/dev/null; then
		sed -i -E 's/^([[:space:]]*fail_safe_video_mode)/#\1/' $K; echo "Fail-safe video is off for the next start only."
	else
		echo "Fail-safe video is not set in the settings file: don't choose it in the boot menu this time."
	fi
	sync; echo "READY. Restart now.";;
*) echo "usage: bash run.sh [result|keep|remove]"; exit 1;;
esac

/*
 * SPDX-License-Identifier: MIT
 *
 * Switches the caps lock light on and off: capslight <device> <seconds>
 * [<milliseconds between switches>]. Leaves it off.
 */
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#include <OS.h>
#include <keyboard_mouse_driver.h>


static int
set_light(int fd, bool on)
{
	uint8 data[4] = { 0, 0, 0, 0 };
	((led_info*)data)->caps_lock = on;
	return ioctl(fd, KB_SET_LEDS, data, sizeof(data));
}


int
main(int argc, char** argv)
{
	if (argc < 3) {
		fprintf(stderr, "usage: capslight <device> <seconds> [<ms>]\n");
		return 2;
	}
	bigtime_t interval = (argc > 3 ? atoi(argv[3]) : 250) * 1000LL;
	if (interval < 50000)
		interval = 50000;

	int fd = open(argv[1], O_RDWR);
	if (fd < 0) {
		fprintf(stderr, "%s: %s\n", argv[1], strerror(errno));
		return 1;
	}

	bigtime_t end = system_time() + atoi(argv[2]) * 1000000LL;
	int count = 0;
	bool on = false;
	while (system_time() < end || on) {
		on = !on;
		if (set_light(fd, on) != 0) {
			fprintf(stderr, "setting the light: %s\n", strerror(errno));
			close(fd);
			return 1;
		}
		count++;
		snooze(interval);
	}
	close(fd);
	printf("%d\n", count);
	return 0;
}

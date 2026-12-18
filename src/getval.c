/*---------------------------------------------------------------------------
 * 
 * getvar.c 
 *     Copyright (c) 2014 Guenter Roeck <linux@roeck-us.net>
 *
 *---------------------------------------------------------------------------
 */

#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <fcntl.h>
#include <unistd.h>
#include <errno.h>

int main(int argc, char **argv)
{
	int fd;
	char buf[128];
	int count;

	if (argc != 2) {
		printf("-2\n");	/* ENOENT	*/
		exit(1);
	}

	fd = open(argv[1], O_RDONLY);
	if (fd < 0) {
		printf("-%d\n", errno);
		exit(1);
	}
	count = read(fd, buf, sizeof(buf));
	if (count < 0) {
		printf("-%d\n", errno);
		exit(1);
	}
	if (count) {
		buf[count - 1] = '\0';
		printf("%s", buf);
	}
	exit(0);
}

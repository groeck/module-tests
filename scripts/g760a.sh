#!/bin/bash

i2c_addr=0x3e
chip=g760a

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x00 0x7f b	# set count: pwm 128
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x01 0x80 b	# actual count: 3840 rpm
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x02 0x00 b	# fan status

do_instantiate ${chip} ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name fan1_alarm fan1_input pwm1)
vals=(g760a 0 3840 128)
permissions=(
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
)

dotest attrs[@] vals[@] permissions[@]
rv=$?

# pwm1 is clamped to 0..255, negative values are rejected.
pwmvals=(0 1 100 254 255 256 1000)
pwmexp=(0 1 100 254 255 255 255)
i=0
while [ $i -lt ${#pwmvals[*]} ]
do
	if ! writeattr pwm1 ${pwmvals[$i]}; then
		pr_err "pwm1: failed to write ${pwmvals[$i]}"
		rv=$((rv + 1))
	elif [ "$(cat pwm1)" -ne ${pwmexp[$i]} ]; then
		pr_err "pwm1: wrote ${pwmvals[$i]}, read $(cat pwm1), expected ${pwmexp[$i]}"
		rv=$((rv + 1))
	fi
	i=$((i + 1))
done
if writeattr pwm1 -1; then
	pr_err "pwm1: write of -1 succeeded"
	rv=$((rv + 1))
fi
if [ "$(i2cget -f -y ${i2c_adapter} ${i2c_addr} 0x00 b)" != "0x00" ]; then
	pr_err "pwm1: set count register not 0x00 after writing 255"
	rv=$((rv + 1))
fi

# The driver caches register values for one second.
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x02 0x01 b	# speed off by 20%
sleep 2
if [ "$(cat fan1_alarm)" -ne 1 ]; then
	pr_err "fan1_alarm: read $(cat fan1_alarm), expected 1"
	rv=$((rv + 1))
fi
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x02 0x02 b	# below 1920 rpm
sleep 2
vals=(g760a 0 0 255)
dotest attrs[@] vals[@]
rv=$((rv + $?))

modprobe -r i2c-stub 2>/dev/null
modprobe -r ${chip}

exit ${rv}

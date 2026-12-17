#!/bin/bash

i2c_addr=0x48
chip=lm73

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

# Word registers are big-endian on the chip; i2cset writes them little-endian.
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x00 0x900c w	# temperature 25.125 C (0x0c90)
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x01 0x40 b	# configuration
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x02 0x8025 w	# THIGH 75 C (0x2580)
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x03 0x0005 w	# TLOW 10 C (0x0500)
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x04 0x48 b	# control/status: RES=10 (56 ms), DAV
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x07 0x9001 w	# ID 0x0190

do_instantiate ${chip} ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name temp1_input temp1_max temp1_max_alarm temp1_min temp1_min_alarm
	update_interval)
vals=(lm73 25125 75000 0 10000 0 56)
permissions=(
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-rw-r--r--"
)

alarms=(
	0x04 0x04 temp1_max_alarm
	0x04 0x02 temp1_min_alarm
)

dotest attrs[@] vals[@] permissions[@]
rv=$?

check_alarms ${i2c_adapter} ${i2c_addr} alarms[@]
rv=$(($? + rv))

# Limits are written in 0.25 C steps, truncated towards zero.
check_range -b ${basedir} -d 249 -s 100 -r -q temp1_max
rv=$(($? + rv))
check_range -b ${basedir} -d 249 -s 100 -r -q temp1_min
rv=$(($? + rv))

# update_interval selects the next supported conversion time at or above
# the requested value, saturating at 112 ms.
uivals=(0 14 15 28 29 56 57 112 113 100000)
uiexp=(14 14 28 28 56 56 112 112 112 112)
i=0
while [ $i -lt ${#uivals[*]} ]
do
	if ! writeattr update_interval ${uivals[$i]}; then
		pr_err "update_interval: failed to write ${uivals[$i]}"
		rv=$((rv + 1))
	elif [ "$(cat update_interval)" -ne ${uiexp[$i]} ]; then
		pr_err "update_interval: wrote ${uivals[$i]}, read $(cat update_interval), expected ${uiexp[$i]}"
		rv=$((rv + 1))
	fi
	i=$((i + 1))
done
if writeattr update_interval -1; then
	pr_err "update_interval: write of -1 succeeded"
	rv=$((rv + 1))
fi

modprobe -r i2c-stub 2>/dev/null
modprobe -r ${chip}

exit ${rv}

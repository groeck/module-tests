#!/bin/bash

i2c_addr=0x48
chip=ad7414

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

# The temperature register is big-endian on the chip; i2cset writes words
# little-endian. Bits 4 and 3 of the temperature register are the THIGH and
# TLOW alarm flags.
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x00 0x402e w	# temperature 46.25 C (0x2e40)
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x01 0x00 b	# configuration
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x02 0x50 b	# THIGH 80 C
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x03 0x10 b	# TLOW 16 C

do_instantiate ${chip} ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name temp1_input temp1_max temp1_max_alarm temp1_min temp1_min_alarm)
vals=(ad7414 46250 80000 0 16000 0)
permissions=(
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
)

dotest attrs[@] vals[@] permissions[@]
rv=$?

# The driver caches register values for 1.5 seconds, so wait before
# reading back after changing a register behind its back.
check_cached()
{
	local regval="$1"
	local attr="$2"
	local expect="$3"
	local val

	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x00 ${regval} w
	sleep 2
	val="$(cat ${attr})"
	if [ "${val}" != "${expect}" ]; then
		pr_err "${attr}: temperature register ${regval}, read ${val}, expected ${expect}"
		return 1
	fi
	return 0
}

check_cached 0x502e temp1_max_alarm 1		# 0x2e50: THIGH flag
rv=$(($? + rv))
check_cached 0x502e temp1_min_alarm 0
rv=$(($? + rv))
check_cached 0x482e temp1_min_alarm 1		# 0x2e48: TLOW flag
rv=$(($? + rv))
check_cached 0x482e temp1_max_alarm 0
rv=$(($? + rv))
check_cached 0x00f6 temp1_input -10000		# 0xf600: -10 C
rv=$(($? + rv))
check_cached 0x402e temp1_input 46250
rv=$(($? + rv))

# Limits are written in 1 C steps, rounded to the nearest degree.
check_range -b ${basedir} -d 500 -s 100 -r -q temp1_max
rv=$(($? + rv))
check_range -b ${basedir} -d 500 -s 100 -r -q temp1_min
rv=$(($? + rv))

modprobe -r i2c-stub 2>/dev/null
modprobe -r ${chip}

exit ${rv}

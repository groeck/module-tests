#!/bin/bash

i2c_addr=0x40
chip=ltc4222

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

# 10-bit ADC values in the upper bits of big-endian register pairs
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xd3 0x00 b	# fault 1
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xd7 0x00 b	# fault 2
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xd8 0x60 b	# source 1: 384 * 31.25 mV
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xd9 0x00 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xda 0x30 b	# source 2: 192 * 31.25 mV
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xdb 0x00 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xdc 0x40 b	# ADIN 1: 256 * 1.25 mV
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xdd 0x00 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xde 0x80 b	# ADIN 2: 512 * 1.25 mV
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xdf 0x00 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xe0 0x10 b	# sense 1: 64 * 62.5 uV / 1 mOhm
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xe1 0x00 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xe2 0x20 b	# sense 2: 128 * 62.5 uV / 1 mOhm
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xe3 0x40 b	# plus one LSB

do_instantiate ${chip} ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name
	in1_input in1_min_alarm in1_max_alarm in2_input in2_alarm
	in3_input in3_min_alarm in3_max_alarm in4_input in4_alarm
	curr1_input curr1_max_alarm curr2_input curr2_max_alarm)
vals=(ltc4222 12000 0 0 320 0 6000 0 0 640 0 4000 0 8063 0)
permissions=(
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
)

dotest attrs[@] vals[@] permissions[@]
rv=$?

# Reading an alarm reports it once and clears the fault bits it covers.
check_fault()
{
	local reg=$1
	local bits=$2
	local attr=$3

	i2cset -f -y ${i2c_adapter} ${i2c_addr} ${reg} ${bits} b
	if [ "$(cat ${attr})" -ne 1 ]; then
		pr_err "${attr}: fault ${reg}=${bits}: alarm not set"
		return 1
	fi
	if [ "$(cat ${attr})" -ne 0 ]; then
		pr_err "${attr}: alarm not cleared after reading it"
		return 1
	fi
	if [ "$(i2cget -f -y ${i2c_adapter} ${i2c_addr} ${reg} b)" != "0x00" ]; then
		pr_err "${attr}: fault register not cleared"
		return 1
	fi
	return 0
}

check_fault 0xd3 0x02 in1_min_alarm
rv=$((rv + $?))
check_fault 0xd3 0x01 in1_max_alarm
rv=$((rv + $?))
check_fault 0xd3 0x08 in2_alarm
rv=$((rv + $?))
check_fault 0xd3 0x20 in2_alarm
rv=$((rv + $?))
check_fault 0xd3 0x04 curr1_max_alarm
rv=$((rv + $?))
check_fault 0xd7 0x02 in3_min_alarm
rv=$((rv + $?))
check_fault 0xd7 0x01 in3_max_alarm
rv=$((rv + $?))
check_fault 0xd7 0x08 in4_alarm
rv=$((rv + $?))
check_fault 0xd7 0x20 in4_alarm
rv=$((rv + $?))
check_fault 0xd7 0x04 curr2_max_alarm
rv=$((rv + $?))

# Faults of one channel must not show up on the other.
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xd3 0x2f b
vals=(ltc4222 12000 1 1 320 1 6000 0 0 640 0 4000 1 8063 0)
dotest attrs[@] vals[@]
rv=$((rv + $?))
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xd3 0x00 b

modprobe -r i2c-stub 2>/dev/null
modprobe -r ${chip}

exit ${rv}

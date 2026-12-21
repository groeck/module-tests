#!/bin/bash

i2c_addr=0x44
chip=ltc4215

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x00 0x00 b	# control
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x01 0x00 b	# alert
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x02 0x00 b	# status
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x03 0x00 b	# fault
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x04 0x64 b	# sense: 100 * 151 uV / 4 mOhm
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x05 0xc8 b	# source: 200 * 60.5 mV
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x06 0x50 b	# ADIN: 80 * 4.82 mV * 12.5

do_instantiate ${chip} ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name curr1_input curr1_max_alarm power1_input
	in1_input in1_max_alarm in1_min_alarm in2_input in2_min_alarm)
vals=(ltc4215 3775 0 18195500 4820 0 0 12100 0)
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
)

dotest attrs[@] vals[@] permissions[@]
rv=$?

# Alarms come from the status register. The driver caches register values
# for 100 ms.
check_status()
{
	local bits=$1
	local in1_max=$2
	local in1_min=$3
	local curr1_max=$4
	local in2_min=$5
	local expect=(ltc4215 3775 ${curr1_max} 18195500
		4820 ${in1_max} ${in1_min} 12100 ${in2_min})

	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x02 ${bits} b
	sleep 1
	dotest attrs[@] expect[@]
}

check_status 0x01 1 0 0 0
rv=$((rv + $?))
check_status 0x02 0 1 0 0
rv=$((rv + $?))
check_status 0x04 0 0 1 0
rv=$((rv + $?))
check_status 0x08 0 0 0 1
rv=$((rv + $?))
check_status 0xf0 0 0 0 0
rv=$((rv + $?))

# Full scale
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x04 0xff b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x05 0xff b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x06 0xff b
sleep 1
vals=(ltc4215 9626 0 147884238 15363 0 0 15427 0)
dotest attrs[@] vals[@]
rv=$((rv + $?))

modprobe -r i2c-stub 2>/dev/null
modprobe -r ${chip}

exit ${rv}

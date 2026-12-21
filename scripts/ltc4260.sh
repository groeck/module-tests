#!/bin/bash

i2c_addr=0x44
chip=ltc4260

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x00 0x1b b	# control
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x01 0x00 b	# alert
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x02 0x00 b	# status
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x03 0x00 b	# fault
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x04 0x20 b	# sense: 32 * 300 uV / 1 mOhm
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x05 0x1e b	# source: 30 * 400 mV
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x06 0x64 b	# ADIN: 100 * 10 mV

do_instantiate ${chip} ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name in1_input in1_min_alarm in1_max_alarm in2_input in2_alarm
	curr1_input curr1_max_alarm)
vals=(ltc4260 12000 0 0 1000 0 9600 0)
permissions=(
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
	local bits=$1
	local attr=$2
	local other

	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x03 ${bits} b
	if [ "$(cat ${attr})" -ne 1 ]; then
		pr_err "${attr}: fault 0x${bits#0x}: alarm not set"
		return 1
	fi
	if [ "$(cat ${attr})" -ne 0 ]; then
		pr_err "${attr}: alarm not cleared after reading it"
		return 1
	fi
	other="$(i2cget -f -y ${i2c_adapter} ${i2c_addr} 0x03 b)"
	if [ "${other}" != "0x00" ]; then
		pr_err "${attr}: fault register ${other} after reading the alarm"
		return 1
	fi
	return 0
}

check_fault 0x02 in1_min_alarm
rv=$((rv + $?))
check_fault 0x01 in1_max_alarm
rv=$((rv + $?))
check_fault 0x08 in2_alarm
rv=$((rv + $?))
check_fault 0x20 in2_alarm
rv=$((rv + $?))
check_fault 0x04 curr1_max_alarm
rv=$((rv + $?))

# An alarm read leaves the other fault bits alone.
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x03 0x05 b
cat in1_min_alarm >/dev/null
if [ "$(i2cget -f -y ${i2c_adapter} ${i2c_addr} 0x03 b)" != "0x05" ]; then
	pr_err "in1_min_alarm: read changed unrelated fault bits"
	rv=$((rv + 1))
fi

modprobe -r i2c-stub 2>/dev/null
modprobe -r ${chip}

exit ${rv}

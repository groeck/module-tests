#!/bin/bash

i2c_addr=0x6e
chip=ltc2945

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

# The shunt resistor defaults to 1 mOhm. Control register bit 0 is set, so
# power readings are based on VDD/SENSE+ and have a resolution of 625 uW.
regs=(05 00 00 00 00		# control, alert, status, fault
	00 10 00		# power
	00 14 00  00 0c 00	#   maximum, minimum
	00 20 00  00 04 00	#   maximum and minimum threshold
	06 40			# sense
	07 80  05 00
	0c 80  01 40
	1e 00			# VIN
	20 80  19 00
	23 00  16 80
	7d 00			# ADIN
	83 40  76 c0
	89 80  70 80)

install_regs ${i2c_adapter} ${i2c_addr} regs[@] b

do_instantiate ${chip} ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name
	in1_input in1_min in1_max in1_lowest in1_highest
	in1_min_alarm in1_max_alarm in1_reset_history
	in2_input in2_min in2_max in2_lowest in2_highest
	in2_min_alarm in2_max_alarm in2_reset_history
	curr1_input curr1_min curr1_max curr1_lowest curr1_highest
	curr1_min_alarm curr1_max_alarm curr1_reset_history
	power1_input power1_min power1_max power1_input_lowest power1_input_highest
	power1_min_alarm power1_max_alarm power1_reset_history)
vals=(ltc2945
	12000 9000 14000 10000 13000 0 0 ""
	1000 900 1100 950 1050 0 0 ""
	2500 500 5000 2000 3000 0 0 ""
	2560000 640000 5120000 1920000 3200000 0 0 "")
permissions=("-r--r--r--")
for i in 1 2 3 4
do
	permissions+=("-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--"
		"-r--r--r--" "-r--r--r--" "--w-------")
done

dotest attrs[@] vals[@] permissions[@]
rv=$?

# Reading an alarm clears its fault bit, and only that one
faults=(0x01 in2_min_alarm 0x02 in2_max_alarm 0x04 in1_min_alarm 0x08 in1_max_alarm
	0x10 curr1_min_alarm 0x20 curr1_max_alarm 0x40 power1_min_alarm 0x80 power1_max_alarm)
i=0
while [ $i -lt ${#faults[*]} ]
do
	mask=${faults[$i]}
	attr=${faults[$((i + 1))]}
	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x03 0xff b
	first=$(cat ${attr})
	second=$(cat ${attr})
	left=$(i2cget -f -y ${i2c_adapter} ${i2c_addr} 0x03 b)
	if [ "${first}" != 1 -o "${second}" != 0 -o $((left)) -ne $((0xff & ~mask)) ]; then
		pr_err "${attr}: read ${first}, ${second}, fault register ${left}"
		rv=$((rv + 1))
	fi
	i=$((i + 2))
done
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x03 0x00 b

for a in in1_min in1_max curr1_min curr1_max
do
	check_range -b ${basedir} -l 0 -d 13 -r -q ${a}
	rv=$((rv + $?))
done
for a in in2_min in2_max
do
	check_range -b ${basedir} -l 0 -d 0 -r -q ${a}
	rv=$((rv + $?))
done

# Power based on ADIN has a resolution of 12.5 uW
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x00 0x04 b
if [ "$(cat power1_input)" -ne 51200 ]; then
	pr_err "power1_input: read $(cat power1_input), expected 51200 based on ADIN"
	rv=$((rv + 1))
fi
for a in power1_min power1_max
do
	check_range -b ${basedir} -d 25 -r -q -R "0 1000 51200 1000000 100000000 209715175 : -1" ${a}
	rv=$((rv + $?))
done
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x00 0x05 b

# Limits are limited to 32 bits
for a in in1_max in2_max curr1_max power1_max
do
	if writeattr ${a} 5000000000; then
		pr_err "${a}: write of 5000000000 succeeded"
		rv=$((rv + 1))
	fi
done

# Resetting the history sets the minimum to full scale and the maximum to 0
check_history()
{
	local reset=$1
	local lowest=$2
	local highest=$3
	local max=$4
	local v

	for v in -1 0 2
	do
		if writeattr ${reset} ${v}; then
			pr_err "${reset}: write of ${v} succeeded"
			return 1
		fi
	done
	if ! writeattr ${reset} 1; then
		pr_err "${reset}: write of 1 failed"
		return 1
	fi
	if [ "$(cat ${lowest})" != "${max}" -o "$(cat ${highest})" != 0 ]; then
		pr_err "${reset}: ${lowest}=$(cat ${lowest}) ${highest}=$(cat ${highest})"
		return 1
	fi
	if [ "$(i2cget -f -y ${i2c_adapter} ${i2c_addr} 0x00 b)" != "0x05" ]; then
		pr_err "${reset}: test mode still enabled"
		return 1
	fi
	return 0
}

check_history in1_reset_history in1_lowest in1_highest 102375
rv=$((rv + $?))
check_history in2_reset_history in2_lowest in2_highest 2047
rv=$((rv + $?))
check_history curr1_reset_history curr1_lowest curr1_highest 102375
rv=$((rv + $?))
check_history power1_reset_history power1_input_lowest power1_input_highest 10485759375
rv=$((rv + $?))

modprobe -r i2c-stub 2>/dev/null
modprobe -r ${chip}

exit ${rv}

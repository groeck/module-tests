#!/bin/bash

i2c_addr=0x48
chip=stts751

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

regs=(19 00 40		# temperature (high), status, temperature (low)
	8c 04		# configuration, conversion rate
	55 00 00 00)	# high limit, low limit
install_regs ${i2c_adapter} ${i2c_addr} regs[@] b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x20 0x55 b	# therm limit
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x21 0x0a b	# therm hysteresis
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x22 0x80 b	# SMBus timeout
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xfd 0x00 b	# product ID
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xfe 0x53 b	# manufacturer ID
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xff 0x01 b	# revision

# may be auto-detected
do_instantiate ${chip} ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name temp1_input temp1_min temp1_max temp1_min_alarm temp1_max_alarm
	temp1_crit temp1_crit_hyst temp1_crit_alarm update_interval)
vals=(stts751 25250 0 85000 0 0 85000 75000 0 1000)
permissions=("-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--"
	"-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-rw-r--r--")

dotest attrs[@] vals[@] permissions[@]
rv=$?

# check_write <attribute> <value> <expected value> [<register> <expected>]...
check_write()
{
	local attr=$1
	local val=$2
	local expect=$3
	local reg

	shift 3
	if ! writeattr ${attr} ${val}; then
		pr_err "${attr}: failed to write ${val}"
		return 1
	fi
	if [ "$(cat ${attr})" != "${expect}" ]; then
		pr_err "${attr}: wrote ${val}, read $(cat ${attr}), expected ${expect}"
		return 1
	fi
	while [ $# -gt 0 ]
	do
		reg=$(i2cget -f -y ${i2c_adapter} ${i2c_addr} $1 b)
		if [ "${reg}" != "$2" ]; then
			pr_err "${attr}: wrote ${val}, register $1 is ${reg}, expected $2"
			return 1
		fi
		shift 2
	done
	return 0
}

for a in temp1_min temp1_max temp1_crit temp1_crit_hyst
do
	check_range -b ${basedir} -d 0 -r -q ${a}
	rv=$((rv + $?))
done

check_write temp1_max 60125 60125 0x05 0x3c 0x06 0x20
rv=$((rv + $?))
check_write temp1_min -10500 -10500 0x07 0xf5 0x08 0x80
rv=$((rv + $?))
# The minimum can not be above the maximum, and vice versa
check_write temp1_min 70000 60125
rv=$((rv + $?))
check_write temp1_min 20000 20000 0x07 0x14 0x08 0x00
rv=$((rv + $?))
check_write temp1_max 10000 20000 0x05 0x14 0x06 0x00
rv=$((rv + $?))
# The hysteresis register is relative to the critical limit, so changing the
# limit moves the hysteresis
check_write temp1_crit 85000 85000 0x20 0x55
rv=$((rv + $?))
check_write temp1_crit_hyst 75000 75000 0x21 0x0a
rv=$((rv + $?))
check_write temp1_crit 65000 65000 0x20 0x41 0x21 0x0a
rv=$((rv + $?))
if [ "$(cat temp1_crit_hyst)" -ne 55000 ]; then
	pr_err "temp1_crit_hyst: read $(cat temp1_crit_hyst), expected 55000"
	rv=$((rv + 1))
fi

# The two fastest rates need a lower resolution
check_write update_interval 16000 16000 0x04 0x00 0x03 0x0c
rv=$((rv + $?))
check_write update_interval 0 31 0x04 0x09 0x03 0x00
rv=$((rv + $?))
check_write update_interval 60 63 0x04 0x08 0x03 0x04
rv=$((rv + $?))
check_write update_interval 1000000 16000 0x04 0x00 0x03 0x0c
rv=$((rv + $?))
if writeattr update_interval -1; then
	pr_err "update_interval: write of -1 succeeded"
	rv=$((rv + 1))
fi
check_write update_interval 125 125 0x04 0x07 0x03 0x0c
rv=$((rv + $?))

# Alarms come from the status register and are cached for one interval
check_status()
{
	local rv=0

	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x01 $1 b
	sleep 0.5
	if [ "$(cat temp1_min_alarm temp1_max_alarm temp1_crit_alarm | tr -d '\n')" != "$2" ]; then
		pr_err "status $1: expected min/max/crit alarms $2, read" \
			$(cat temp1_min_alarm temp1_max_alarm temp1_crit_alarm)
		rv=1
	fi
	return ${rv}
}

check_status 0x20 100
rv=$((rv + $?))
check_status 0x40 010
rv=$((rv + $?))
check_status 0x01 001
rv=$((rv + $?))
check_status 0x61 111
rv=$((rv + $?))
check_status 0x00 000
rv=$((rv + $?))

# Negative temperature
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x00 0xe7 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x02 0x10 b
sleep 0.5
if [ "$(cat temp1_input)" -ne -24937 ]; then
	pr_err "temp1_input: read $(cat temp1_input), expected -24937"
	rv=$((rv + 1))
fi

modprobe -r i2c-stub 2>/dev/null
modprobe -r ${chip}

exit ${rv}

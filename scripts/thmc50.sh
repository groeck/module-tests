#!/bin/bash

i2c_addr=0x2e

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

# Check limits and pwm1 of a chip with $1 temperature channels
check_limits()
{
	local rv=0
	local t

	for t in $(seq 1 $1)
	do
		check_range -b ${basedir} -d 1000 -r -q temp${t}_min
		rv=$((rv + $?))
		check_range -b ${basedir} -d 1000 -r -q temp${t}_max
		rv=$((rv + $?))
	done

	check_range -b ${basedir} -l 0 -d 0 -r -q pwm1
	rv=$((rv + $?))

	# Writing pwm1 also switches the fan on or off (configuration bit 5).
	writeattr pwm1 0
	if [ $(($(i2cget -f -y ${i2c_adapter} ${i2c_addr} 0x40 b) & 0x20)) -ne 0 ]; then
		pr_err "pwm1: fan not switched off after writing 0"
		rv=$((rv + 1))
	fi
	writeattr pwm1 100
	if [ $(($(i2cget -f -y ${i2c_adapter} ${i2c_addr} 0x40 b) & 0x20)) -eq 0 ]; then
		pr_err "pwm1: fan not switched on after writing 100"
		rv=$((rv + 1))
	fi

	return ${rv}
}

# Check alarm and fault attributes: <status> <attributes which must be 1>
check_status()
{
	local status=$1
	local attr
	local expect
	local rv=0

	shift
	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x41 ${status} b
	sleep 1.5	# THMC50 values are cached for 1.2 seconds
	for attr in temp*_alarm temp*_fault
	do
		expect=0
		containsElement ${attr} "$@" && expect=1
		if [ "$(cat ${attr})" -ne ${expect} ]; then
			pr_err "${attr}: read $(cat ${attr}), expected ${expect} (status ${status})"
			rv=$((rv + 1))
		fi
	done
	return ${rv}
}

i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x13 0x4e b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x14 0x4e b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x17 0x64 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x18 0x64 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x19 0x00 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x20 0x20 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x26 0x27 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x27 0x37 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x2b 0x35 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x2c 0x81 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x37 0x35 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x38 0x81 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x39 0x35 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x3a 0x81 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x3e 0x49 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x3f 0xd2 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x40 0x2b b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x41 0x10 b

# may be auto-detected
do_instantiate thmc50 ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name pwm1 pwm1_mode
	temp1_alarm temp1_crit temp1_input temp1_max temp1_min
	temp2_alarm temp2_crit temp2_fault temp2_input temp2_max temp2_min
	)

vals=(thmc50 1 0 0 78000 55000 53000 -127000 0 78000 0 39000 53000 -127000)

permissions=("-r--r--r--" "-rw-r--r--" "-r--r--r--"
	"-r--r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--"
	"-r--r--r--" "-r--r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--"
	)

dotest attrs[@] vals[@] permissions[@]
rv=$?

check_limits 2
rv=$((rv + $?))

# Reading pwm1_mode must not read the chip, since that clears the alarms. If
# it did, temp1_input would be served from the cache.
sleep 1.5
cat pwm1_mode >/dev/null
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x27 0x22 b
if [ "$(cat temp1_input)" -ne 34000 ]; then
	pr_err "pwm1_mode: reading it updated the register cache"
	rv=$((rv + 1))
fi

check_status 0x01 temp1_alarm
rv=$((rv + $?))
check_status 0x20 temp2_alarm
rv=$((rv + $?))
check_status 0x80 temp2_fault
rv=$((rv + $?))

do_remove ${i2c_addr}

# Now test with adm1022 register set

regs=(ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff 5a 5a 02 ff 46 64 01 ff ff ff ff ff ff
	21 ff ff ff ff ff 20 25 ff ff ff 7f 00 ff ff ff
	ff ff ff ff ff ff ff 7f 00 7f 80 ff ff ff 41 c9
	ad 00 ff d5 04 ff ff 50 ff ff 01 ff 00 ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff 5a 5a 02 ff 46 64 01 ff ff ff ff ff ff
	21 ff ff ff ff ff 20 25 ff ff ff 7f 00 ff ff ff
	ff ff ff ff ff ff ff 7f 00 7f 80 ff ff ff ff c9
	ad 00 ff d5 04 ff ff 50 ff ff 01 ff 00 ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
)

install_regs ${i2c_adapter} ${i2c_addr} regs[@] b

do_instantiate adm1022 ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs+=(temp3_alarm temp3_crit temp3_fault temp3_input temp3_max temp3_min)

vals=(adm1022 1 0 0 90000 37000 127000 -128000 0 90000 0 32000 127000 0 0 90000 0
	33000 127000 0)

permissions+=("-r--r--r--" "-r--r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--")

dotest attrs[@] vals[@] permissions[@]
rv=$((rv + $?))

check_limits 3
rv=$((rv + $?))

check_status 0x02 temp3_alarm
rv=$((rv + $?))
check_status 0x04 temp3_fault
rv=$((rv + $?))

modprobe -r i2c-stub 2>/dev/null
modprobe -r thmc50

exit ${rv}

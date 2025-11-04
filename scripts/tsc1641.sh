#!/bin/bash

# verbose="-v"
verbose=""

i2c_addr=0x40
driver=tsc1641

dir=$(dirname $0)
. ${dir}/common.sh

regs_tsc1641=(
	3f00 5302 c00d 5300 5002 3300 0000 0000
	f401 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0000 0000
	0000 0000 0000 0000 0000 0000 0600 0010
)

attrs_tsc1641=(name
	curr1_input curr1_max curr1_max_alarm curr1_min curr1_min_alarm
	in0_input in0_max in0_max_alarm in0_min in0_min_alarm
	power1_input power1_max power1_max_alarm
	shunt_resistor
	temp1_input temp1_max temp1_max_alarm
	update_interval
)

vals_tsc1641=(
	tsc1641
	1480 0 0 0 0
	7040 0 0 0 0
	2075000 0 0
	1000
	25500 0 0
	1
)

permissions_tsc1641=(
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	)

runtest()
{
    local chip=$1
    local regs=("${!2}")
    local attrs=("${!3}")
    local vals=("${!4}")
    local permissions=("${!5}")
    local rv
    local i

    echo Testing ${chip} ...

    modprobe -r ${driver}

    load_i2c_stub ${i2c_addr}

    install_regs ${i2c_adapter} ${i2c_addr} regs[@] w

    do_instantiate ${chip} ${i2c_addr} 2>/dev/null

    getbasedir ${i2c_addr}

    cd ${basedir}

    # i2cdump -y -f ${i2c_adapter} ${i2c_addr} w
    # grep . * 2>/dev/null
    # ls -l

    dotest attrs[@] vals[@]
    rv=$?

    check_range -r -q -d 1 ${verbose} "curr1_min"
    rv=$(($? + rv))

    check_range -r -q -d 1 ${verbose} "curr1_max"
    rv=$(($? + rv))

    check_range -r -q -d 0 ${verbose} "in0_min"
    rv=$(($? + rv))

    check_range -r -q -d 0 ${verbose} "in0_max"
    rv=$(($? + rv))

    check_range -r -q -d 12500 ${verbose} "power1_max"
    rv=$(($? + rv))

    check_range -r -q -d 250 ${verbose} "temp1_max"
    rv=$(($? + rv))

    check_range -r -q -d 4 ${verbose} "shunt_resistor"
    rv=$(($? + rv))

    check_range -r -q -d 8 ${verbose} "update_interval"
    rv=$(($? + rv))

    modprobe -r i2c-stub 2>/dev/null
    return ${rv}
}


runtest tsc1641 regs_tsc1641[@] attrs_tsc1641[@] vals_tsc1641[@] permissions_tsc1641[@]
rv=$?

exit ${rv}

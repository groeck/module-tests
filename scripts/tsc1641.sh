#!/bin/bash

# verbose="-v"
verbose=""

i2c_addr=0x40
driver=tsc1641

dir=$(dirname $0)
. ${dir}/common.sh

regs_tsc1641=(
	003f 0253 0dc0 0053 0250 0033 0000 0000
	01f4 0000 0000 0000 0000 0000 0000 0000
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
	0000 0000 0000 0000 0000 0000 0006 1000
)

attrs_tsc1641=(name
	curr1_crit curr1_crit_alarm curr1_input curr1_lcrit curr1_lcrit_alarm
	in0_crit in0_crit_alarm in0_input in0_lcrit in0_lcrit_alarm
	power1_crit power1_crit_alarm power1_input
	shunt_resistor
	temp1_crit temp1_crit_alarm temp1_input
	update_interval
)

vals_tsc1641=(
	tsc1641
	0 0 51205 0 0
	0 0 98330 0 0
	0 0 531200000
	1000
	0 0 6528000
	1
)

permissions_tsc1641=(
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
	"-r--r--r--"
	"-rw-r--r--"
	"-rw-r--r--"
	"-r--r--r--"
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

    check_range -r -q -d 1 ${verbose} "curr1_lcrit"
    rv=$(($? + rv))

    check_range -r -q -d 1 ${verbose} "curr1_crit"
    rv=$(($? + rv))

    check_range -r -q -d 0 ${verbose} "in0_lcrit"
    rv=$(($? + rv))

    check_range -r -q -d 0 ${verbose} "in0_crit"
    rv=$(($? + rv))

    check_range -r -q -d 0 ${verbose} "power1_crit"
    rv=$(($? + rv))

    check_range -r -q -d 250 ${verbose} "temp1_crit"
    rv=$(($? + rv))

    check_range -r -q -d 0 ${verbose} "shunt_resistor"
    rv=$(($? + rv))

    check_range -r -q -d 8 ${verbose} "update_interval"
    rv=$(($? + rv))

    modprobe -r i2c-stub 2>/dev/null
    return ${rv}
}


runtest tsc1641 regs_tsc1641[@] attrs_tsc1641[@] vals_tsc1641[@] permissions_tsc1641[@]
rv=$?

exit ${rv}

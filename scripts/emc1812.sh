#!/bin/bash

i2c_addr=0x4c
driver="emc1812"

dir=$(dirname $0)
. ${dir}/common.sh

regs_emc1812=(
	16 80 8c 00 06 46 c9 46 c9 00 06 46 c9 46 c9 00
	00 00 5e 00 00 00 78 5a 00 00 00 00 00 00 00 00
	46 a0 70 00 00 00 00 12 12 00 00 00 00 00 00 00
	00 12 00 00 00 00 00 00 00 12 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 81 54 00
)

attrs_emc1812=(name
	temp1_crit temp1_crit_alarm temp1_crit_hyst
	temp1_input
	temp1_label
	temp1_max temp1_max_alarm temp1_max_hyst
	temp1_min temp1_min_alarm temp1_min_hyst
	temp2_crit temp2_crit_alarm temp2_crit_hyst temp2_fault
	temp2_input
	temp2_max temp2_max_alarm temp2_max_hyst
	temp2_min temp2_min_alarm temp2_min_hyst
	update_interval
)

vals_emc1812=(emc1812
	6000 0 -4000
	-64000
	internal_diode
	6000 0 -4000
	137000 0 147000
	4294903296 0 4294893296 0
	-64000
	6000 0 -4000
	137000 0 147000
	250
)

permissions_emc1812=(
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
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
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
)

regs_emc1813=(
	16 80 8c 00 06 46 c9 46 c9 00 06 46 c9 46 c9 00
	00 00 5e 00 00 00 78 5a 00 00 00 00 00 00 00 00
	46 a0 70 00 00 00 00 12 12 00 00 00 00 00 00 00
	00 12 00 00 00 00 00 00 00 12 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 87 54 00
)

attrs_emc1813=(name
	temp1_crit temp1_crit_alarm temp1_crit_hyst
	temp1_input
	temp1_label
	temp1_max temp1_max_alarm temp1_max_hyst
	temp1_min temp1_min_alarm temp1_min_hyst
	temp2_crit temp2_crit_alarm temp2_crit_hyst
	temp2_fault
	temp2_input
	temp2_max temp2_max_alarm temp2_max_hyst
	temp2_min temp2_min_alarm temp2_min_hyst
	temp3_crit temp3_crit_alarm temp3_crit_hyst
	temp3_fault
	temp3_input
	temp3_max temp3_max_alarm temp3_max_hyst
	temp3_min temp3_min_alarm temp3_min_hyst
	update_interval
)

vals_emc1813=(emc1813
	6000 0 -4000
	-64000
	internal_diode
	6000 0 -4000
	137000 0 147000
	4294903296 0 4294893296
	0
	-64000
	6000 0 -4000
	137000 0 147000
	4294903296 0 4294893296
	0
	-64000
	4294903546 0 4294893546
	56000 0 66000
	250
)

permissions_emc1813=(
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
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
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
)

runtest()
{
    local chip=$1
    local channels=$2
    local regs=("${!3}")
    local attrs=("${!4}")
    local vals=("${!5}")
    local permissions=("${!6}")
    local rv
    local i

    echo Testing ${chip} ...

    modprobe -r "${driver}"

    load_i2c_stub ${i2c_addr}

    install_regs ${i2c_adapter} ${i2c_addr} regs[@]

    # may be auto-detected
    do_instantiate ${chip} ${i2c_addr} 2>/dev/null

    getbasedir ${i2c_addr}

    cd ${basedir}

    # grep . * 2>/dev/null
    # ls -l

    dotest attrs[@] vals[@] permissions[@]
    rv=$?

    for i in $(seq 1 ${channels}); do
	check_range -i -b ${basedir} -s 200 -d 500 -r -q temp${i}_crit
	rv=$(($? + ${rv}))
	check_range -i -b ${basedir} -s 200 -d 500 -r -q temp${i}_crit_hyst
	rv=$(($? + ${rv}))
	check_range -i -b ${basedir} -s 200 -d 500 -r -q temp${i}_min
	rv=$(($? + ${rv}))
	# check_range -i -b ${basedir} -s 200 -d 500 -r -q temp${i}_min_hyst
	# rv=$(($? + ${rv}))
	check_range -i -b ${basedir} -s 200 -d 500 -r -q temp${i}_max
	rv=$(($? + ${rv}))
	# check_range -i -b ${basedir} -s 200 -d 500 -r -q temp${i}_max_hyst
	# rv=$(($? + ${rv}))
    done

    check_range -b ${basedir} -s 200 -d 8000 -r -q update_interval
    rv=$(($? + ${rv}))

    modprobe -r i2c-stub 2>/dev/null

    return ${rv}
}

rv=0

runtest emc1812 2 regs_emc1812[@] attrs_emc1812[@] vals_emc1812[@] permissions_emc1812[@]
rv=$(($? + ${rv}))
runtest emc1813 3 regs_emc1813[@] attrs_emc1813[@] vals_emc1813[@] permissions_emc1813[@]
rv=$(($? + ${rv}))

modprobe -r "${driver}"

exit ${rv}

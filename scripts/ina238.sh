#!/bin/bash

verbose=""

i2c_addr=0x40
driver=ina238

dir=$(dirname $0)
. ${dir}/common.sh

regs_ina228=(
	0000 6afb 0010 0000 bc3e 9e02 fe0b bc3e
	9102 0200 1d00 0320 ff7f 0080 ff7f 0000
	ff7f ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff 0000 ffff ffff
	ffff ffff ffff ffff ffff ffff 4954 8122

)

attrs_ina228=(name
	curr1_input
	curr1_max
	curr1_max_alarm
	curr1_min
	curr1_min_alarm
	energy1_input
	in0_input
	in0_max
	in0_max_alarm
	in0_min
	in0_min_alarm
	in1_input
	in1_max
	in1_max_alarm
	in1_min
	in1_min_alarm
	power1_input
	power1_max
	power1_max_alarm
	temp1_input
	temp1_max
	temp1_max_alarm
)

vals_ina228=(
	ina228
	31748 65534 0 -65536 0
	13630668800
	79 164 0 -164 0
	1635 102397 0 0
	0
	52428800 6710784000 0
	23984 255992 0
)

permissions_ina228=(
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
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
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
)

regs_ina238=(
	0000 64f6 0040 0000 3333 2341 3000 3333
	0112 0000 0000 0100 ff7f 0080 0000 ff7f
	ff7f ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff 4954 8123
)

attrs_ina238=(name
	curr1_input curr1_max curr1_max_alarm
	curr1_min curr1_min_alarm
	in0_input in0_max in0_max_alarm
	in0_min in0_min_alarm
	in1_input in1_max in1_max_alarm
	in1_min in1_min_alarm
	power1_input power1_max power1_max_alarm
	temp1_input temp1_max temp1_max_alarm
)

vals_ina238=(
	ina238
	26214 65534 0
	-65536 0
	66 164 0
	-164 0
	52109 0 0
	102397 0
	471859200 6710784000 0
	375 255875 0
)

permissions_ina238=(
	"-r--r--r--"
	"-rw-r--r--"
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
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
)

regs_ina700=(
	3000 6afb ffff ffff ffff 760d 300b 5a06
	5501 0000 0000 0320 ff7f 0080 ff7f 0000
	f07f ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff 0000 ffff ffff
	ffff ffff ffff ffff ffff ffff 4954 6227
)

attrs_ina700=(name
	curr1_input curr1_max curr1_max_alarm
	curr1_min curr1_min_alarm
	energy1_input
	in0_input in0_max in0_max_alarm
	in0_min in0_min_alarm
	in1_input in1_max in1_max_alarm
	in1_min in1_min_alarm
	power1_input power1_max power1_max_alarm
	temp1_input temp1_max temp1_max_alarm
)

vals_ina700=(
	ina700
	780 15728 0
	-15729 0
	3271360512
	8 164 0
	-164 0
	10769 102397 0
	0 0
	6291456 1610588160 0
	22375 255875 0
)

permissions_ina700=(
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
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
)

regs_ina780=(
	3000 6afb ffff ffff ffff 760d 300b 5a06
	5501 0000 0000 0320 ff7f 0080 ff7f 0000
	f07f ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff 0000 ffff ffff
	ffff ffff ffff ffff ffff ffff 4954 6227
)

attrs_ina780=(name
	curr1_input curr1_max curr1_max_alarm
	curr1_min curr1_min_alarm
	energy1_input
	in0_input in0_max in0_max_alarm
	in0_min in0_min_alarm
	in1_input in1_max in1_max_alarm
	in1_min in1_min_alarm
	power1_input power1_max power1_max_alarm
	temp1_input temp1_max temp1_max_alarm
)

vals_ina780=(
	ina780
	3902 78641 0
	-78643 0
	16356802560
	8 164 0
	-164 0
	10769 102397 0
	0 0
	31457280 8052940800 0
	22375 255875 0
)

permissions_ina780=(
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
	"-r--r--r--"
	"-rw-r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-rw-r--r--"
)

regs_sq52206=(
	0000 64f6 0040 0000 1234 760d 300b 1234
	5501 0000 0000 0320 ff7f 0080 ff7f 0000
	f07f ffff ffff ffff ffff ffff ffff ffff
	ffff ffff ffff ffff ffff ffff ffff ffff
	7111 ffff ffff
)

attrs_sq52206=(name
	curr1_input curr1_max curr1_max_alarm
	curr1_min curr1_min_alarm
	energy1_input
	in0_input in0_max in0_max_alarm
	in0_min in0_min_alarm
	in1_input in1_max in1_max_alarm
	in1_min in1_min_alarm
	power1_input power1_input_highest power1_max power1_max_alarm
	temp1_input temp1_max temp1_max_alarm
)

vals_sq52206=(
	sq52206
	26660 65534 0
	-65536 0
	16356802560
	67 164 0
	-164 0
	12923 122876 0
	0 0
	31457280 566230560 8052940800 0
	22375 255875 0
)

permissions_sq52206=(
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

    dotest attrs[@] vals[@]
    rv=$?

    for i in $(seq 0 1); do
	if [[ -e "in${i}_min" ]]; then
	    check_range -r -q -d 5 ${verbose} "in${i}_min"
	    v=$(($? + rv))
	    check_range -r -q -d 5 ${verbose} "in${i}_max"
	    v=$(($? + rv))
	fi
    done

    check_range -r -q -d 10 ${verbose} "curr1_min"
    rv=$(($? + rv))

    check_range -r -q -d 10 ${verbose} "curr1_max"
    rv=$(($? + rv))

    check_range -r -q -d 62 ${verbose} "temp1_max"
    rv=$(($? + rv))

    check_range -r -q -d 200000 ${verbose} "power1_max"
    rv=$(($? + rv))

    modprobe -r i2c-stub 2>/dev/null
    return ${rv}
}


runtest ina228 regs_ina228[@] attrs_ina228[@] vals_ina228[@] permissions_ina228[@]
rv=$?
runtest ina238 regs_ina238[@] attrs_ina238[@] vals_ina238[@] permissions_ina238[@]
rv=$?
runtest ina700 regs_ina700[@] attrs_ina700[@] vals_ina700[@] permissions_ina700[@]
rv=$?
runtest ina780 regs_ina780[@] attrs_ina780[@] vals_ina780[@] permissions_ina780[@]
rv=$?
runtest sq52206 regs_sq52206[@] attrs_sq52206[@] vals_sq52206[@] permissions_sq52206[@]
rv=$?

exit ${rv}

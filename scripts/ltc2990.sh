#!/bin/bash

i2c_addr=0x4c

dir=$(dirname $0)
. ${dir}/common.sh

regs_ltc2990_m0=(00 18 00 00 01 90 07 d0 2c cd 7d 80 7c 29 20 00)
attrs_ltc2990_m0=(in0_input in1_input in2_input temp1_input temp3_input name)
vals_ltc2990_m0=(5000 546 3437 16000 -48000 ltc2990)
permissions_ltc2990_m0=(
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
)

regs_ltc2990_m1=(00 19 00 00 01 90 07 d0 2c cd 7d 80 7c 29 20 00)
attrs_ltc2990_m1=(curr1_input in0_input temp1_input temp3_input name)
vals_ltc2990_m1=(34800 5000 16000 -48000 ltc2990)
permissions_ltc2990_m1=(
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
)

regs_ltc2990_m2=(00 1a 00 00 01 90 07 d0 2c 4d 7d 80 7c 29 20 00)
attrs_ltc2990_m2=(curr1_input in0_input in3_input in4_input temp1_input name)
vals_ltc2990_m2=(34800 5000 -234 -312 16000 ltc2990)
permissions_ltc2990_m2=(
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
)

regs_ltc2990_m3=(00 1b 00 00 01 90 07 d0 2c 4d 7d 80 7c 29 20 00)
attrs_ltc2990_m3=(in0_input in3_input in4_input temp1_input temp2_input name)
vals_ltc2990_m3=(5000 -234 -312 16000 112000 ltc2990)
permissions_ltc2990_m3=(
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
)

regs_ltc2990_m4=(00 1c 00 00 01 90 07 d0 2c 4d 7d 80 7c 29 20 00)
attrs_ltc2990_m4=(curr2_input in0_input temp1_input temp2_input name)
vals_ltc2990_m4=(-14914 5000 16000 112000 ltc2990)
permissions_ltc2990_m4=(
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
)

regs_ltc2990_m5=(00 1d 00 00 01 90 07 d0 2c 4d 7d 80 7c 29 20 00)
attrs_ltc2990_m5=(in0_input temp1_input temp2_input temp3_input name)
vals_ltc2990_m5=(5000 16000 112000 -48000 ltc2990)
permissions_ltc2990_m5=(
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
)

regs_ltc2990_m6=(00 1e 00 00 01 90 07 d0 2c 4d 7d 80 7c 29 20 00)
attrs_ltc2990_m6=(curr1_input curr2_input in0_input temp1_input name)
vals_ltc2990_m6=(34800 -14914 5000 16000 ltc2990)
permissions_ltc2990_m6=(
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
)

regs_ltc2990_m7=(00 1f 00 00 01 90 07 d0 2c 4d 7d 80 7c 29 20 00)
attrs_ltc2990_m7=(in0_input in1_input in2_input in3_input in4_input temp1_input name)
vals_ltc2990_m7=(5000 546 3437 -234 -312 16000 ltc2990)
permissions_ltc2990_m7=(
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
)

runtest()
{
    local chip=$1
    local regs=("${!2}")
    local attrs=("${!3}")
    local vals=("${!4}")
    local permissions=("${!5}")
    local rv

    load_i2c_stub ${i2c_addr}

    install_regs ${i2c_adapter} ${i2c_addr} regs[@] b

    # may be auto-detected
    do_instantiate ${chip} ${i2c_addr} 2>/dev/null

    getbasedir ${i2c_addr}

    cd ${basedir}

    # ls -l
    # grep . *

    dotest attrs[@] vals[@] permissions[@]
    rv=$?

    modprobe -r i2c-stub 2>/dev/null
    modprobe -r ltc2990

    return ${rv}
}

rv=0
runtest ltc2990 regs_ltc2990_m0[@] attrs_ltc2990_m0[@] vals_ltc2990_m0[@] permissions_ltc2990_m0[@]
rv=$?
runtest ltc2990 regs_ltc2990_m1[@] attrs_ltc2990_m1[@] vals_ltc2990_m1[@] permissions_ltc2990_m1[@]
rv+=$((rv + $?))
runtest ltc2990 regs_ltc2990_m2[@] attrs_ltc2990_m2[@] vals_ltc2990_m2[@] permissions_ltc2990_m2[@]
rv+=$((rv + $?))
runtest ltc2990 regs_ltc2990_m3[@] attrs_ltc2990_m3[@] vals_ltc2990_m3[@] permissions_ltc2990_m3[@]
rv+=$((rv + $?))
runtest ltc2990 regs_ltc2990_m4[@] attrs_ltc2990_m4[@] vals_ltc2990_m4[@] permissions_ltc2990_m4[@]
rv+=$((rv + $?))
runtest ltc2990 regs_ltc2990_m5[@] attrs_ltc2990_m5[@] vals_ltc2990_m5[@] permissions_ltc2990_m5[@]
rv+=$((rv + $?))
runtest ltc2990 regs_ltc2990_m6[@] attrs_ltc2990_m6[@] vals_ltc2990_m6[@] permissions_ltc2990_m6[@]
rv+=$((rv + $?))
runtest ltc2990 regs_ltc2990_m7[@] attrs_ltc2990_m7[@] vals_ltc2990_m7[@] permissions_ltc2990_m7[@]
rv+=$((rv + $?))

exit ${rv}

#!/bin/bash

i2c_addr=0x3f

dir=$(dirname $0)
. ${dir}/common.sh

attrs_ad7416=(name temp1_input temp1_max temp1_max_hyst)
vals_ad7416=(ad7416 46000 80000 75000)

# i2c-stub returns the same ADC value for all channels
attrs_ad7417=(name temp1_input temp1_max temp1_max_hyst
	in1_input in2_input in3_input in4_input)
vals_ad7417=(ad7417 46000 80000 75000 2498 2498 2498 2498)

attrs_ad7418=(name temp1_input temp1_max temp1_max_hyst in1_input)
vals_ad7418=(ad7418 46000 80000 75000 2498)

permissions=("-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--"
	"-r--r--r--" "-r--r--r--" "-r--r--r--" "-r--r--r--")

runtest()
{
	local chip=$1
	local attrs=("${!2}")
	local vals=("${!3}")
	local rv

	load_i2c_stub ${i2c_addr}

	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x0 0x402e w	# temperature
	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x1 0x0000 w	# configuration
	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x2 0x004b w	# hysteresis
	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x3 0x0050 w	# over-temperature
	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x4 0xc0ff w	# ADC
	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x5 0x0000 w	# configuration 2

	do_instantiate ${chip} ${i2c_addr} 2>/dev/null

	getbasedir ${i2c_addr}

	cd ${basedir}

	dotest attrs[@] vals[@] permissions[@]
	rv=$?

	check_range -b ${basedir} -d 250 -r -q temp1_max
	rv=$((rv + $?))
	check_range -b ${basedir} -d 250 -r -q temp1_max_hyst
	rv=$((rv + $?))

	# Registers are cached for 1.5 seconds
	writeattr temp1_max 60500
	writeattr temp1_max_hyst -10000
	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x0 0x00f6 w
	i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x4 0x0080 w
	sleep 2
	vals=(${chip} -10000 60500 -10000 1250 1250 1250 1250)
	dotest attrs[@] vals[@]
	rv=$((rv + $?))

	modprobe -r i2c-stub 2>/dev/null

	return ${rv}
}

runtest ad7416 attrs_ad7416[@] vals_ad7416[@]
rv=$?
runtest ad7417 attrs_ad7417[@] vals_ad7417[@]
rv=$((rv + $?))
runtest ad7418 attrs_ad7418[@] vals_ad7418[@]
rv=$((rv + $?))

modprobe -r ad7418

exit ${rv}

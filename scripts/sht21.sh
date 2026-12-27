#!/bin/bash

i2c_addr=0x4c

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xe3 0x1080 w	# temperature
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xe5 0x1050 w	# humidity

do_instantiate sht21 ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name humidity1_input temp1_input)
error_test ${i2c_adapter} attrs[@]
rv=$?

# eic is read with plain I2C transfers, which i2c-stub does not support.
# Only check that it exists and has the right permissions. The "Operation not
# supported" messages are expected.
attrs=(name humidity1_input temp1_input eic)
vals=(sht21 33093 41052 "")
permissions=(
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
)

dotest attrs[@] vals[@] permissions[@]
rv=$((rv + $?))

# The driver caches measurements for 500 ms.
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xe3 0x2060 w
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0xe5 0x3070 w
sleep 1
attrs=(humidity1_input temp1_input)
vals=(48779 19130)
for i in 0 1; do
	if [ "$(cat ${attrs[$i]})" != "${vals[$i]}" ]; then
		pr_err "${attrs[$i]}: read $(cat ${attrs[$i]}), expected ${vals[$i]}"
		rv=$((rv + 1))
	fi
done

modprobe -r i2c-stub 2>/dev/null
modprobe -r sht21

exit ${rv}

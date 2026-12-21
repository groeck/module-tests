#!/bin/bash

i2c_addr=0x48
chip=tc74

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x00 0x19 b	# temperature 25 C
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x01 0x40 b	# config: data ready

do_instantiate ${chip} ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name temp1_input)
vals=(tc74 25000)
permissions=(
	"-r--r--r--"
	"-r--r--r--"
)

dotest attrs[@] vals[@] permissions[@]
rv=$?

# The driver caches the temperature for 250 ms.
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x00 0xf6 b	# -10 C
sleep 1
if [ "$(cat temp1_input)" != "-10000" ]; then
	pr_err "temp1_input: read $(cat temp1_input), expected -10000"
	rv=$((rv + 1))
fi

# Without the data ready bit, reading the temperature must fail.
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x01 0x00 b
sleep 1
if cat temp1_input >/dev/null 2>&1; then
	pr_err "temp1_input: read succeeded without data ready"
	rv=$((rv + 1))
fi
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x01 0x40 b
if [ "$(cat temp1_input)" != "-10000" ]; then
	pr_err "temp1_input: read $(cat temp1_input) after data ready, expected -10000"
	rv=$((rv + 1))
fi

modprobe -r i2c-stub 2>/dev/null
modprobe -r ${chip}

exit ${rv}

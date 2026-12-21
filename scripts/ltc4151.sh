#!/bin/bash

i2c_addr=0x6f
chip=ltc4151

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

# 12-bit ADC values, (MSB << 4) | (LSB >> 4)
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x00 0x10 b	# sense: 256 * 20 uV / 1 mOhm
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x01 0x00 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x02 0x30 b	# VIN: 768 * 25 mV
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x03 0x00 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x04 0x80 b	# ADIN: 2048 * 500 uV
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x05 0x00 b

do_instantiate ${chip} ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name in1_input in2_input curr1_input)
vals=(ltc4151 19200 1024 5120)
permissions=(
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
)

dotest attrs[@] vals[@] permissions[@]
rv=$?

# Use the low nibbles too. The driver caches values for 1/6 second.
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x00 0xff b	# sense: 4095
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x01 0xf0 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x02 0x01 b	# VIN: 31
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x03 0xf0 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x04 0x00 b	# ADIN: 3
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x05 0x30 b
sleep 1

vals=(ltc4151 775 1 81900)
dotest attrs[@] vals[@]
rv=$((rv + $?))

modprobe -r i2c-stub 2>/dev/null
modprobe -r ${chip}

exit ${rv}

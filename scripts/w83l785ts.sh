#!/bin/bash

i2c_addr=0x2e
chip=w83l785ts

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x4c 0xa3 b	# manufacturer ID
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x4d 0x5c b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x4e 0x70 b	# chip ID
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x27 0x1e b	# temperature 30 C
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x53 0x55 b	# over temperature 85 C

do_instantiate ${chip} ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

# Older kernels register the attributes on the I2C device. Its name
# attribute matches the one of the hwmon device.
attrs=(name temp1_input temp1_max)
vals=(${chip} 30000 85000)
permissions=(
	"-r--r--r--"
	"-r--r--r--"
	"-r--r--r--"
)

dotest attrs[@] vals[@] permissions[@]
rv=$?

# The driver caches register values for 2 seconds.
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x27 0xf6 b	# -10 C
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x53 0x46 b	# 70 C
sleep 3
vals=(${chip} -10000 70000)
dotest attrs[@] vals[@]
rv=$((rv + $?))

modprobe -r i2c-stub 2>/dev/null
modprobe -r ${chip}

exit ${rv}

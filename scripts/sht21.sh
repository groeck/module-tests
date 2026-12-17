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

ls -l
grep . *

attrs=(name humidity1_input temp1_input)
vals=(sht21 33093 41052)

error_test ${i2c_adapter} attrs[@]
rv=$?

echo error test done

dotest attrs[@] vals[@]
rv=$((rv + $?))

modprobe -r i2c-stub 2>/dev/null
modprobe -r sht21

exit ${rv}

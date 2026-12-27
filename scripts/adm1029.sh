#!/bin/bash

i2c_addr=0x2f
chip=adm1029

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

regs=(a0 10 03 01 7f 04 03 00 00 00 51 00 03 41 02 00
	00 05 51 51 51 51 51 51 3a 10 51 51 51 51 51 51
	ff ff 51 51 51 51 51 51 00 00 04 00 00 00 00 51
	00 00 00 51 51 51 51 51 00 00 00 00 00 00 00 51
	08 08 80 51 51 51 51 51 03 03 03 51 51 51 51 51
	00 80 51 51 51 51 51 51 00 00 51 51 51 51 51 51
	f0 f0 51 51 51 51 51 51 af af 51 51 51 51 51 51
	ff 00 51 51 51 51 51 51 ff ff 51 51 51 51 51 51
	2b 37 ff 51 51 51 51 51 f0 f0 f0 51 51 51 51 51
	3c 46 ff 51 51 51 51 51 37 41 ff 51 51 51 51 51
	19 23 80 51 51 51 51 51 ff ff 51 51 51 51 51 51
	00 00 51 51 51 51 51 51 06 00 51 51 51 51 51 51
	51 51 51 51 51 51 51 51 51 51 51 51 51 51 51 51
	51 51 51 51 51 51 51 51 51 51 51 51 51 51 51 51
	51 51 51 51 51 51 51 51 51 51 51 51 51 51 51 51
	51 51 51 51 51 51 51 51 51 51 51 51 51 51 51 51)

install_regs ${i2c_adapter} ${i2c_addr} regs[@] b

# may be auto-detected
do_instantiate ${chip} ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name fan1_div fan1_input fan1_min fan2_div fan2_input fan2_min temp1_input
	temp1_max temp1_min temp2_input temp2_max temp2_min temp3_input
	temp3_max temp3_min)
vals=(adm1029 2 0 0 2 0 0 25000 60000 55000 35000 70000 65000 -128000 -1000 -1000)
permissions=("-r--r--r--"
	"-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--"
	"-r--r--r--" "-r--r--r--" "-r--r--r--" "-r--r--r--" "-r--r--r--" "-r--r--r--"
	"-r--r--r--" "-r--r--r--" "-r--r--r--")

dotest attrs[@] vals[@] permissions[@]
rv=$?

values=(1 2 4)
failvals=(-1 0 8)
for f in 1 2
do
	check_values ${basedir} fan${f}_div values[@] failvals[@]
	rv=$((rv + $?))
done

# Fans running, each with its own divider. fan1_min and fan2_min use the
# divider of their fan. Registers are cached for two seconds.
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x68 0x40 b	# fan1_div 1
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x69 0xc5 b	# fan2_div 4
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x70 0x20 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x71 0x10 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x78 0x40 b
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x79 0x20 b
sleep 3
vals=(adm1029 1 7050 3525 4 3525 1762 25000 60000 55000 35000 70000 65000 -128000 -1000 -1000)
dotest attrs[@] vals[@]
rv=$((rv + $?))

# Setting the divider keeps the other configuration bits
writeattr fan2_div 2
if [ "$(i2cget -f -y ${i2c_adapter} ${i2c_addr} 0x69 b)" != "0x85" ]; then
	pr_err "fan2_div: unexpected configuration register value"
	rv=$((rv + 1))
fi
if [ "$(cat fan2_input)" -ne 7050 ]; then
	pr_err "fan2_input: read $(cat fan2_input), expected 7050 with fan2_div=2"
	rv=$((rv + 1))
fi

# No divider configured
i2cset -f -y ${i2c_adapter} ${i2c_addr} 0x68 0x00 b
sleep 3
for a in fan1_div fan1_input fan1_min
do
	if [ "$(cat ${a})" -ne 0 ]; then
		pr_err "${a}: read $(cat ${a}), expected 0"
		rv=$((rv + 1))
	fi
done

modprobe -r i2c-stub 2>/dev/null
modprobe -r ${chip}

exit ${rv}

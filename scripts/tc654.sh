#!/bin/bash

i2c_addr=0x1b
chip=tc654

dir=$(dirname $0)
. ${dir}/common.sh

load_i2c_stub ${i2c_addr}

regs=(28 50		# rpm
	14 1e		# fan fault thresholds
	0a		# configuration: 2 pulses per revolution for both fans
	00		# status
	07		# duty cycle
	54 00)

install_regs ${i2c_adapter} ${i2c_addr} regs[@] b

do_instantiate ${chip} ${i2c_addr} 2>/dev/null

getbasedir ${i2c_addr}

cd ${basedir}

attrs=(name fan1_input fan1_min fan1_alarm fan1_pulses
	fan2_input fan2_min fan2_alarm fan2_pulses pwm1 pwm1_mode)
vals=(tc654 2000 1000 0 2 4000 1500 0 2 160 0)
permissions=("-r--r--r--"
	"-r--r--r--" "-rw-r--r--" "-r--r--r--" "-rw-r--r--"
	"-r--r--r--" "-rw-r--r--" "-r--r--r--" "-rw-r--r--"
	"-rw-r--r--" "-rw-r--r--")

dotest attrs[@] vals[@] permissions[@]
rv=$?

check_reg()
{
	local val=$(i2cget -f -y ${i2c_adapter} ${i2c_addr} $1 b)

	if [ "${val}" != "$2" ]; then
		pr_err "$3: register $1 is ${val}, expected $2"
		return 1
	fi
	return 0
}

for f in 1 2
do
	check_range -b ${basedir} -l 0 -d 49 -r -q fan${f}_min
	rv=$((rv + $?))
	values=(1 2 4 8)
	failvals=(-1 0 3 16)
	check_values ${basedir} fan${f}_pulses values[@] failvals[@]
	rv=$((rv + $?))
done
check_reg 0x04 0x1e "fan pulses"
rv=$((rv + $?))

values=(0 1)
failvals=(-1 2)
check_values ${basedir} pwm1_mode values[@] failvals[@]
rv=$((rv + $?))
check_reg 0x04 0x3e pwm1_mode
rv=$((rv + $?))

# The chip supports 16 duty cycles, 0 is shutdown mode
pwmvals=(0 1 77 83 88 160 250 255)
pwmexp=(0 77 77 88 88 160 255 255)
pwmduty=(0x00 0x00 0x00 0x01 0x01 0x07 0x0f 0x0f)
pwmconf=(0x3f 0x3e 0x3e 0x3e 0x3e 0x3e 0x3e 0x3e)
i=0
while [ $i -lt ${#pwmvals[*]} ]
do
	if ! writeattr pwm1 ${pwmvals[$i]}; then
		pr_err "pwm1: failed to write ${pwmvals[$i]}"
		rv=$((rv + 1))
	elif [ "$(cat pwm1)" -ne ${pwmexp[$i]} ]; then
		pr_err "pwm1: wrote ${pwmvals[$i]}, read $(cat pwm1), expected ${pwmexp[$i]}"
		rv=$((rv + 1))
	fi
	check_reg 0x06 ${pwmduty[$i]} "pwm1=${pwmvals[$i]}"
	rv=$((rv + $?))
	check_reg 0x04 ${pwmconf[$i]} "pwm1=${pwmvals[$i]}"
	rv=$((rv + $?))
	i=$((i + 1))
done
for v in -1 256
do
	if writeattr pwm1 ${v}; then
		pr_err "pwm1: write of ${v} succeeded"
		rv=$((rv + 1))
	fi
done

# The cooling device has 17 states, 0 is shutdown mode
for c in /sys/class/thermal/cooling_device*
do
	if [ "$(cat ${c}/type 2>/dev/null)" != "${chip}" ]; then
		continue
	fi
	pwmexp=(0 77 160 255)
	i=0
	for state in 0 1 8 16
	do
		echo ${state} > ${c}/cur_state
		if [ "$(cat ${c}/cur_state)" != "${state}" -o "$(cat pwm1)" != "${pwmexp[$i]}" ]; then
			pr_err "cooling device state ${state}: read $(cat ${c}/cur_state), pwm1=$(cat pwm1)"
			rv=$((rv + 1))
		fi
		i=$((i + 1))
	done
done

# Registers are cached for one second. Bit 6 of the configuration register
# selects a resolution of 25 rpm.
regs=(28 50 14 1e 4a 01 07)
install_regs ${i2c_adapter} ${i2c_addr} regs[@] b
sleep 2
vals=(tc654 1000 1000 1 2 2000 1500 0 2 160 0)
dotest attrs[@] vals[@]
rv=$((rv + $?))

regs=(00 ff 00 ff 3d 02 0f)
install_regs ${i2c_adapter} ${i2c_addr} regs[@] b
sleep 2
vals=(tc654 0 0 0 4 12750 12750 1 8 0 1)
dotest attrs[@] vals[@]
rv=$((rv + $?))

modprobe -r i2c-stub 2>/dev/null
modprobe -r ${chip}

exit ${rv}

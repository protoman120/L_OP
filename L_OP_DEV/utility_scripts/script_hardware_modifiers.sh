#!/bin/bash

##################################################################
#IMPORTANT: SCRIPT DIRS SETUP (OPTIMIZATIONS)
source ./utility_scripts/script_directories.sh
source $SAVED_OPTIMIZATION_GOALS
source $SAVED_CPU_DATA
source $SAVED_RAM_DATA
source $SAVED_ROOT_STORAGE_DATA
source $SAVED_SWAP_STORAGE_DATA
source $SAVED_OS_DATA
source $SAVED_DE_DATA
source $SAVED_BOOTLOADER_DATA
##################################################################

set_cpu_class_modifier(){
	CPU_CLASS_MOD_MODE="$1"

	if [[ $CPU_CLASS_MOD_MODE == "low_to_high" ]]; then
		if [[ $CPU_CLASS == "verylow" ]]; then
			CPU_CLASS_MOD=1
		elif [[ $CPU_CLASS == "low" ]]; then
			CPU_CLASS_MOD=2
		elif [[ $CPU_CLASS == "mid" ]]; then
			CPU_CLASS_MOD=3
		elif [[ $CPU_CLASS == "high" ]]; then
			CPU_CLASS_MOD=4
		else
			CPU_CLASS_MOD=1
		fi
	elif [[ $CPU_CLASS_MOD_MODE == "high_to_low" ]]; then
		if [[ $CPU_CLASS == "high" ]]; then
			CPU_CLASS_MOD=1
		elif [[ $CPU_CLASS == "mid" ]]; then
			CPU_CLASS_MOD=2
		elif [[ $CPU_CLASS == "low" ]]; then
			CPU_CLASS_MOD=3
		elif [[ $CPU_CLASS == "verylow" ]]; then
			CPU_CLASS_MOD=4
		else
			CPU_CLASS_MOD=4
		fi
	fi

	echo $CPU_CLASS_MOD
}

set_ram_class_modifier(){
	RAM_CLASS_MOD_MODE="$1"

	if [[ $RAM_CLASS_MOD_MODE == "low_to_high" ]]; then
		if [[ $RAM_CLASS == "verylow" ]]; then
			RAM_CLASS_MOD=1
		elif [[ $RAM_CLASS == "low" ]]; then
			RAM_CLASS_MOD=2
		elif [[ $RAM_CLASS == "mid" ]]; then
			RAM_CLASS_MOD=3
		elif [[ $RAM_CLASS == "high" ]]; then
			RAM_CLASS_MOD=4
		elif [[ $RAM_CLASS == "veryhigh" ]]; then
			RAM_CLASS_MOD=5
		else
			RAM_CLASS_MOD=1
		fi
	elif [[ $RAM_CLASS_MOD_MODE == "high_to_low" ]]; then
		if [[ $RAM_CLASS == "veryhigh" ]]; then
			RAM_CLASS_MOD=1
		elif [[ $RAM_CLASS == "high" ]]; then
			RAM_CLASS_MOD=2
		elif [[ $RAM_CLASS == "mid" ]]; then
			RAM_CLASS_MOD=3
		elif [[ $RAM_CLASS == "low" ]]; then
			RAM_CLASS_MOD=4
		elif [[ $RAM_CLASS == "verylow" ]]; then
			RAM_CLASS_MOD=5
		else
			RAM_CLASS_MOD=5
		fi
	fi

	echo $RAM_CLASS_MOD
}

set_storage_device_modifier(){
	STORAGE_DEVICE_MOD_MODE="$1"

	if [[ $STORAGE_DEVICE_MOD_MODE == "low_to_high" ]]; then
		if [[ $STORAGE_DEVICE_TYPE == "hdd" ]]; then
			STORAGE_DEVICE_MOD=1
		elif [[ $STORAGE_DEVICE_TYPE == "usb" ]]; then
			STORAGE_DEVICE_MOD=2
		elif [[ $STORAGE_DEVICE_TYPE == "ssd" ]]; then
			STORAGE_DEVICE_MOD=3
		elif [[ $STORAGE_DEVICE_TYPE == "nvme" ]]; then
			STORAGE_DEVICE_MOD=4
		else
			STORAGE_DEVICE_MOD=1
		fi
	elif [[ $STORAGE_DEVICE_MOD_MODE == "high_to_low" ]]; then
		if [[ $STORAGE_DEVICE_TYPE == "nvme" ]]; then
			STORAGE_DEVICE_MOD=1
		elif [[ $STORAGE_DEVICE_TYPE == "ssd" ]]; then
			STORAGE_DEVICE_MOD=2
		elif [[ $STORAGE_DEVICE_TYPE == "usb" ]]; then
			STORAGE_DEVICE_MOD=3
		elif [[ $STORAGE_DEVICE_TYPE == "hdd" ]]; then
			STORAGE_DEVICE_MOD=4
		else
			STORAGE_DEVICE_MOD=4
		fi
	fi

	echo $STORAGE_DEVICE_MOD
}

if [[ "$1" == "set_cpu_class_modifier" ]]; then
    CPU_CLASS_MOD_MODE="$2"
    echo $(set_cpu_class_modifier $CPU_CLASS_MOD_MODE)
elif [[ "$1" == "set_ram_class_modifier" ]]; then
    RAM_CLASS_MOD_MODE="$2"
    echo $(set_ram_class_modifier $RAM_CLASS_MOD_MODE)
elif [[ "$1" == "set_storage_device_modifier" ]]; then
    STORAGE_DEVICE_MOD_MODE="$2"
    echo $(set_ram_class_modifier $STORAGE_DEVICE_MOD_MODE)
fi
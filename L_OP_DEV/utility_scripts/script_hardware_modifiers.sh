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
	else
		CPU_CLASS_MOD=1
	fi

	echo $CPU_CLASS_MOD
}

set_cpu_thread_class_modifier(){
	CPU_THREAD="$1"
	CPU_THREAD_CLASS_MOD_MODE="$2"

	CPU_THREAD_SAVED_DATA_FOLDER_DIR="$SAVED_CPU_THREAD_DATA_FOLDER/$CPU_THREAD"
	CPU_THREAD_SAVED_DATA_DIR="$CPU_THREAD_SAVED_DATA_FOLDER_DIR/$SAVED_CPU_THREAD_DATA_FILE_NAME"

	source "$CPU_THREAD_SAVED_DATA_DIR"

	if [[ $CPU_THREAD_CLASS_MOD_MODE == "low_to_high" ]]; then
		if [[ $CPU_THREAD_CLASS == "verylow" ]]; then
			CPU_THREAD_CLASS_MOD=1
		elif [[ $CPU_THREAD_CLASS == "low" ]]; then
			CPU_THREAD_CLASS_MOD=2
		elif [[ $CPU_THREAD_CLASS == "mid" ]]; then
			CPU_THREAD_CLASS_MOD=3
		elif [[ $CPU_THREAD_CLASS == "high" ]]; then
			CPU_THREAD_CLASS_MOD=4
		else
			CPU_THREAD_CLASS_MOD=1
		fi
	elif [[ $CPU_THREAD_CLASS_MOD_MODE == "high_to_low" ]]; then
		if [[ $CPU_THREAD_CLASS == "high" ]]; then
			CPU_THREAD_CLASS_MOD=1
		elif [[ $CPU_THREAD_CLASS == "mid" ]]; then
			CPU_THREAD_CLASS_MOD=2
		elif [[ $CPU_THREAD_CLASS == "low" ]]; then
			CPU_THREAD_CLASS_MOD=3
		elif [[ $CPU_THREAD_CLASS == "verylow" ]]; then
			CPU_THREAD_CLASS_MOD=4
		else
			CPU_THREAD_CLASS_MOD=4
		fi
	else
		CPU_THREAD_CLASS_MOD=1
	fi

	echo $CPU_THREAD_CLASS_MOD
}

set_cpu_temp_class_modifier(){
	CURRENT_CPU_TEMP_CLASS="$1"
	TARGET_CPU_TEMP_CLASS="$2"

	if [[ $CURRENT_CPU_TEMP_CLASS == "verylow" && $TARGET_CPU_TEMP_CLASS != "verylow" ]]; then
        if [[ $TARGET_CPU_TEMP_CLASS == "low" ]]; then
            CPU_TEMP_CLASS_MOD=1
        elif [[ $TARGET_CPU_TEMP_CLASS == "mid" ]]; then
            CPU_TEMP_CLASS_MOD=2
        elif [[ $TARGET_CPU_TEMP_CLASS == "high" ]]; then
            CPU_TEMP_CLASS_MOD=3
        elif [[ $TARGET_CPU_TEMP_CLASS == "veryhigh" ]]; then
            CPU_TEMP_CLASS_MOD=4
        fi
    elif [[ $CURRENT_CPU_TEMP_CLASS == "low" && $TARGET_CPU_TEMP_CLASS != "low" ]]; then
        if [[ $TARGET_CPU_TEMP_CLASS == "verylow" ]]; then
            CPU_TEMP_CLASS_MOD=-1
        elif [[ $TARGET_CPU_TEMP_CLASS == "mid" ]]; then
            CPU_TEMP_CLASS_MOD=1
        elif [[ $TARGET_CPU_TEMP_CLASS == "high" ]]; then
            CPU_TEMP_CLASS_MOD=2
        elif [[ $TARGET_CPU_TEMP_CLASS == "veryhigh" ]]; then
            CPU_TEMP_CLASS_MOD=3
        fi
    elif [[ $CURRENT_CPU_TEMP_CLASS == "mid" && $TARGET_CPU_TEMP_CLASS != "mid" ]]; then
        if [[ $TARGET_CPU_TEMP_CLASS == "verylow" ]]; then
            CPU_TEMP_CLASS_MOD=-2
        elif [[ $TARGET_CPU_TEMP_CLASS == "low" ]]; then
            CPU_TEMP_CLASS_MOD=-1
        elif [[ $TARGET_CPU_TEMP_CLASS == "high" ]]; then
            CPU_TEMP_CLASS_MOD=1
        elif [[ $TARGET_CPU_TEMP_CLASS == "veryhigh" ]]; then
            CPU_TEMP_CLASS_MOD=2
        fi
    elif [[ $CURRENT_CPU_TEMP_CLASS == "high" && $TARGET_CPU_TEMP_CLASS != "high" ]]; then
        if [[ $TARGET_CPU_TEMP_CLASS == "verylow" ]]; then
            CPU_TEMP_CLASS_MOD=-3
        elif [[ $TARGET_CPU_TEMP_CLASS == "low" ]]; then
            CPU_TEMP_CLASS_MOD=-2
        elif [[ $TARGET_CPU_TEMP_CLASS == "mid" ]]; then
            CPU_TEMP_CLASS_MOD=-1
        elif [[ $TARGET_CPU_TEMP_CLASS == "veryhigh" ]]; then
            CPU_TEMP_CLASS_MOD=1
        fi
    elif [[ $CURRENT_CPU_TEMP_CLASS == "veryhigh" && $TARGET_CPU_TEMP_CLASS != "veryhigh" ]]; then
        if [[ $TARGET_CPU_TEMP_CLASS == "verylow" ]]; then
            CPU_TEMP_CLASS_MOD=-4
        elif [[ $TARGET_CPU_TEMP_CLASS == "low" ]]; then
            CPU_TEMP_CLASS_MOD=-3
        elif [[ $TARGET_CPU_TEMP_CLASS == "mid" ]]; then
            CPU_TEMP_CLASS_MOD=-2
        elif [[ $TARGET_CPU_TEMP_CLASS == "high" ]]; then
            CPU_TEMP_CLASS_MOD=-1
        fi
	elif [[ $CURRENT_CPU_TEMP_CLASS == "critical" ]]; then
		CPU_TEMP_CLASS_MOD=-5
	else
		CPU_TEMP_CLASS_MOD=0
    fi

	echo $CPU_TEMP_CLASS_MOD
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
	else
		RAM_CLASS_MOD=1
	fi

	echo $RAM_CLASS_MOD
}

set_ram_pressure_modifier(){
	CURRENT_RAM_PRESSURE="$1"
	TARGET_RAM_PRESSURE="$2"

	if [[ $CURRENT_RAM_PRESSURE == "verylow" && $TARGET_RAM_PRESSURE != "verylow" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            RAM_RESSURE_MOD=-1
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            RAM_RESSURE_MOD=-2
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            RAM_RESSURE_MOD=-3
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            RAM_RESSURE_MOD=-4
        fi
    elif [[ $CURRENT_RAM_PRESSURE == "low" && $TARGET_RAM_PRESSURE != "low" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            RAM_RESSURE_MOD=1
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            RAM_RESSURE_MOD=-1
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            RAM_RESSURE_MOD=-2
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            RAM_RESSURE_MOD=-3
        fi
    elif [[ $CURRENT_RAM_PRESSURE == "mid" && $TARGET_RAM_PRESSURE != "mid" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            RAM_RESSURE_MOD=2
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            RAM_RESSURE_MOD=1
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            RAM_RESSURE_MOD=-1
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            RAM_RESSURE_MOD=-2
        fi
    elif [[ $CURRENT_RAM_PRESSURE == "high" && $TARGET_RAM_PRESSURE != "high" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            RAM_RESSURE_MOD=3
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            RAM_RESSURE_MOD=2
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            RAM_RESSURE_MOD=1
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            RAM_RESSURE_MOD=-1
        fi
    elif [[ $CURRENT_RAM_PRESSURE == "veryhigh" && $TARGET_RAM_PRESSURE != "veryhigh" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            RAM_RESSURE_MOD=4
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            RAM_RESSURE_MOD=3
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            RAM_RESSURE_MOD=2
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            RAM_RESSURE_MOD=1
        fi
    elif [[ $RAM_PRESSURE == "critical" ]]; then
        RAM_RESSURE_MOD=10
	else
		RAM_RESSURE_MOD=0
    fi

	echo $RAM_RESSURE_MOD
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
	else
		STORAGE_DEVICE_MOD=1
	fi

	echo $STORAGE_DEVICE_MOD
}


if [[ "$1" == "set_cpu_class_modifier" ]]; then

    CPU_CLASS_MOD_MODE="$2"
    echo $(set_cpu_class_modifier $CPU_CLASS_MOD_MODE)

elif [[ "$1" == "set_cpu_thread_class_modifier" ]]; then

    CPU_THREAD_CLASS_MOD_MODE="$2"
	CPU_THREAD="$3"
    echo $(set_cpu_thread_class_modifier $CPU_THREAD $CPU_THREAD_CLASS_MOD_MODE)

elif [[ "$1" == "set_cpu_temp_class_modifier" ]]; then

	CURRENT_CPU_TEMP_CLASS="$2"
	TARGET_CPU_TEMP_CLASS="$3"
	echo $(set_cpu_temp_class_modifier $CURRENT_CPU_TEMP_CLASS $TARGET_CPU_TEMP_CLASS)

elif [[ "$1" == "set_ram_class_modifier" ]]; then

    RAM_CLASS_MOD_MODE="$2"
    echo $(set_ram_class_modifier $RAM_CLASS_MOD_MODE)

elif [[ "$1" == "set_ram_pressure_modifier" ]]; then

    CURRENT_RAM_PRESSURE="$2"
	TARGET_RAM_PRESSURE="$3"
    echo $(set_ram_pressure_modifier $CURRENT_RAM_PRESSURE $TARGET_RAM_PRESSURE)

elif [[ "$1" == "set_storage_device_modifier" ]]; then

    STORAGE_DEVICE_MOD_MODE="$2"
	TARGET_CPU_TEMP_CLASS="$3"
    echo $(set_storage_device_modifier $STORAGE_DEVICE_MOD_MODE)

fi
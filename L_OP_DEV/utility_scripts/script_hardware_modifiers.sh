#!/bin/bash

##################################################################
#VARIABLE INITIALIZATION
##################################################################

#CPU:
CPU_TEMP=0
#TARGET_CPU_TEMP -> SET BY USER IN $SAVED_OPTIMIZATION_GOALS
#CRITICAL_CPU_TEMP -> SET BY USER IN $SAVED_OPTIMIZATION_GOALS

CRITICAL_CPU_TEMP_CLASS=0
VERYHIGH_CPU_TEMP_CLASS=0
HIGH_CPU_TEMP_CLASS=0
MID_CPU_TEMP_CLASS=0
LOW_CPU_TEMP_CLASS=0
VERYLOW_CPU_TEMP_CLASS=0

TEMP_TARGET_UPPER_1=0
TEMP_TARGET_LOWER_1=0

TEMP_TARGET_UPPER_2=0
TEMP_TARGET_LOWER_2=0

TEMP_TARGET_UPPER_3=0
TEMP_TARGET_LOWER_3=0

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


##################################################################
#CPU FUNCTIONS
##################################################################

##############################
#CPU DATA
##############################

set_cpu_temp_class(){
    check_cpu_temp_vars

	CRITICAL_CPU_TEMP_CLASS=$CRITICAL_CPU_TEMP
	VERYHIGH_CPU_TEMP_CLASS=$(( $CRITICAL_CPU_TEMP_CLASS - 5 ))
	HIGH_CPU_TEMP_CLASS=$(( $CRITICAL_CPU_TEMP_CLASS - 10 ))
	MID_CPU_TEMP_CLASS=$(( $CRITICAL_CPU_TEMP_CLASS - 20 ))
	LOW_CPU_TEMP_CLASS=$(( $CRITICAL_CPU_TEMP_CLASS - 25 ))
	VERYLOW_CPU_TEMP_CLASS=$(( $CRITICAL_CPU_TEMP_CLASS - 30 ))

}

find_cpu_temp(){
    for HWMON_FOLDER in /sys/class/hwmon/hwmon*; do
        HWMON_NAME=$(cat "$HWMON_FOLDER/name")
        if [[ $HWMON_NAME == "coretemp" || $HWMON_NAME == "k10temp" ]]; then
            for CPU_TEMP_FILE in $HWMON_FOLDER/temp*_input; do
                FOUND_CPU_TEMP=$(( $(cat "$CPU_TEMP_FILE") / 1000 ))
                if (( $FOUND_CPU_TEMP > $CPU_TEMP )); then
                    CPU_TEMP=$FOUND_CPU_TEMP
                fi
            done
        fi
    done
    echo $CPU_TEMP
}

find_current_cpu_temp_class(){
	CPU_TEMP="$1"
    check_cpu_temp_vars
	set_cpu_temp_class

    if (( $CPU_TEMP <= 0 )) || [[ $CPU_TEMP == "" ]]; then
		CPU_TEMP=$(find_cpu_temp)
	fi

    if (( $CPU_TEMP >= $CRITICAL_CPU_TEMP_CLASS )); then
        CURRENT_CPU_TEMP_CLASS="critical"
    elif (( $CPU_TEMP >= $VERYHIGH_CPU_TEMP_CLASS )); then
        CURRENT_CPU_TEMP_CLASS="veryhigh"
    elif (( $CPU_TEMP >= $HIGH_CPU_TEMP_CLASS )); then
        CURRENT_CPU_TEMP_CLASS="high"
    elif (( $CPU_TEMP >= $MID_CPU_TEMP_CLASS )); then
        CURRENT_CPU_TEMP_CLASS="mid"
    elif (( $CPU_TEMP >= $LOW_CPU_TEMP_CLASS )); then
        CURRENT_CPU_TEMP_CLASS="low"
    else
        CURRENT_CPU_TEMP_CLASS="verylow"
    fi

    echo $CURRENT_CPU_TEMP_CLASS
}

find_target_cpu_temp_class(){
    check_cpu_temp_vars
	set_cpu_temp_class

    if (( $TARGET_CPU_TEMP >= $CRITICAL_CPU_TEMP_CLASS )); then
        TARGET_CPU_TEMP_CLASS="critical"
    elif (( $TARGET_CPU_TEMP >= $VERYHIGH_CPU_TEMP_CLASS )); then
        TARGET_CPU_TEMP_CLASS="veryhigh"
    elif (( $TARGET_CPU_TEMP >= $HIGH_CPU_TEMP_CLASS )); then
        TARGET_CPU_TEMP_CLASS="high"
    elif (( $TARGET_CPU_TEMP >= $MID_CPU_TEMP_CLASS )); then
        TARGET_CPU_TEMP_CLASS="mid"
    elif (( $TARGET_CPU_TEMP >= $LOW_CPU_TEMP_CLASS )); then
        TARGET_CPU_TEMP_CLASS="low"
    else
        TARGET_CPU_TEMP_CLASS="verylow"
    fi

    echo $TARGET_CPU_TEMP_CLASS
}

check_cpu_temp_vars(){

    if (( $CRITICAL_CPU_TEMP <= 0 )) || [[ $CRITICAL_CPU_TEMP == "" ]]; then
        CRITICAL_CPU_TEMP=80
        echo "ERROR: INVALID CRITICAL_CPU_TEMP VALUE, USING DEFAULT: $CRITICAL_CPU_TEMP C"
    fi 

    if (( $TARGET_CPU_TEMP <= 0 )) || [[ $TARGET_CPU_TEMP == "" ]]; then
        TARGET_CPU_TEMP=60
        echo "ERROR: INVALID TARGET_CPU_TEMP VALUE, USING DEFAULT: $CRITICAL_CPU_TEMP C"
    fi

}

fix_target_cpu_temp(){
	set_cpu_temp_class

    if (( $TARGET_CPU_TEMP >= $CRITICAL_CPU_TEMP_CLASS )); then
        TARGET_CPU_TEMP=$VERYHIGH_CPU_TEMP_CLASS
    elif (( $TARGET_CPU_TEMP >= $VERYHIGH_CPU_TEMP_CLASS )); then
        TARGET_CPU_TEMP=$HIGH_CPU_TEMP_CLASS
    elif (( $TARGET_CPU_TEMP >= $HIGH_CPU_TEMP_CLASS )); then
        TARGET_CPU_TEMP=$MID_CPU_TEMP_CLASS
    elif (( $TARGET_CPU_TEMP >= $MID_CPU_TEMP_CLASS )); then
        TARGET_CPU_TEMP=$LOW_CPU_TEMP_CLASS
    elif (( $TARGET_CPU_TEMP >= $LOW_CPU_TEMP_CLASS )); then
        TARGET_CPU_TEMP=$VERYLOW_CPU_TEMP_CLASS
    else
        TARGET_CPU_TEMP=$MID_CPU_TEMP_CLASS
    fi

}

fix_target_cpu_temp_class(){
	set_cpu_temp_class
    TARGET_CPU_TEMP="$1"
    echo $(find_target_cpu_temp_class)
}

##############################
#CPU MODIFIERS
##############################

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
		CPU_TEMP_CLASS_MOD=-10
	else
		CPU_TEMP_CLASS_MOD=0
    fi

	echo $CPU_TEMP_CLASS_MOD
}

##################################################################
#RAM FUNCTIONS
##################################################################

##############################
#RAM DATA
##############################

detect_current_ram_pressure(){
    
    AVAILABLE_RAM_KB=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
    TOTAL_RAM_KB=$RAM_KB
    AVAILABLE_RAM_PERCENTAGE=$((AVAILABLE_RAM_KB * 100 / TOTAL_RAM_KB))

    if [[ $RAM_CLASS == "verylow" || $RAM_CLASS == "low" ]]; then
        if (( $AVAILABLE_RAM_PERCENTAGE <= 10 )); then
            CURRENT_RAM_PRESSURE="critical"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 20 )); then
            CURRENT_RAM_PRESSURE="veryhigh"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 40 )); then
            CURRENT_RAM_PRESSURE="high"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 60 )); then
            CURRENT_RAM_PRESSURE="mid"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 80 )); then
            CURRENT_RAM_PRESSURE="low"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 100 )); then
            CURRENT_RAM_PRESSURE="verylow"
        fi
    else
        if (( $AVAILABLE_RAM_PERCENTAGE <= 5 )); then
            CURRENT_RAM_PRESSURE="critical"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 15 )); then
            CURRENT_RAM_PRESSURE="veryhigh"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 35 )); then
            CURRENT_RAM_PRESSURE="high"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 65 )); then
            CURRENT_RAM_PRESSURE="mid"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 85 )); then
            CURRENT_RAM_PRESSURE="low"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 100 )); then
            CURRENT_RAM_PRESSURE="verylow"
        fi
    fi

    echo $CURRENT_RAM_PRESSURE
}

##############################
#RAM MODIFIERS
##############################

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
    elif [[ $CURRENT_RAM_PRESSURE == "critical" ]]; then
        RAM_RESSURE_MOD=10
	else
		RAM_RESSURE_MOD=0
    fi

	echo $RAM_RESSURE_MOD
}

##################################################################
#STORAGE FUNCTIONS
##################################################################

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


##################################################################
#CPU SCRIPT ARGS
##################################################################

##############################
#CPU DATA ARGS
##############################

if [[ "$1" == "find_cpu_temp" ]]; then

	echo $(find_cpu_temp)

elif [[ "$1" == "find_current_cpu_temp_class" ]]; then

	CPU_TEMP="$2"
	echo $(find_current_cpu_temp_class $CPU_TEMP)

elif [[ "$1" == "find_target_cpu_temp_class" ]]; then

    echo $(find_target_cpu_temp_class)

elif [[ "$1" == "fix_target_cpu_temp" ]]; then

    echo $(fix_target_cpu_temp)

elif [[ "$1" == "fix_target_cpu_temp_class" ]]; then

    TARGET_CPU_TEMP="$2"
    echo $(fix_target_cpu_temp_class $TARGET_CPU_TEMP)

##############################
#CPU MODIFIER ARGS
##############################

elif [[ "$1" == "set_cpu_class_modifier" ]]; then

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

##################################################################
#RAM SCRIPT ARGS
##################################################################

##############################
#RAM DATA ARGS
##############################

elif [[ "$1" == "detect_current_ram_pressure" ]]; then

    echo $(detect_current_ram_pressure)

##############################
#RAM MODIFIER ARGS
##############################

elif [[ "$1" == "set_ram_class_modifier" ]]; then

    RAM_CLASS_MOD_MODE="$2"
    echo $(set_ram_class_modifier $RAM_CLASS_MOD_MODE)

elif [[ "$1" == "set_ram_pressure_modifier" ]]; then

    CURRENT_RAM_PRESSURE="$2"
	TARGET_RAM_PRESSURE="$3"
    echo $(set_ram_pressure_modifier $CURRENT_RAM_PRESSURE $TARGET_RAM_PRESSURE)

##################################################################
#STORAGE SCRIPT ARGS
##################################################################

elif [[ "$1" == "set_storage_device_modifier" ]]; then

    STORAGE_DEVICE_MOD_MODE="$2"
	TARGET_CPU_TEMP_CLASS="$3"
    echo $(set_storage_device_modifier $STORAGE_DEVICE_MOD_MODE)

fi
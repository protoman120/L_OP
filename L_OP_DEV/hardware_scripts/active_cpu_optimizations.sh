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

CRITICAL_CPU_TEMP_CLASS=$CRITICAL_CPU_TEMP
VERYHIGH_CPU_TEMP_CLASS=$(( $CRITICAL_CPU_TEMP_CLASS - 5 ))
HIGH_CPU_TEMP_CLASS=$(( $CRITICAL_CPU_TEMP_CLASS - 10 ))
MID_CPU_TEMP_CLASS=$(( $CRITICAL_CPU_TEMP_CLASS - 20 ))
LOW_CPU_TEMP_CLASS=$(( $CRITICAL_CPU_TEMP_CLASS - 25 ))
VERYLOW_CPU_TEMP_CLASS=$(( $CRITICAL_CPU_TEMP_CLASS - 30 ))

if (( $TARGET_CPU_TEMP > $VERYHIGH_CPU_TEMP_CLASS )); then
    TARGET_CPU_TEMP=$VERYHIGH_CPU_TEMP_CLASS
fi

TEMP_TARGET_UPPER_1=$(( $TARGET_CPU_TEMP + 1 ))
TEMP_TARGET_LOWER_1=$(( $TARGET_CPU_TEMP - 1 ))

TEMP_TARGET_UPPER_2=$(( $TARGET_CPU_TEMP + 3 ))
TEMP_TARGET_LOWER_2=$(( $TARGET_CPU_TEMP - 3 ))

TEMP_TARGET_UPPER_3=$(( $TARGET_CPU_TEMP + 5 ))
TEMP_TARGET_LOWER_3=$(( $TARGET_CPU_TEMP - 5 ))

find_cpu_temp(){
    CPU_TEMP=0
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

find_cpu_temp_class(){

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

find_cpu_target_temp_class(){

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

    if [[ $TARGET_CPU_TEMP_CLASS == "critical" ]]; then
        TARGET_CPU_TEMP_CLASS="veryhigh"
        TARGET_CPU_TEMP=$VERYHIGH_CPU_TEMP_CLASS
    fi

    echo $TARGET_CPU_TEMP_CLASS
}

adjust_cpu_freq()(

    THREAD_FREQ_BASE_MODIFIER="$1"
    CPU_THREAD="$2"
    TEMP_CLASS_DIFF="$3"

    WITHIN_TEMP_THRESHOLD="false"

    CPU_THREAD_SAVED_DATA="$SAVED_CPU_THREAD_DATA_FOLDER/$CPU_THREAD/$SAVED_CPU_THREAD_DATA_FILE_NAME"
    source $CPU_THREAD_SAVED_DATA

    CPU_THREAD_DIR="$CPU_PATH/$CPU_THREAD"
    CPU_THREAD_MIN_FREQ_DIR="$CPU_THREAD_DIR/cpufreq/scaling_min_freq"
    CPU_THREAD_MAX_FREQ_DIR="$CPU_THREAD_DIR/cpufreq/scaling_max_freq"

    CURRENT_MIN_FREQ=$(cat $CPU_THREAD_MIN_FREQ_DIR)
    CURRENT_MAX_FREQ=$(cat $CPU_THREAD_MAX_FREQ_DIR)

    TMPFS_THREAD_DATA_DIR="$SAVED_CPU_TMPFS_OPTIMIZER_VALUES_DATA_FOLDER/$CPU_THREAD"

	TMPFS_THREAD_OPTIMIZER_MIN_FREQ="$TMPFS_THREAD_DATA_DIR/scaling_min_freq"
    TMPFS_THREAD_OPTIMIZER_MAX_FREQ="$TMPFS_THREAD_DATA_DIR/scaling_max_freq"

    OPTIMIZER_MIN_FREQ=$(cat $TMPFS_THREAD_OPTIMIZER_MIN_FREQ)
    OPTIMIZER_MAX_FREQ=$(cat $TMPFS_THREAD_OPTIMIZER_MAX_FREQ)

    if [[ $CURRENT_CPU_TEMP_CLASS != "critical" ]]; then
        if (( $CPU_TEMP == $TARGET_CPU_TEMP )); then

            WITHIN_TEMP_THRESHOLD="true"

            CPU_THREAD_HARDWARE_MOD=0
            TEMP_CLASS_DIFF=0

        elif (( $CPU_TEMP <= $TEMP_TARGET_UPPER_3 )) && (( $CPU_TEMP >= $TEMP_TARGET_LOWER_3 )); then

            WITHIN_TEMP_THRESHOLD="true"

            if (( $CPU_TEMP <= $TEMP_TARGET_UPPER_2 )) && (( $CPU_TEMP >= $TEMP_TARGET_LOWER_2 )); then
                if (( $CPU_TEMP <= $TEMP_TARGET_UPPER_1 )) && (( $CPU_TEMP >= $TEMP_TARGET_LOWER_1 )); then
                    THREAD_FREQ_BASE_MODIFIER=$(( $THREAD_FREQ_BASE_MODIFIER / 8 ))
                else
                    THREAD_FREQ_BASE_MODIFIER=$(( $THREAD_FREQ_BASE_MODIFIER / 4 ))
                fi
            else
                THREAD_FREQ_BASE_MODIFIER=$(( $THREAD_FREQ_BASE_MODIFIER / 2 ))
            fi

            CPU_THREAD_HARDWARE_MOD=1
            if (( $CPU_TEMP > $TARGET_CPU_TEMP )); then
                TEMP_CLASS_DIFF=-1
            else
                TEMP_CLASS_DIFF=1
            fi
            
        fi
    fi

    if [[ $WITHIN_TEMP_THRESHOLD == "false" ]]; then
        if (( $CPU_TEMP > $TARGET_CPU_TEMP )); then
            CPU_THREAD_HARDWARE_MOD=$($SCRIPT_HARDWARE_MODIFIERS "set_cpu_thread_class_modifier" "high_to_low" $CPU_THREAD)
        else
            CPU_THREAD_HARDWARE_MOD=$($SCRIPT_HARDWARE_MODIFIERS "set_cpu_thread_class_modifier" "low_to_high" $CPU_THREAD)
        fi
    fi

    FREQ_MOD=$(( $THREAD_FREQ_BASE_MODIFIER * $CPU_THREAD_HARDWARE_MOD * $TEMP_CLASS_DIFF ))

    #$FREQ_MOD already contains the correct operation (+/-)
    NEW_MIN_FREQ=$(( $CURRENT_MIN_FREQ + $FREQ_MOD ))
    NEW_MAX_FREQ=$(( $CURRENT_MAX_FREQ + $FREQ_MOD ))

    if [[ $WITHIN_TEMP_THRESHOLD == "true" ]]; then
        MIN_FREQ_LIMIT=$CPU_THREAD_MIN_FREQ
        MAX_FREQ_LIMIT=$CPU_THREAD_MAX_FREQ
    else
        if (( $TEMP_CLASS_DIFF < 0 )); then
            TEMP_CLASS_DIFF_MOD=$(( $TEMP_CLASS_DIFF * -1 ))
            MIN_FREQ_LIMIT=$(( $OPTIMIZER_MIN_FREQ / $TEMP_CLASS_DIFF_MOD ))
            MAX_FREQ_LIMIT=$(( $OPTIMIZER_MAX_FREQ / $TEMP_CLASS_DIFF_MOD ))
        else
            MIN_FREQ_LIMIT=$(( $OPTIMIZER_MIN_FREQ * $TEMP_CLASS_DIFF ))
            MAX_FREQ_LIMIT=$CPU_THREAD_MAX_FREQ
        fi
    fi

    if (( $NEW_MIN_FREQ < $MIN_FREQ_LIMIT )); then
        NEW_MIN_FREQ=$MIN_FREQ_LIMIT
    fi

    if (( $NEW_MIN_FREQ > $MAX_FREQ_LIMIT )); then
        NEW_MIN_FREQ=$MAX_FREQ_LIMIT
    fi

    if (( $NEW_MIN_FREQ < $CPU_THREAD_MIN_FREQ )); then
        NEW_MIN_FREQ=$CPU_THREAD_MIN_FREQ
    fi

    if (( $NEW_MIN_FREQ > $(( $CPU_THREAD_MAX_FREQ - $(( $CPU_THREAD_MAX_FREQ / 4 )) )) )); then
        NEW_MIN_FREQ=$(( $CPU_THREAD_MAX_FREQ - $(( $CPU_THREAD_MAX_FREQ / 4 )) ))
    fi

    if (( $NEW_MAX_FREQ < $CPU_THREAD_MIN_FREQ )); then
        NEW_MAX_FREQ=$CPU_THREAD_MIN_FREQ
    fi

    if (( $NEW_MAX_FREQ > $CPU_THREAD_MAX_FREQ )); then
        NEW_MAX_FREQ=$CPU_THREAD_MAX_FREQ
    fi

    if (( $TEMP_CLASS_DIFF < 0 )); then
        if (( $NEW_MIN_FREQ != $CURRENT_MIN_FREQ )); then
            echo $NEW_MIN_FREQ | tee $CPU_THREAD_DIR/cpufreq/scaling_min_freq
        fi

        if (( $NEW_MAX_FREQ != $CURRENT_MAX_FREQ )); then
            echo $NEW_MAX_FREQ | tee $CPU_THREAD_DIR/cpufreq/scaling_max_freq
        fi
    else
        if (( $NEW_MAX_FREQ != $CURRENT_MAX_FREQ )); then
            echo $NEW_MAX_FREQ | tee $CPU_THREAD_DIR/cpufreq/scaling_max_freq
        fi

        if (( $NEW_MIN_FREQ != $CURRENT_MIN_FREQ )); then
            echo $NEW_MIN_FREQ | tee $CPU_THREAD_DIR/cpufreq/scaling_min_freq
        fi
    fi

)

CPU_TEMP=$(find_cpu_temp)
CURRENT_CPU_TEMP_CLASS=$(find_cpu_temp_class)
TARGET_CPU_TEMP_CLASS=$(find_cpu_target_temp_class)
TEMP_CLASS_DIFF=$($SCRIPT_HARDWARE_MODIFIERS "set_cpu_temp_class_modifier" $CURRENT_CPU_TEMP_CLASS $TARGET_CPU_TEMP_CLASS)

BASE_VALUE_MHZ=100
BASE_VALUE_KHZ=$(( $BASE_VALUE_MHZ * 1000 ))
for ((i=0; i<CPU_THREADS; i++)); do
    CPU_THREAD="cpu$i"
    adjust_cpu_freq $BASE_VALUE_KHZ $CPU_THREAD $TEMP_CLASS_DIFF &
done
wait
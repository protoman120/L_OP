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

adjust_cpu_freq()(

    THREAD_FREQ_BASE_MODIFIER="$1"
    CPU_THREAD="$2"
    CPU_TEMP_CLASS_DIFF="$3"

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

    if (( $RAM_PRESSURE_DIFF > 0 )); then
        RAM_CLASS_DIFF_HL=$($SCRIPT_HARDWARE_MODIFIERS "set_ram_class_modifier" "high_to_low")
    fi

    if [[ $CURRENT_CPU_TEMP_CLASS != "critical" ]]; then
        if (( $CPU_TEMP == $TARGET_CPU_TEMP )); then

            WITHIN_TEMP_THRESHOLD="true"

            CPU_THREAD_HARDWARE_MOD=0
            CPU_TEMP_CLASS_DIFF=0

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
                CPU_TEMP_CLASS_DIFF=-1
            else
                CPU_TEMP_CLASS_DIFF=1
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

    if (( $RAM_PRESSURE_DIFF > 0 )); then
        FREQ_MOD=$(( $(( $THREAD_FREQ_BASE_MODIFIER * $CPU_THREAD_HARDWARE_MOD * $CPU_TEMP_CLASS_DIFF )) + $(( $THREAD_FREQ_BASE_MODIFIER * $(( $RAM_PRESSURE_DIFF + $RAM_CLASS_DIFF_HL )) )) ))
        if (( $CPU_TEMP_CLASS_DIFF < 0 )) && (( $FREQ_MOD > 0 )); then
            FREQ_MOD=$(( $THREAD_FREQ_BASE_MODIFIER * $CPU_TEMP_CLASS_DIFF ))
        fi
    else
        FREQ_MOD=$(( $THREAD_FREQ_BASE_MODIFIER * $CPU_THREAD_HARDWARE_MOD * $CPU_TEMP_CLASS_DIFF ))
    fi

    #$FREQ_MOD already contains the correct operation (+/-)
    NEW_MIN_FREQ=$(( $CURRENT_MIN_FREQ + $FREQ_MOD ))
    NEW_MAX_FREQ=$(( $CURRENT_MAX_FREQ + $FREQ_MOD ))

    if [[ $WITHIN_TEMP_THRESHOLD == "true" ]]; then
        MIN_FREQ_LIMIT=$CPU_THREAD_MIN_FREQ
        MAX_FREQ_LIMIT=$CPU_THREAD_MAX_FREQ
    else
        if (( $CPU_TEMP_CLASS_DIFF < 0 )); then
            TEMP_CLASS_DIFF_MOD=$(( $CPU_TEMP_CLASS_DIFF * -1 ))
            MIN_FREQ_LIMIT=$(( $OPTIMIZER_MIN_FREQ / $TEMP_CLASS_DIFF_MOD ))
            MAX_FREQ_LIMIT=$(( $OPTIMIZER_MAX_FREQ / $TEMP_CLASS_DIFF_MOD ))
        else
            MIN_FREQ_LIMIT=$(( $OPTIMIZER_MIN_FREQ * $CPU_TEMP_CLASS_DIFF ))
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

    if (( $CPU_TEMP_CLASS_DIFF < 0 )); then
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

CPU_TEMP="$1"
CURRENT_CPU_TEMP_CLASS="$2"
TARGET_CPU_TEMP_CLASS="$3"
CPU_TEMP_CLASS_DIFF="$4"

RAM_PRESSURE_DIFF="$5"

TEMP_TARGET_UPPER_1=$(( $TARGET_CPU_TEMP + 1 ))
TEMP_TARGET_LOWER_1=$(( $TARGET_CPU_TEMP - 1 ))

TEMP_TARGET_UPPER_2=$(( $TARGET_CPU_TEMP + 3 ))
TEMP_TARGET_LOWER_2=$(( $TARGET_CPU_TEMP - 3 ))

TEMP_TARGET_UPPER_3=$(( $TARGET_CPU_TEMP + 5 ))
TEMP_TARGET_LOWER_3=$(( $TARGET_CPU_TEMP - 5 ))

CPU_CLASS_DIFF_LH=$($SCRIPT_HARDWARE_MODIFIERS "set_cpu_class_modifier" "low_to_high")

BASE_VALUE_MHZ=$(( 50 * $CPU_CLASS_DIFF_LH ))
BASE_VALUE_KHZ=$(( $BASE_VALUE_MHZ * 1000 ))

for ((i=0; i<CPU_THREADS; i++)); do
    CPU_THREAD="cpu$i"
    adjust_cpu_freq $BASE_VALUE_KHZ $CPU_THREAD $CPU_TEMP_CLASS_DIFF &
done
wait
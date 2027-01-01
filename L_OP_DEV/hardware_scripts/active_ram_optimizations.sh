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

CURRENT_VALUE=-1
OPTIMIZER_VALUE=-1

change_values()(

    #VALUE_DIR: Directory where the value is stored
    VALUE_DIR="$1"
    #VALUE_BASE_MODIFIER: Default value to increase/decrease (Example: 25)
    VALUE_BASE_MODIFIER="$2"

    MAX_LIMIT_MULTIPLIER_MOD_VALUE="$3"
    MIN_LIMIT_MULTIPLIER_MOD_VALUE="$4"

    if (( $MAX_LIMIT_MULTIPLIER_MOD_VALUE <= 0 )); then
        MAX_LIMIT_MULTIPLIER_MOD_VALUE=1
    fi

    if (( $MIN_LIMIT_MULTIPLIER_MOD_VALUE <= 0 )); then
        MIN_LIMIT_MULTIPLIER_MOD_VALUE=1
    fi

    VALUE_NAME=$(basename $VALUE_DIR)
    OPTIMIZER_VALUE_DIR="$SAVED_RAM_TMPFS_OPTIMIZER_VALUES_DATA_FOLDER/$VALUE_NAME"

    MAX_SWAPPINESS_VALUE=200
    MIN_SWAPPINESS_VALUE=5

    if [ -e $OPTIMIZER_VALUE_DIR ] && [ -e $VALUE_DIR ] && [[ $CURRENT_RAM_PRESSURE != $TARGET_RAM_PRESSURE ]]; then
        
        CURRENT_VALUE=$(cat $VALUE_DIR)
        OPTIMIZER_VALUE=$(cat $OPTIMIZER_VALUE_DIR)

        if (( $RAM_PRESSURE_DIFF < 0 )); then
            RAM_PRESSURE_DIFF=$(( $RAM_PRESSURE_DIFF * -1 ))

            if (( $CPU_TEMP_CLASS_DIFF < 0 )); then
                CPU_TEMP_CLASS_DIFF_MOD=$(( $CPU_TEMP_CLASS_DIFF * -1 ))
                NEW_VALUE=$(( $CURRENT_VALUE - $(( $VALUE_BASE_MODIFIER * $(( $RAM_PRESSURE_DIFF + $CPU_CLASS_DIFF_HL + $CPU_TEMP_CLASS_DIFF_MOD )) )) ))
                MIN_MOD_VALUE=$(( $MIN_LIMIT_MULTIPLIER_MOD_VALUE + $(( $RAM_PRESSURE_DIFF + $(( $RAM_CLASS_DIFF_LH + $CPU_CLASS_DIFF_HL + $CPU_TEMP_CLASS_DIFF )) )) ))
            else
                NEW_VALUE=$(( $CURRENT_VALUE - $(( $VALUE_BASE_MODIFIER * $(( $RAM_PRESSURE_DIFF + $CPU_CLASS_DIFF_HL )) )) ))
                MIN_MOD_VALUE=$(( $MIN_LIMIT_MULTIPLIER_MOD_VALUE + $(( $RAM_PRESSURE_DIFF + $(( $RAM_CLASS_DIFF_LH + $CPU_CLASS_DIFF_HL )) )) ))
            fi

            MAX_MOD_VALUE=$(( $MAX_LIMIT_MULTIPLIER_MOD_VALUE + $(( $RAM_PRESSURE_DIFF + $RAM_CLASS_DIFF_LH )) ))

            #NOTE: $RAM_PRESSURE_DIFF IS NO LONGER A NEGATIVE VALUE HERE
            if (( $RAM_PRESSURE_DIFF > 1 )); then
                MAX_VALUE=$(( $OPTIMIZER_VALUE / $MAX_MOD_VALUE ))
            else
                MAX_VALUE=$(( $OPTIMIZER_VALUE * $MAX_MOD_VALUE ))
            fi
            MIN_VALUE=$(( $OPTIMIZER_VALUE / $MIN_MOD_VALUE ))
        else
            if (( $CPU_TEMP_CLASS_DIFF > 0 )); then
                NEW_VALUE=$(( $CURRENT_VALUE + $(( $VALUE_BASE_MODIFIER * $(( $RAM_PRESSURE_DIFF + $CPU_CLASS_DIFF_LH + $CPU_TEMP_CLASS_DIFF )) )) ))
                MAX_MOD_VALUE=$(( $MAX_LIMIT_MULTIPLIER_MOD_VALUE + $(( $RAM_PRESSURE_DIFF + $(( $RAM_CLASS_DIFF_HL + $CPU_CLASS_DIFF_LH + $CPU_TEMP_CLASS_DIFF )) )) ))
            else
                NEW_VALUE=$(( $CURRENT_VALUE + $(( $VALUE_BASE_MODIFIER * $(( $RAM_PRESSURE_DIFF + $CPU_CLASS_DIFF_LH )) )) ))
                MAX_MOD_VALUE=$(( $MAX_LIMIT_MULTIPLIER_MOD_VALUE + $(( $RAM_PRESSURE_DIFF + $(( $RAM_CLASS_DIFF_HL + $CPU_CLASS_DIFF_LH )) )) ))
            fi

            MIN_MOD_VALUE=$(( $MIN_LIMIT_MULTIPLIER_MOD_VALUE + $(( $RAM_PRESSURE_DIFF + $RAM_CLASS_DIFF_HL )) ))

            MAX_VALUE=$(( $OPTIMIZER_VALUE * $MAX_MOD_VALUE ))
            if (( $RAM_PRESSURE_DIFF > 1 )); then
                MIN_VALUE=$(( $OPTIMIZER_VALUE * $MIN_MOD_VALUE ))
            else
                MIN_VALUE=$(( $OPTIMIZER_VALUE / $MIN_MOD_VALUE ))
            fi
        fi

        if [[ $CURRENT_RAM_PRESSURE == "critical" ]]; then
            echo 3 | tee /proc/sys/vm/drop_caches
        fi

        if (($NEW_VALUE > $MAX_VALUE)); then
            NEW_VALUE=$MAX_VALUE
        elif (($NEW_VALUE < $MIN_VALUE)); then
            NEW_VALUE=$MIN_VALUE
        fi

        if [[ $VALUE_NAME == "swappiness" ]]; then
            if (($NEW_VALUE > $MAX_SWAPPINESS_VALUE)); then
                NEW_VALUE=$MAX_SWAPPINESS_VALUE
            elif (($NEW_VALUE < $MIN_SWAPPINESS_VALUE)); then
                NEW_VALUE=$MIN_SWAPPINESS_VALUE
            fi
        fi

        if (($NEW_VALUE != $CURRENT_VALUE)); then
            echo $NEW_VALUE | tee "$VALUE_DIR"
        fi
    fi

)

CURRENT_RAM_PRESSURE="$1"
RAM_PRESSURE_DIFF="$2"

CPU_TEMP_CLASS_DIFF="$3"

RAM_CLASS_DIFF_LH=$($SCRIPT_HARDWARE_MODIFIERS "set_ram_class_modifier" "low_to_high")
RAM_CLASS_DIFF_HL=$($SCRIPT_HARDWARE_MODIFIERS "set_ram_class_modifier" "high_to_low")

CPU_CLASS_DIFF_LH=$($SCRIPT_HARDWARE_MODIFIERS "set_cpu_class_modifier" "low_to_high")
CPU_CLASS_DIFF_HL=$($SCRIPT_HARDWARE_MODIFIERS "set_cpu_class_modifier" "high_to_low")

VFS_CACHE_PRESSURE_BASE_VAL=$(( 2 * $CPU_CLASS_DIFF_LH * $CPU_CLASS_DIFF_HL ))
SWAPPINESS_BASE_VAL=$(( 1 * $CPU_CLASS_DIFF_LH * $CPU_CLASS_DIFF_HL ))

#adjust_value $VALUE_DIR $VALUE_BASE_MODIFIER $MAX_LIMIT_MULTIPLIER_MOD_VALUE $MIN_LIMIT_MULTIPLIER_MOD_VALUE
change_values "/proc/sys/vm/vfs_cache_pressure" $VFS_CACHE_PRESSURE_BASE_VAL 1 1 &
change_values "/proc/sys/vm/swappiness" $SWAPPINESS_BASE_VAL 1 1 &
wait

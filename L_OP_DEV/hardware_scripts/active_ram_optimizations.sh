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

detect_ram_pressure(){
    
    AVAILABLE_RAM_KB=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
    #echo "AVAILABLE_RAM_KB: $AVAILABLE_RAM_KB"
    AVAILABLE_RAM_MB=$((AVAILABLE_RAM_KB / 1024))
    #echo "AVAILABLE_RAM_MB: $AVAILABLE_RAM_MB"
    AVAILABLE_RAM_GB=$((AVAILABLE_RAM_KB / 1024 / 1024))
    #echo "AVAILABLE_RAM_GB: $AVAILABLE_RAM_GB"

    TOTAL_RAM_KB=$RAM_KB
    #echo "TOTAL_RAM_KB: $TOTAL_RAM_KB"

    AVAILABLE_RAM_PERCENTAGE=$((AVAILABLE_RAM_KB * 100 / TOTAL_RAM_KB))
    #echo "AVAILABLE_RAM_PERCENTAGE: $AVAILABLE_RAM_PERCENTAGE"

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

            NEW_VALUE=$(( $(( $CURRENT_VALUE + $VALUE_BASE_MODIFIER )) * $CPU_MOD_HL ))

            MAX_MOD_VALUE=$(( $MAX_LIMIT_MULTIPLIER_MOD_VALUE + $(( $RAM_PRESSURE_DIFF * $RAM_CLASS_DIFF_LH )) ))
            MIN_MOD_VALUE=$(( $MIN_LIMIT_MULTIPLIER_MOD_VALUE + $(( $RAM_PRESSURE_DIFF * $(( $RAM_CLASS_DIFF_LH + $CPU_MOD_HL )) )) ))

            #NOTE: $RAM_PRESSURE_DIFF IS NO LONGER A NEGATIVE VALUE HERE
            if (( $RAM_PRESSURE_DIFF > 1 )); then
                MAX_VALUE=$(( $OPTIMIZER_VALUE / $MAX_MOD_VALUE ))
            else
                MAX_VALUE=$(( $OPTIMIZER_VALUE * $MAX_MOD_VALUE ))
            fi
            MIN_VALUE=$(( $OPTIMIZER_VALUE / $MIN_MOD_VALUE ))
        else
            NEW_VALUE=$(( $(( $CURRENT_VALUE + $VALUE_BASE_MODIFIER )) * $CPU_MOD_LH ))

            MAX_MOD_VALUE=$(( $MAX_LIMIT_MULTIPLIER_MOD_VALUE + $(( $RAM_PRESSURE_DIFF * $(( $RAM_CLASS_DIFF_HL + $CPU_MOD_LH )) )) ))
            MIN_MOD_VALUE=$(( $MIN_LIMIT_MULTIPLIER_MOD_VALUE + $(( $RAM_PRESSURE_DIFF * $RAM_CLASS_DIFF_HL )) ))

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

        if [[ $OPTIMIZATION_PROFILE_USECASE == "gaming" ]]; then
            NEW_VALUE=$MAX_VALUE
        elif (($NEW_VALUE > $MAX_VALUE)); then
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

CURRENT_RAM_PRESSURE=$(detect_ram_pressure)
RAM_PRESSURE_DIFF=$($SCRIPT_HARDWARE_MODIFIERS "set_ram_pressure_modifier" $CURRENT_RAM_PRESSURE $TARGET_RAM_PRESSURE)

RAM_CLASS_DIFF_LH=$($SCRIPT_HARDWARE_MODIFIERS "set_ram_class_modifier" "low_to_high")
RAM_CLASS_DIFF_HL=$($SCRIPT_HARDWARE_MODIFIERS "set_ram_class_modifier" "high_to_low")

CPU_MOD_LH=$($SCRIPT_HARDWARE_MODIFIERS "set_cpu_class_modifier" "low_to_high")
CPU_MOD_HL=$($SCRIPT_HARDWARE_MODIFIERS "set_cpu_class_modifier" "high_to_low")

#adjust_value $VALUE_DIR $VALUE_BASE_MODIFIER $MAX_LIMIT_MULTIPLIER_MOD_VALUE $MIN_LIMIT_MULTIPLIER_MOD_VALUE
change_values "/proc/sys/vm/vfs_cache_pressure" 25 1 1 &
change_values "/proc/sys/vm/swappiness" 10 1 1 &
wait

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
            RAM_PRESSURE="critical"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 20 )); then
            RAM_PRESSURE="veryhigh"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 40 )); then
            RAM_PRESSURE="high"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 60 )); then
            RAM_PRESSURE="mid"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 80 )); then
            RAM_PRESSURE="low"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 100 )); then
            RAM_PRESSURE="verylow"
        fi
    else
        if (( $AVAILABLE_RAM_PERCENTAGE <= 5 )); then
            RAM_PRESSURE="critical"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 15 )); then
            RAM_PRESSURE="veryhigh"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 35 )); then
            RAM_PRESSURE="high"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 65 )); then
            RAM_PRESSURE="mid"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 85 )); then
            RAM_PRESSURE="low"
        elif (( $AVAILABLE_RAM_PERCENTAGE <= 100 )); then
            RAM_PRESSURE="verylow"
        fi
    fi

    #echo "RAM_PRESSURE: $RAM_PRESSURE"

}

change_values(){

    VALUE_DIR="$1"
    NEW_VALUE="$2"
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

    MAX_SWAPPINESS_VALUE=260
    MIN_SWAPPINESS_VALUE=5

    if [ -e $OPTIMIZER_VALUE_DIR ] && [ -e $VALUE_DIR ]; then

        CURRENT_VALUE=$(cat $VALUE_DIR)
        OPTIMIZER_VALUE=$(cat $OPTIMIZER_VALUE_DIR)

        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            if [[ $RAM_PRESSURE == "verylow" ]]; then
                MAX_MOD_VALUE=$((1 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((3 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "low" ]]; then
                MAX_MOD_VALUE=$((2 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((2 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "mid" ]]; then
                MAX_MOD_VALUE=$((2 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((2 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE * $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "high" ]]; then
                MAX_MOD_VALUE=$((4 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((2 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE * $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "veryhigh" ]]; then
                MAX_MOD_VALUE=$((5 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((3 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE * $MIN_MOD_VALUE))
            fi
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            if [[ $RAM_PRESSURE == "verylow" ]]; then
                MAX_MOD_VALUE=$((2 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((4 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE / $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "low" ]]; then
                MAX_MOD_VALUE=$((1 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((3 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "mid" ]]; then
                MAX_MOD_VALUE=$((2 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((2 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "high" ]]; then
                MAX_MOD_VALUE=$((3 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((1 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE * $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "veryhigh" ]]; then
                MAX_MOD_VALUE=$((4 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((2 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE * $MIN_MOD_VALUE))
            fi
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            if [[ $RAM_PRESSURE == "verylow" ]]; then
                MAX_MOD_VALUE=$((3 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((5 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE / $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "low" ]]; then
                MAX_MOD_VALUE=$((2 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((4 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE / $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "mid" ]]; then
                MAX_MOD_VALUE=$((1 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((3 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "high" ]]; then
                MAX_MOD_VALUE=$((2 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((2 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "veryhigh" ]]; then
                MAX_MOD_VALUE=$((3 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((1 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE * $MIN_MOD_VALUE))
            fi
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            if [[ $RAM_PRESSURE == "verylow" ]]; then
                MAX_MOD_VALUE=$((4 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((6 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE / $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "low" ]]; then
                MAX_MOD_VALUE=$((3 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((5 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE / $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "mid" ]]; then
                MAX_MOD_VALUE=$((2 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((4 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE / $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "high" ]]; then
                MAX_MOD_VALUE=$((1 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((3 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "veryhigh" ]]; then
                MAX_MOD_VALUE=$((2 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((2 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            fi
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            if [[ $RAM_PRESSURE == "verylow" ]]; then
                MAX_MOD_VALUE=$((5 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((7 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE / $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "low" ]]; then
                MAX_MOD_VALUE=$((4 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((6 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE / $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "mid" ]]; then
                MAX_MOD_VALUE=$((3 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((5 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE / $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "high" ]]; then
                MAX_MOD_VALUE=$((2 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((4 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE / $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            elif [[ $RAM_PRESSURE == "veryhigh" ]]; then
                MAX_MOD_VALUE=$((1 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((2 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE / $MIN_MOD_VALUE))
            fi
        fi

        if [[ $RAM_PRESSURE == "critical" ]]; then
            if [[ $CPU_CLASS == "mid" || $CPU_CLASS == "high" ]]; then
                MAX_MOD_VALUE=$((10 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((5 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE * $MIN_MOD_VALUE))
            else
                MAX_MOD_VALUE=$((5 + $MAX_LIMIT_MULTIPLIER_MOD_VALUE))
                MIN_MOD_VALUE=$((2 + $MIN_LIMIT_MULTIPLIER_MOD_VALUE))

                MAX_VALUE=$(($OPTIMIZER_VALUE * $MAX_MOD_VALUE))
                MIN_VALUE=$(($OPTIMIZER_VALUE * $MIN_MOD_VALUE))
            fi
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

}

adjust_value()(
    #VALUE_DIR: Directory where the value is stored
    VALUE_DIR="$1"
    #VALUE_BASE_MODIFIER: Default value to increase/decrease (Example: 25)
    VALUE_BASE_MODIFIER="$2"
    #THESE VALUES ARE USED LATER IN "change_values()"
    MAX_LIMIT_MULTIPLIER_MOD_VALUE="$3"
    MIN_LIMIT_MULTIPLIER_MOD_VALUE="$4"

    CURRENT_VALUE=$(cat $VALUE_DIR)

    #VALUE INITIALITZATION
    NEW_VALUE=$CURRENT_VALUE

    if [[ $RAM_PRESSURE == "verylow" && $TARGET_RAM_PRESSURE != "verylow" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            NEW_VALUE=$(($NEW_VALUE - $VALUE_BASE_MODIFIER))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            NEW_VALUE=$(($NEW_VALUE - $VALUE_BASE_MODIFIER * 2))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            NEW_VALUE=$(($NEW_VALUE - $VALUE_BASE_MODIFIER * 4))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            NEW_VALUE=$(($NEW_VALUE - $VALUE_BASE_MODIFIER * 8))
        fi
    elif [[ $RAM_PRESSURE == "low" && $TARGET_RAM_PRESSURE != "low" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            NEW_VALUE=$(($NEW_VALUE + $VALUE_BASE_MODIFIER))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            NEW_VALUE=$(($NEW_VALUE - $VALUE_BASE_MODIFIER))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            NEW_VALUE=$(($NEW_VALUE - $VALUE_BASE_MODIFIER * 2))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            NEW_VALUE=$(($NEW_VALUE - $VALUE_BASE_MODIFIER * 4))
        fi
    elif [[ $RAM_PRESSURE == "mid" && $TARGET_RAM_PRESSURE != "mid" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            NEW_VALUE=$(($NEW_VALUE + $VALUE_BASE_MODIFIER * 2))
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            NEW_VALUE=$(($NEW_VALUE + $VALUE_BASE_MODIFIER))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            NEW_VALUE=$(($NEW_VALUE - $VALUE_BASE_MODIFIER))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            NEW_VALUE=$(($NEW_VALUE - $VALUE_BASE_MODIFIER * 2))
        fi
    elif [[ $RAM_PRESSURE == "high" && $TARGET_RAM_PRESSURE != "high" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            NEW_VALUE=$(($NEW_VALUE + $VALUE_BASE_MODIFIER * 4))
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            NEW_VALUE=$(($NEW_VALUE + $VALUE_BASE_MODIFIER * 2))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            NEW_VALUE=$(($NEW_VALUE + $VALUE_BASE_MODIFIER))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            NEW_VALUE=$(($NEW_VALUE - $VALUE_BASE_MODIFIER))
        fi
    elif [[ $RAM_PRESSURE == "veryhigh" && $TARGET_RAM_PRESSURE != "veryhigh" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            NEW_VALUE=$(($NEW_VALUE + $VALUE_BASE_MODIFIER * 8))
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            NEW_VALUE=$(($NEW_VALUE + $VALUE_BASE_MODIFIER * 4))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            NEW_VALUE=$(($NEW_VALUE + $VALUE_BASE_MODIFIER * 2))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            NEW_VALUE=$(($NEW_VALUE + $VALUE_BASE_MODIFIER))
        fi
    elif [[ $RAM_PRESSURE == "critical" ]]; then
        if [[ $CPU_CLASS == "mid" || $CPU_CLASS == "high" ]]; then
            NEW_VALUE=$(($NEW_VALUE + $VALUE_BASE_MODIFIER * 16))
        else
            NEW_VALUE=$(($NEW_VALUE + $VALUE_BASE_MODIFIER * 8))
        fi
    fi

    #echo "NEW_VALUE: $NEW_VALUE"
    change_values $VALUE_DIR $NEW_VALUE $MAX_LIMIT_MULTIPLIER_MOD_VALUE $MIN_LIMIT_MULTIPLIER_MOD_VALUE

)

cpu_based_base_value()(
    BASE_VALUE="$1"

    if [[ $CPU_CLASS == "mid" || $CPU_CLASS == "high" ]]; then
        BASE_VALUE=$(($BASE_VALUE * 2))
    fi

    echo $BASE_VALUE
)

#DEFAULT VALUES:
RAM_PRESSURE="mid"

detect_ram_pressure
#adjust_value $VALUE_DIR $VALUE_BASE_MODIFIER $MAX_LIMIT_MULTIPLIER_MOD_VALUE $MIN_LIMIT_MULTIPLIER_MOD_VALUE
adjust_value "/proc/sys/vm/vfs_cache_pressure" $(cpu_based_base_value 25) $(cpu_based_base_value 1) $(cpu_based_base_value 1) &
adjust_value "/proc/sys/vm/swappiness" $(cpu_based_base_value 10) $(cpu_based_base_value 1) $(cpu_based_base_value 1) &
wait

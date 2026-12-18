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

change_values(){

    VALUE_DIR="$1"
    NEW_VALUE="$2"

    VALUE_NAME=$(basename $VALUE_DIR)
    OPTIMIZER_VALUE_DIR="$SAVED_RAM_TMPFS_OPTIMIZER_VALUES_DATA_FOLDER/$VALUE_NAME"

    MAX_SWAPPINESS_VALUE=260
    MIN_SWAPPINESS_VALUE=5

    if [ -e $OPTIMIZER_VALUE_DIR ] && [ -e $VALUE_DIR ]; then

        CURRENT_VALUE=$(cat $VALUE_DIR)
        OPTIMIZER_VALUE=$(cat $OPTIMIZER_VALUE_DIR)

        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            if [[ $RAM_PRESSURE == "verylow" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 1))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 3))
            elif [[ $RAM_PRESSURE == "low" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 2))
            elif [[ $RAM_PRESSURE == "mid" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 3))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 1))
            elif [[ $RAM_PRESSURE == "high" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 4))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 2))
            elif [[ $RAM_PRESSURE == "veryhigh" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 5))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 3))
            fi
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            if [[ $RAM_PRESSURE == "verylow" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 4))
            elif [[ $RAM_PRESSURE == "low" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 1))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 3))
            elif [[ $RAM_PRESSURE == "mid" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 2))
            elif [[ $RAM_PRESSURE == "high" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 3))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 1))
            elif [[ $RAM_PRESSURE == "veryhigh" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 4))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 2))
            fi
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            if [[ $RAM_PRESSURE == "verylow" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 3))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 5))
            elif [[ $RAM_PRESSURE == "low" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 4))
            elif [[ $RAM_PRESSURE == "mid" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 1))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 3))
            elif [[ $RAM_PRESSURE == "high" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 2))
            elif [[ $RAM_PRESSURE == "veryhigh" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 3))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 1))
            fi
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            if [[ $RAM_PRESSURE == "verylow" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 4))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 6))
            elif [[ $RAM_PRESSURE == "low" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 3))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 5))
            elif [[ $RAM_PRESSURE == "mid" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 4))
            elif [[ $RAM_PRESSURE == "high" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 1))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 3))
            elif [[ $RAM_PRESSURE == "veryhigh" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 2))
            fi
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            if [[ $RAM_PRESSURE == "verylow" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 5))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 7))
            elif [[ $RAM_PRESSURE == "low" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 4))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 6))
            elif [[ $RAM_PRESSURE == "mid" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 3))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 5))
            elif [[ $RAM_PRESSURE == "high" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 4))
            elif [[ $RAM_PRESSURE == "veryhigh" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 1))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 2))
            fi
        fi

        if [[ $RAM_PRESSURE == "critical" ]]; then
            if [[ $CPU_CLASS == "mid" || $CPU_CLASS == "high" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 10))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 5))
            else
                MAX_VALUE=$(($OPTIMIZER_VALUE * 5))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 2))
            fi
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

adjust_vfs_cache_pressure()(

    VFS_CP_DIR="/proc/sys/vm/vfs_cache_pressure"
    current_vfs_cache_pressure=$(cat $VFS_CP_DIR)
    #echo "current_vfs_cache_pressure: $current_vfs_cache_pressure"
    new_vfs_cache_pressure=$current_vfs_cache_pressure

    if [[ $RAM_PRESSURE == "verylow" && $TARGET_RAM_PRESSURE != "verylow" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure - 25))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure - 50))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure - 100))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure - 200))
        fi
    elif [[ $RAM_PRESSURE == "low" && $TARGET_RAM_PRESSURE != "low" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure + 25))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure - 25))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure - 50))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure - 100))
        fi
    elif [[ $RAM_PRESSURE == "mid" && $TARGET_RAM_PRESSURE != "mid" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure + 50))
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure + 25))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure - 25))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure - 50))
        fi
    elif [[ $RAM_PRESSURE == "high" && $TARGET_RAM_PRESSURE != "high" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure + 100))
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure + 50))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure + 25))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure - 25))
        fi
    elif [[ $RAM_PRESSURE == "veryhigh" && $TARGET_RAM_PRESSURE != "veryhigh" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure + 200))
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure + 100))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure + 50))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure + 25))
        fi
    fi

    if [[ $RAM_PRESSURE == "critical" ]]; then
        if [[ $CPU_CLASS == "mid" || $CPU_CLASS == "high" ]]; then
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure * 4))
        else
            new_vfs_cache_pressure=$(($new_vfs_cache_pressure * 2))
        fi
    fi

    #echo "new_vfs_cache_pressure: $new_vfs_cache_pressure"
    change_values $VFS_CP_DIR $new_vfs_cache_pressure

)

adjust_swappiness()(
    
    SWAPPINESS_DIR="/proc/sys/vm/swappiness"
    current_swappiness=$(cat $SWAPPINESS_DIR)
    #echo "current_swappiness: $current_swappiness"
    new_swappiness=$current_swappiness

    if [[ $RAM_PRESSURE == "verylow" && $TARGET_RAM_PRESSURE != "verylow" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            new_swappiness=$(($new_swappiness - 10))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            new_swappiness=$(($new_swappiness - 20))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            new_swappiness=$(($new_swappiness - 30))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            new_swappiness=$(($new_swappiness - 40))
        fi
    elif [[ $RAM_PRESSURE == "low" && $TARGET_RAM_PRESSURE != "low" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            new_swappiness=$(($new_swappiness + 10))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            new_swappiness=$(($new_swappiness - 10))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            new_swappiness=$(($new_swappiness - 20))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            new_swappiness=$(($new_swappiness - 30))
        fi
    elif [[ $RAM_PRESSURE == "mid" && $TARGET_RAM_PRESSURE != "mid" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            new_swappiness=$(($new_swappiness + 20))
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            new_swappiness=$(($new_swappiness + 10))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            new_swappiness=$(($new_swappiness - 10))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            new_swappiness=$(($new_swappiness - 20))
        fi
    elif [[ $RAM_PRESSURE == "high" && $TARGET_RAM_PRESSURE != "high" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            new_swappiness=$(($new_swappiness + 30))
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            new_swappiness=$(($new_swappiness + 20))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            new_swappiness=$(($new_swappiness + 10))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            new_swappiness=$(($new_swappiness - 10))
        fi
    elif [[ $RAM_PRESSURE == "veryhigh" && $TARGET_RAM_PRESSURE != "veryhigh" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            new_swappiness=$(($new_swappiness + 40))
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            new_swappiness=$(($new_swappiness + 30))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            new_swappiness=$(($new_swappiness + 20))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            new_swappiness=$(($new_swappiness + 10))
        fi
    elif [[ $RAM_PRESSURE == "critical" ]]; then
        if [[ $CPU_CLASS == "mid" || $CPU_CLASS == "high" ]]; then
            new_swappiness=$(($new_swappiness * 4))
        else
            new_swappiness=$(($new_swappiness * 2))
        fi
    fi

    #echo "new_swappiness: $new_swappiness"
    change_values $SWAPPINESS_DIR $new_swappiness

)

#DEFAULT VALUES:
RAM_PRESSURE="mid"

detect_ram_pressure
adjust_vfs_cache_pressure &
adjust_swappiness &
wait

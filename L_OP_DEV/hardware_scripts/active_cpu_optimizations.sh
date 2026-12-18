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

CRITICAL_CPU_TEMP=85
VERYHIGH_CPU_TEMP=$(( $CRITICAL_CPU_TEMP - 5 ))
HIGH_CPU_TEMP=$(( $CRITICAL_CPU_TEMP - 10 ))
MID_CPU_TEMP=$(( $CRITICAL_CPU_TEMP - 20 ))
LOW_CPU_TEMP=$(( $CRITICAL_CPU_TEMP - 25 ))
VERYLOW_CPU_TEMP=$(( $CRITICAL_CPU_TEMP - 30 ))

TARGET_CPU_TEMP=65

change_values(){

    VALUE_DIR="$1"
    NEW_VALUE="$2"

    VALUE_NAME=$(basename $VALUE_DIR)
    CURRENT_VALUE=$(cat $VALUE_DIR)
    OPTIMIZER_VALUE=$(cat "$SAVED_RAM_TMPFS_OPTIMIZER_VALUES_DATA_FOLDER/$VALUE_NAME")

    if [ -e $OPTIMIZER_VALUE_DIR ] && [ -e $VALUE_DIR ]; then

        CURRENT_VALUE=$(cat $VALUE_DIR)
        OPTIMIZER_VALUE=$(cat $OPTIMIZER_VALUE_DIR)

        if [[ $TARGET_CPU_TEMP == "verylow" ]]; then
            if [[ $CURRENT_CPU_TEMP == "verylow" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 1))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 3))
            elif [[ $CURRENT_CPU_TEMP == "low" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 2))
            elif [[ $CURRENT_CPU_TEMP == "mid" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 3))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 1))
            elif [[ $CURRENT_CPU_TEMP == "high" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 4))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 2))
            elif [[ $CURRENT_CPU_TEMP == "veryhigh" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 5))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 3))
            fi
        elif [[ $TARGET_CPU_TEMP == "low" ]]; then
            if [[ $CURRENT_CPU_TEMP == "verylow" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 4))
            elif [[ $CURRENT_CPU_TEMP == "low" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 1))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 3))
            elif [[ $CURRENT_CPU_TEMP == "mid" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 2))
            elif [[ $CURRENT_CPU_TEMP == "high" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 3))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 1))
            elif [[ $CURRENT_CPU_TEMP == "veryhigh" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 4))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 2))
            fi
        elif [[ $TARGET_CPU_TEMP == "mid" ]]; then
            if [[ $CURRENT_CPU_TEMP == "verylow" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 3))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 5))
            elif [[ $CURRENT_CPU_TEMP == "low" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 4))
            elif [[ $CURRENT_CPU_TEMP == "mid" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 1))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 3))
            elif [[ $CURRENT_CPU_TEMP == "high" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 2))
            elif [[ $CURRENT_CPU_TEMP == "veryhigh" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 3))
                MIN_VALUE=$(($OPTIMIZER_VALUE * 1))
            fi
        elif [[ $TARGET_CPU_TEMP == "high" ]]; then
            if [[ $CURRENT_CPU_TEMP == "verylow" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 4))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 6))
            elif [[ $CURRENT_CPU_TEMP == "low" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 3))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 5))
            elif [[ $CURRENT_CPU_TEMP == "mid" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 4))
            elif [[ $CURRENT_CPU_TEMP == "high" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 1))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 3))
            elif [[ $CURRENT_CPU_TEMP == "veryhigh" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 2))
            fi
        elif [[ $TARGET_CPU_TEMP == "veryhigh" ]]; then
            if [[ $CURRENT_CPU_TEMP == "verylow" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 5))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 7))
            elif [[ $CURRENT_CPU_TEMP == "low" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 4))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 6))
            elif [[ $CURRENT_CPU_TEMP == "mid" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 3))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 5))
            elif [[ $CURRENT_CPU_TEMP == "high" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE / 2))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 4))
            elif [[ $CURRENT_CPU_TEMP == "veryhigh" ]]; then
                MAX_VALUE=$(($OPTIMIZER_VALUE * 1))
                MIN_VALUE=$(($OPTIMIZER_VALUE / 2))
            fi
        fi

        if [[ $CURRENT_CPU_TEMP == "critical" ]]; then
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

        if (($NEW_VALUE != $CURRENT_VALUE)); then
            echo $NEW_VALUE | tee "$VALUE_DIR"
        fi
    fi

}

adjust_cpu_freq()(

    CPU_THREAD_DIR="$1"
    CPU_THREAD_FREQ_DIR="$SAVED_CPU_TMPFS_OPTIMIZER_VALUES_DATA_FOLDER/scaling_max_freq"
    current_thread_freq=$(cat $CPU_THREAD_FREQ_DIR)

    CPU_CORE_DIR= #TODO
    CPU_CORE_NAME=$(basename $CPU_CORE_DIR)

    CPU_CORE_TEMP= #TODO
    

    if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
        if (( $CPU_CORE_TEMP <= $CRITICAL_CPU_TEMP )); then
            CURRENT_CPU_TEMP="critical"
        elif (( $CPU_CORE_TEMP <= $VERYHIGH_CPU_TEMP )); then
            CURRENT_CPU_TEMP="veryhigh"
        elif (( $CPU_CORE_TEMP <= $HIGH_CPU_TEMP )); then
            CURRENT_CPU_TEMP="high"
        elif (( $CPU_CORE_TEMP <= $MID_CPU_TEMP )); then
            CURRENT_CPU_TEMP="mid"
        elif (( $CPU_CORE_TEMP <= $LOW_CPU_TEMP )); then
            CURRENT_CPU_TEMP="low"
        elif (( $CPU_CORE_TEMP <= $VERYLOW_CPU_TEMP )); then
            CURRENT_CPU_TEMP="verylow"
        fi
    fi

    new_thread_freq=$current_thread_freq

    if [[ $RAM_PRESSURE == "verylow" && $TARGET_RAM_PRESSURE != "verylow" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            new_thread_freq=$(($new_thread_freq - 10))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            new_thread_freq=$(($new_thread_freq - 20))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            new_thread_freq=$(($new_thread_freq - 30))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            new_thread_freq=$(($new_thread_freq - 40))
        fi
    elif [[ $RAM_PRESSURE == "low" && $TARGET_RAM_PRESSURE != "low" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            new_thread_freq=$(($new_thread_freq + 10))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            new_thread_freq=$(($new_thread_freq - 10))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            new_thread_freq=$(($new_thread_freq - 20))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            new_thread_freq=$(($new_thread_freq - 30))
        fi
    elif [[ $RAM_PRESSURE == "mid" && $TARGET_RAM_PRESSURE != "mid" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            new_thread_freq=$(($new_thread_freq + 20))
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            new_thread_freq=$(($new_thread_freq + 10))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            new_thread_freq=$(($new_thread_freq - 10))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            new_thread_freq=$(($new_thread_freq - 20))
        fi
    elif [[ $RAM_PRESSURE == "high" && $TARGET_RAM_PRESSURE != "high" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            new_thread_freq=$(($new_thread_freq + 30))
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            new_thread_freq=$(($new_thread_freq + 20))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            new_thread_freq=$(($new_thread_freq + 10))
        elif [[ $TARGET_RAM_PRESSURE == "veryhigh" ]]; then
            new_thread_freq=$(($new_thread_freq - 10))
        fi
    elif [[ $RAM_PRESSURE == "veryhigh" && $TARGET_RAM_PRESSURE != "veryhigh" ]]; then
        if [[ $TARGET_RAM_PRESSURE == "verylow" ]]; then
            new_thread_freq=$(($new_thread_freq + 40))
        elif [[ $TARGET_RAM_PRESSURE == "low" ]]; then
            new_thread_freq=$(($new_thread_freq + 30))
        elif [[ $TARGET_RAM_PRESSURE == "mid" ]]; then
            new_thread_freq=$(($new_thread_freq + 20))
        elif [[ $TARGET_RAM_PRESSURE == "high" ]]; then
            new_thread_freq=$(($new_thread_freq + 10))
        fi
    elif [[ $RAM_PRESSURE == "critical" ]]; then
        if [[ $CPU_CLASS == "mid" || $CPU_CLASS == "high" ]]; then
            new_thread_freq=$(($new_thread_freq * 4))
        else
            new_thread_freq=$(($new_thread_freq * 2))
        fi
    fi

    #echo "new_thread_freq: $new_thread_freq"
    change_values $CPU_THREAD_DIR $new_thread_freq

)


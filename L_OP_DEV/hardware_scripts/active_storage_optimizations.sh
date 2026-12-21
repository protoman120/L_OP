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

log_data()(
    VAR_NAME="$1"
    VAR_VALUE="$2"

    #LOG_ACTIVE has to be changed manually here (currently)
    LOG_ACTIVE="false"
    if [[ $LOG_ACTIVE == "true" ]]; then
        echo "$VAR_NAME = $VAR_VALUE"
    fi 
)

optimize_new_storage_device()(
    STORAGE_DEVICE__NEW="$1"
    $STORAGE_ANALYSIS storage_device_analysis $STORAGE_DEVICE__NEW
    $STORAGE_OPTIMIZATIONS optimize_storage_device $STORAGE_DEVICE__NEW
)

remove_old_storage_device_data()(
    STORAGE_DEVICE__OLD="$1"
    rm -r "$SAVED_STORAGE_DATA_FOLDER/$STORAGE_DEVICE__OLD"
)

find_new_storage_devices(){
    for STORAGE_DEVICE__NEW in $(lsblk -d -n -o NAME,TYPE | awk '$2=="disk"{print $1}'); do
        log_data "STORAGE_DEVICE__NEW" $STORAGE_DEVICE__NEW
        SCRIPT_STORAGE_DATA__NEW="$SAVED_STORAGE_DATA_FOLDER/$STORAGE_DEVICE__NEW"
        log_data "SCRIPT_STORAGE_DATA__NEW" $SCRIPT_STORAGE_DATA__NEW
        if [[ ! -e $SCRIPT_STORAGE_DATA__NEW ]]; then
            optimize_new_storage_device $STORAGE_DEVICE__NEW &
        fi
    done
    wait
}

remove_old_storage_devices(){
    for STORAGE_DEVICE__OLD in $SAVED_STORAGE_DATA_FOLDER/*; do
        log_data "STORAGE_DEVICE__OLD" $STORAGE_DEVICE__OLD
        STORAGE_DEVICE_NAME__OLD=$(basename $STORAGE_DEVICE__OLD)
        log_data "STORAGE_DEVICE_NAME__OLD" $STORAGE_DEVICE_NAME__OLD
        SYSTEM_STORAGE_DATA__OLD="/dev/$STORAGE_DEVICE_NAME__OLD"
        log_data "STORAGE_DEVICE_NAME__OLD" $STORAGE_DEVICE_NAME__OLD
        if [[ ! -e $SYSTEM_STORAGE_DATA__OLD ]]; then
            remove_old_storage_device_data $STORAGE_DEVICE_NAME__OLD &
        fi
    done
    wait
}

sync_available_storage_devices(){
    remove_old_storage_devices &
    find_new_storage_devices &
    wait
}

sync_available_storage_devices
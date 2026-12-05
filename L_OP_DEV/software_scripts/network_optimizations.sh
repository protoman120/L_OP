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

#Network cache buffers

#1MB = 1048576 bytes
MB=1048576

if [[ $RAM_CLASS == "verylow" ]]; then
    echo $((5 * $MB)) |  tee /proc/sys/net/core/rmem_default
    echo $((10 * $MB)) |  tee /proc/sys/net/core/rmem_max
    echo $((5 * $MB)) |  tee /proc/sys/net/core/wmem_default
    echo $((10 * $MB)) |  tee /proc/sys/net/core/wmem_max
elif [[ $RAM_CLASS == "low" ]]; then
    echo $((10 * $MB)) |  tee /proc/sys/net/core/rmem_default
    echo $((15 * $MB)) |  tee /proc/sys/net/core/rmem_max
    echo $((10 * $MB)) |  tee /proc/sys/net/core/wmem_default
    echo $((15 * $MB)) |  tee /proc/sys/net/core/wmem_max
elif [[ $RAM_CLASS == "mid" ]]; then
    echo $((15 * $MB)) |  tee /proc/sys/net/core/rmem_default
    echo $((20 * $MB)) |  tee /proc/sys/net/core/rmem_max
    echo $((15 * $MB)) |  tee /proc/sys/net/core/wmem_default
    echo $((20 * $MB)) |  tee /proc/sys/net/core/wmem_max
elif [[ $RAM_CLASS == "high" ]]; then
    echo $((20 * $MB)) |  tee /proc/sys/net/core/rmem_default
    echo $((25 * $MB)) |  tee /proc/sys/net/core/rmem_max
    echo $((20 * $MB)) |  tee /proc/sys/net/core/wmem_default
    echo $((25 * $MB)) |  tee /proc/sys/net/core/wmem_max
elif [[ $RAM_CLASS == "veryhigh" ]]; then
    echo $((25 * $MB)) |  tee /proc/sys/net/core/rmem_default
    echo $((30 * $MB)) |  tee /proc/sys/net/core/rmem_max
    echo $((25 * $MB)) |  tee /proc/sys/net/core/wmem_default
    echo $((30 * $MB)) |  tee /proc/sys/net/core/wmem_max
fi

if (( $CPU_THREADS >= 32 )); then
    RPS_MASK="ffffffff"
elif (( $CPU_THREADS >= 16 )); then
    RPS_MASK="ffff"
elif (( $CPU_THREADS >= 8 )); then
    RPS_MASK="ff"
elif (( $CPU_THREADS >= 4 )); then
    RPS_MASK="f"
else
    RPS_MASK="3"
fi

optimize_rx_queue()(
    RX_QUEUE="$1"
    echo "$RPS_MASK" |  tee "$RX_QUEUE/rps_cpus"
)

optimize_nic()(
    NIC="$1"
    NIC=$(basename "$NIC") #Basename: Keeps only the final part of the path, ex. /sys/class/net/enp5s0 -> NIC=enp5s0
    NIC_SYSFS_PATH=/sys/class/net/$NIC
    echo on | tee "$NIC_SYSFS_PATH/power/control"
    echo enabled | tee "$NIC_SYSFS_PATH/power/async"

    [[ "$NIC" == "lo" ]] && continue

    for RX_QUEUE in /sys/class/net/$NIC/queues/rx-*; do
        [[ -e "$RX_QUEUE/rps_cpus" ]] || continue
        optimize_rx_queue &
    done
    wait
)

for NIC in /sys/class/net/*; do
    optimize_nic &
done
wait

if [[ "$CPU_OPTIMIZATION_GOAL" == "latency" ]]; then
    if [[ $CPU_CLASS == "verylow" ]]; then
        #BUSY_POLL AND BUSY_READ CAN CAUSE KERNEL PANICS ON SPECIFIC HARDWARE
        #echo 0 |  tee /proc/sys/net/core/busy_poll
        #echo 0 |  tee /proc/sys/net/core/busy_read
        echo 12 |  tee /proc/sys/net/core/dev_weight
    elif [[ $CPU_CLASS == "low" ]]; then
        #echo 0 |  tee /proc/sys/net/core/busy_poll
        #echo 0 |  tee /proc/sys/net/core/busy_read
        echo 24 |  tee /proc/sys/net/core/dev_weight
    elif [[ $CPU_CLASS == "mid" ]]; then
        #echo 25 |  tee /proc/sys/net/core/busy_poll
        #echo 25 |  tee /proc/sys/net/core/busy_read
        echo 36 |  tee /proc/sys/net/core/dev_weight
    elif [[ $CPU_CLASS == "high" ]]; then
        #echo 50 |  tee /proc/sys/net/core/busy_poll
        #echo 50 |  tee /proc/sys/net/core/busy_read
        echo 48 |  tee /proc/sys/net/core/dev_weight
    fi
    echo 1 |  tee /proc/sys/net/ipv4/tcp_low_latency
fi
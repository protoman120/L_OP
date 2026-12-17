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

BASIC_ZRAM_RAM_PROFILES=(
    "zram_basic"
    "zram+swap_basic"
	"cpu+gpu_cooling+zram_basic"
	"cpu_cooling+zram_basic"
	"gpu_cooling+zram_basic"
)

create_ram_data_folders(){
    TMFS_ARGUMENTS="mode=1777,noatime,x-gvfs-hide,x-gdu-hide"
    if [ -e "$SCRIPT_TMPFS_DATA" ]; then
        mkdir -p "$SAVED_RAM_TMPFS_DATA_FOLDER"
        mount -t tmpfs -o "$TMFS_ARGUMENTS" tmpfs "$SAVED_RAM_TMPFS_DATA_FOLDER"

		if [ -e "$SCRIPT_TMPFS_SYSTEM_DIRS" ]; then
			echo ""
		else
			mkdir -p "$SCRIPT_TMPFS_SYSTEM_DIRS"
		fi

		if [ -e "$SCRIPT_TMPFS_SYSTEM_DIRS" ]; then
			mount -t tmpfs -o "$TMFS_ARGUMENTS" tmpfs "$SCRIPT_TMPFS_SYSTEM_DIRS"
		fi
    fi

	if [ -e "$SAVED_RAM_TMPFS_DATA_FOLDER" ]; then
		mkdir -p "$SAVED_RAM_TMPFS_OPTIMIZER_VALUES_DATA_FOLDER"
        mount -t tmpfs -o "$TMFS_ARGUMENTS" tmpfs "$SAVED_RAM_TMPFS_OPTIMIZER_VALUES_DATA_FOLDER"

		mkdir -p "$RAM_TMPFS_CURRENT_VALUES_DATA_FOLDER"
        mount -t tmpfs -o "$TMFS_ARGUMENTS" tmpfs "$RAM_TMPFS_CURRENT_VALUES_DATA_FOLDER"
	fi

}

store_tmpfs_ram_value()(
	VALUE_DIR="$1"

	VALUE=$(cat $VALUE_DIR)
	VALUE_NAME="$(basename "$VALUE_DIR")"
	TMPFS_TARGET_DIR="$SAVED_RAM_TMPFS_OPTIMIZER_VALUES_DATA_FOLDER/$VALUE_NAME"
	
	cat > "$TMPFS_TARGET_DIR" <<EOF
$VALUE_NAME=$(printf '%q' "$VALUE")
EOF
)

ram_swappiness(){
	if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
		if [[ $RAM_CLASS == "verylow" ]]; then
			if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 70 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 450 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 150 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 80 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 1200 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 900 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			else
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 60 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 1200 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 900 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 70 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 2400 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 1800 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 1200 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			fi
		elif [[ $RAM_CLASS == "low" ]]; then
			if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 60 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 500 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 375 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 250 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 125 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 70 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 1000 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 750 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 500 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 250 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			else
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 50 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 1000 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 750 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 500 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 250 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 60 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 2000 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 1500 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 1000 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 500 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			fi
		elif [[ $RAM_CLASS == "mid" ]]; then
			if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 50 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 100 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 60 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 800 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			else
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 40 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 800 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 50 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 1600 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 1200 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 800 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			fi
		elif [[ $RAM_CLASS == "high" ]]; then
			if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 40 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 225 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 150 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 75 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 50 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 450 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 150 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			else
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 30 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 450 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 150 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 40 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 1200 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 900 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			fi
		elif [[ $RAM_CLASS == "veryhigh" ]]; then
			if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 30 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 150 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 100 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 50 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 40 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 100 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			else
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 30 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 100 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 40 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 800 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			fi
		fi
	elif [[ "$RAM_OPTIMIZATION_GOAL" == "throughput" ]]; then
		if [[ $RAM_CLASS == "verylow" ]]; then
			if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 140 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 500 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 375 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 250 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 125 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 160 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 1000 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 750 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 500 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 250 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			else
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 120 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 1000 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 750 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 500 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 250 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 140 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 2000 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 1500 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 1000 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 500 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			fi
		elif [[ $RAM_CLASS == "low" ]]; then
			if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 120 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 100 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 140 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 800 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			else
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 140 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 800 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 160 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 1600 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 1200 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 800 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			fi
		elif [[ $RAM_CLASS == "mid" ]]; then
			if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 140 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 225 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 150 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 75 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 160 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 450 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 150 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			else
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 120 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 450 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 150 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 140 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 1200 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 900 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			fi
		elif [[ $RAM_CLASS == "high" ]]; then
			if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 120 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 150 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 100 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 50 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 140 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 100 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			else
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 100 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 100 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 120 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 800 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 600 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			fi
		elif [[ $RAM_CLASS == "veryhigh" ]]; then
			if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 100 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 100 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 75 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 50 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 25 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 120 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 150 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 100 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 50 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			else
				if [[ $ZRAM_ACTIVE == "false" ]]; then
					echo 120 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 150 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 100 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 50 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				else
					echo 140 | tee /proc/sys/vm/swappiness
					if [[ $CPU_CLASS == "high" ]]; then
						echo 400 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "mid" ]]; then
						echo 300 | tee /proc/sys/vm/vfs_cache_pressure
					elif [[ $CPU_CLASS == "low" ]]; then
						echo 200 | tee /proc/sys/vm/vfs_cache_pressure
					else
						echo 100 | tee /proc/sys/vm/vfs_cache_pressure
					fi
				fi
			fi
		fi
	fi

	store_tmpfs_ram_value /proc/sys/vm/swappiness &
	store_tmpfs_ram_value /proc/sys/vm/vfs_cache_pressure &
	wait
}

ram_deduplication(){

	#Enable RAM deduplication:
	echo 1 |  tee /sys/kernel/mm/ksm/run
	
	#LATENCY FOCUSED RAM DEDUPLICATION:
	if [[ "$CPU_OPTIMIZATION_GOAL" == "latency" ]]; then
		if [[ $CPU_CLASS == "verylow" ]]; then
			echo 250 |  tee /sys/kernel/mm/ksm/pages_to_scan
			echo 40 |  tee /sys/kernel/mm/ksm/sleep_millisecs
			echo 256000 |  tee /sys/kernel/mm/ksm/max_page_sharing
		elif [[ $CPU_CLASS == "low" ]]; then
			echo 500 |  tee /sys/kernel/mm/ksm/pages_to_scan
			echo 30 |  tee /sys/kernel/mm/ksm/sleep_millisecs
			echo 512000 |  tee /sys/kernel/mm/ksm/max_page_sharing
		elif [[ $CPU_CLASS == "mid" ]]; then
			echo 750 |  tee /sys/kernel/mm/ksm/pages_to_scan
			echo 20 |  tee /sys/kernel/mm/ksm/sleep_millisecs
			echo 768000 |  tee /sys/kernel/mm/ksm/max_page_sharing
		elif [[ $CPU_CLASS == "high" ]]; then
			echo 1000 |  tee /sys/kernel/mm/ksm/pages_to_scan
			echo 10 |  tee /sys/kernel/mm/ksm/sleep_millisecs
			echo 1024000 |  tee /sys/kernel/mm/ksm/max_page_sharing
		else
			echo "ERROR WITH MEMORY DEDUPLICATION: ERROR DETECTING CPU_CLASS, SKIPPING"
		fi
		
	#THROUGHPUT FOCUSED RAM DEDUPLICATION:
	elif [[ "$CPU_OPTIMIZATION_GOAL" == "throughput" ]]; then
		if [[ $CPU_CLASS == "verylow" ]]; then
			echo 1250 |  tee /sys/kernel/mm/ksm/pages_to_scan
			echo 200 |  tee /sys/kernel/mm/ksm/sleep_millisecs
			echo 1280000 |  tee /sys/kernel/mm/ksm/max_page_sharing
		elif [[ $CPU_CLASS == "low" ]]; then
			echo 1500 |  tee /sys/kernel/mm/ksm/pages_to_scan
			echo 200 |  tee /sys/kernel/mm/ksm/sleep_millisecs
			echo 1536000 |  tee /sys/kernel/mm/ksm/max_page_sharing
		elif [[ $CPU_CLASS == "mid" ]]; then
			echo 1750 |  tee /sys/kernel/mm/ksm/pages_to_scan
			echo 200 |  tee /sys/kernel/mm/ksm/sleep_millisecs
			echo 1792000 |  tee /sys/kernel/mm/ksm/max_page_sharing
		elif [[ $CPU_CLASS == "high" ]]; then
			echo 2000 |  tee /sys/kernel/mm/ksm/pages_to_scan
			echo 200 |  tee /sys/kernel/mm/ksm/sleep_millisecs
			echo 2048000 |  tee /sys/kernel/mm/ksm/max_page_sharing
		else
			echo "ERROR WITH MEMORY DEDUPLICATION: ERROR DETECTING CPU_CLASS, SKIPPING"
		fi
	fi

	store_tmpfs_ram_value /sys/kernel/mm/ksm/pages_to_scan &
	store_tmpfs_ram_value /sys/kernel/mm/ksm/sleep_millisecs &
	store_tmpfs_ram_value /sys/kernel/mm/ksm/max_page_sharing &
	wait
}

ram_vm_optimizations(){
	if [[ $CPU_CLASS == "verylow" ]]; then
		if [[ $RAM_CLASS == "high" || $RAM_CLASS == "veryhigh" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 80 |  tee /proc/sys/vm/stat_interval
				else
					echo 160 |  tee /proc/sys/vm/stat_interval
				fi
			else
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 40 |  tee /proc/sys/vm/stat_interval
				else
					echo 80 |  tee /proc/sys/vm/stat_interval
				fi
			fi
		else
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 40 |  tee /proc/sys/vm/stat_interval
				else
					echo 80 |  tee /proc/sys/vm/stat_interval
				fi
			else
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 20 |  tee /proc/sys/vm/stat_interval
				else
					echo 40 |  tee /proc/sys/vm/stat_interval
				fi
			fi
		fi
	elif [[ $CPU_CLASS == "low" ]]; then
		if [[ $RAM_CLASS == "high" || $RAM_CLASS == "veryhigh" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 40 |  tee /proc/sys/vm/stat_interval
				else
					echo 80 |  tee /proc/sys/vm/stat_interval
				fi
			else
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 20 |  tee /proc/sys/vm/stat_interval
				else
					echo 40 |  tee /proc/sys/vm/stat_interval
				fi
			fi
		else
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 20 |  tee /proc/sys/vm/stat_interval
				else
					echo 40 |  tee /proc/sys/vm/stat_interval
				fi
			else
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 10 |  tee /proc/sys/vm/stat_interval
				else
					echo 20 |  tee /proc/sys/vm/stat_interval
				fi
			fi
		fi
	elif [[ $CPU_CLASS == "mid" ]]; then
		if [[ $RAM_CLASS == "high" || $RAM_CLASS == "veryhigh" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 20 |  tee /proc/sys/vm/stat_interval
				else
					echo 40 |  tee /proc/sys/vm/stat_interval
				fi
			else
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 10 |  tee /proc/sys/vm/stat_interval
				else
					echo 20 |  tee /proc/sys/vm/stat_interval
				fi
			fi
		else
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 10 |  tee /proc/sys/vm/stat_interval
				else
					echo 20 |  tee /proc/sys/vm/stat_interval
				fi
			else
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 5 |  tee /proc/sys/vm/stat_interval
				else
					echo 10 |  tee /proc/sys/vm/stat_interval
				fi
			fi
		fi
	elif [[ $CPU_CLASS == "high" ]]; then
		if [[ $RAM_CLASS == "high" || $RAM_CLASS == "veryhigh" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 10 |  tee /proc/sys/vm/stat_interval
				else
					echo 20 |  tee /proc/sys/vm/stat_interval
				fi
			else
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 5 |  tee /proc/sys/vm/stat_interval
				else
					echo 10 |  tee /proc/sys/vm/stat_interval
				fi
			fi
		else
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 5 |  tee /proc/sys/vm/stat_interval
				else
					echo 10 |  tee /proc/sys/vm/stat_interval
				fi
			else
				if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
					echo 2 |  tee /proc/sys/vm/stat_interval
				else
					echo 5 |  tee /proc/sys/vm/stat_interval
				fi
			fi
		fi
	fi
    if [[ $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
	    if [[ $RAM_CLASS == "verylow" ]]; then
		    echo 70 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((32 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes #Start flushing at 32 MB
		    echo $((128 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes #Hard cap at 128 MB
			if [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 800 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 400 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 1600 | tee /proc/sys/vm/dirty_expire_centisecs
				echo 800 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    elif [[ $RAM_CLASS == "low" ]]; then
		    echo 80 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((64 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((256 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
		    if [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 1000 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 500 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 2000 | tee /proc/sys/vm/dirty_expire_centisecs
				echo 1000 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    elif [[ $RAM_CLASS == "mid" ]]; then
		    echo 90 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((128 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((512 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
		    if [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 1200 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 600 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 2400 | tee /proc/sys/vm/dirty_expire_centisecs
				echo 1200 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    elif [[ $RAM_CLASS == "high" ]]; then
		    echo 95 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((256 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((1024 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
		    if [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 1400 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 700 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 2800 | tee /proc/sys/vm/dirty_expire_centisecs
				echo 1400 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    elif [[ $RAM_CLASS == "veryhigh" ]]; then
		    echo 100 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((512 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((2048 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
		    if [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 1600 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 800 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 3200 | tee /proc/sys/vm/dirty_expire_centisecs
				echo 1600 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    fi

    elif [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" ]]; then
	    if [[ $RAM_CLASS == "verylow" ]]; then
		    echo 70 |  tee /proc/sys/vm/overcommit_ratio
            #Changing these value seems to help lower the USB device's temps, very important for portable installs, specially SD cards which can get VERY HOT under I/O pressure. NOTE: Using either too low or too high values can create extremely high temperatures for target device, use carefully.
		    echo $((16 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((64 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
			if [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 400 | tee /proc/sys/vm/dirty_expire_centisecs
				echo 200 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 800 | tee /proc/sys/vm/dirty_expire_centisecs
				echo 400 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
		    echo 5 | tee /proc/sys/vm/laptop_mode
	    elif [[ $RAM_CLASS == "low" ]]; then
		    echo 80 |  tee /proc/sys/vm/overcommit_ratio
		    #Lowering these value seems to help lower the USB device's temps, very important for portable installs, specially SD cards which can get VERY HOT under I/O pressure
		    echo $((32 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((128 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
			if [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 600 | tee /proc/sys/vm/dirty_expire_centisecs
				echo 300 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 1200 | tee /proc/sys/vm/dirty_expire_centisecs
				echo 600 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
    	    echo 5 | tee /proc/sys/vm/laptop_mode
	    elif [[ $RAM_CLASS == "mid" ]]; then
		    echo 90 |  tee /proc/sys/vm/overcommit_ratio
		    #Lowering these value seems to help lower the USB device's temps, very important for portable installs, specially SD cards which can get VERY HOT under I/O pressure
		    echo $((64 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((256 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
			if [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 800 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 400 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 1600 | tee /proc/sys/vm/dirty_expire_centisecs
				echo 800 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
    	    echo 5 | tee /proc/sys/vm/laptop_mode
	    elif [[ $RAM_CLASS == "high" ]]; then
		    echo 95 |  tee /proc/sys/vm/overcommit_ratio
            #Lowering these value seems to help lower the USB device's temps, very important for portable installs, specially SD cards which can get VERY HOT under I/O pressure
		    echo $((128 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((512 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
		    echo 500 | tee /proc/sys/vm/dirty_expire_centisecs
		    echo 250 | tee /proc/sys/vm/dirty_writeback_centisecs
			if [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 1000 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 500 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 2000 | tee /proc/sys/vm/dirty_expire_centisecs
				echo 1000 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
		    echo 5 | tee /proc/sys/vm/laptop_mode
	    elif [[ $RAM_CLASS == "veryhigh" ]]; then
		    echo 100 |  tee /proc/sys/vm/overcommit_ratio
    	    #Lowering these value seems to help lower the USB device's temps, very important for portable installs, specially SD cards which can get VERY HOT under I/O pressure
		    echo $((256 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((1024 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
			if [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 1200 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 600 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$USB_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 2400 | tee /proc/sys/vm/dirty_expire_centisecs
				echo 1200 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
    	    echo 5 | tee /proc/sys/vm/laptop_mode
	    fi

    elif [[ $STORAGE_ROOT_DEVICE_TYPE == "ssd" ]]; then
	    if [[ $RAM_CLASS == "verylow" ]]; then
		    echo 70 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((32 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((128 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
			if [[ "$SSD_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 200 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 100 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$SSD_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 400 | tee /proc/sys/vm/dirty_expire_centisecs #Expire after 2 seconds
				echo 200 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    elif [[ $RAM_CLASS == "low" ]]; then
		    echo 80 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((64 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((256 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
		    echo 131072 |  tee /proc/sys/vm/min_free_kbytes
			if [[ "$SSD_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 400 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 200 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$SSD_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 800 | tee /proc/sys/vm/dirty_expire_centisecs #Expire after 2 seconds
				echo 400 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    elif [[ $RAM_CLASS == "mid" ]]; then
		    echo 90 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((128 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((512 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
			if [[ "$SSD_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 600 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 300 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$SSD_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 1200 | tee /proc/sys/vm/dirty_expire_centisecs #Expire after 2 seconds
				echo 600 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    elif [[ $RAM_CLASS == "high" ]]; then
		    echo 95 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((256 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((1024 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
			if [[ "$SSD_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 800 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 400 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$SSD_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 1600 | tee /proc/sys/vm/dirty_expire_centisecs #Expire after 2 seconds
				echo 800 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    elif [[ $RAM_CLASS == "veryhigh" ]]; then
		    echo 100 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((512 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((2048 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
			if [[ "$SSD_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 1000 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 500 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$SSD_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 2000 | tee /proc/sys/vm/dirty_expire_centisecs #Expire after 2 seconds
				echo 1000 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    fi
    elif [[ $STORAGE_ROOT_DEVICE_TYPE == "nvme" ]]; then
	    if [[ $RAM_CLASS == "verylow" ]]; then
		    echo 70 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((64 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((256 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
			if [[ "$NVME_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 100 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 50 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$NVME_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 200 | tee /proc/sys/vm/dirty_expire_centisecs #Expire after 2 seconds
				echo 100 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    elif [[ $RAM_CLASS == "low" ]]; then
		    echo 80 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((128 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((512 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
			if [[ "$NVME_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 200 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 100 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$NVME_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 400 | tee /proc/sys/vm/dirty_expire_centisecs #Expire after 2 seconds
				echo 200 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    elif [[ $RAM_CLASS == "mid" ]]; then
		    echo 90 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((256 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((1024 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
			if [[ "$NVME_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 400 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 200 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$NVME_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 800 | tee /proc/sys/vm/dirty_expire_centisecs #Expire after 2 seconds
				echo 400 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    elif [[ $RAM_CLASS == "high" ]]; then
		    echo 95 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((512 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((2048 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
			if [[ "$NVME_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 600 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 300 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$NVME_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 1200 | tee /proc/sys/vm/dirty_expire_centisecs #Expire after 2 seconds
				echo 600 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    elif [[ $RAM_CLASS == "veryhigh" ]]; then
		    echo 100 |  tee /proc/sys/vm/overcommit_ratio
		    echo $((1024 * 1024 * 1024)) | tee /proc/sys/vm/dirty_background_bytes
		    echo $((4096 * 1024 * 1024)) | tee /proc/sys/vm/dirty_bytes
			if [[ "$NVME_STORAGE_OPTIMIZATION_GOAL" == "latency" ]]; then
				echo 800 | tee /proc/sys/vm/dirty_expire_centisecs
		    	echo 400 | tee /proc/sys/vm/dirty_writeback_centisecs
			elif [[ "$NVME_STORAGE_OPTIMIZATION_GOAL" == "throughput" ]]; then
				echo 1600 | tee /proc/sys/vm/dirty_expire_centisecs #Expire after 2 seconds
				echo 800 | tee /proc/sys/vm/dirty_writeback_centisecs
			fi
	    fi
    fi

	#NOTE: PAGE-CLUSTER VALUE INCREASES LOGARITHMICLY
    if [[ "$CPU_OPTIMIZATION_GOAL" == "latency" ]]; then
	    if [[ $CPU_CLASS == "verylow" ]]; then
	        echo 5 |  tee /proc/sys/vm/compaction_proactiveness
	        echo 2 |  tee /proc/sys/vm/page_lock_unfairness
			echo 4 |  tee /proc/sys/vm/page-cluster
	    elif [[ $CPU_CLASS == "low" ]]; then
	        echo 10 |  tee /proc/sys/vm/compaction_proactiveness
	        echo 3 |  tee /proc/sys/vm/page_lock_unfairness
			echo 5 |  tee /proc/sys/vm/page-cluster
	    elif [[ $CPU_CLASS == "mid" ]]; then
	        echo 15 |  tee /proc/sys/vm/compaction_proactiveness
	        echo 4 |  tee /proc/sys/vm/page_lock_unfairness
			echo 6 |  tee /proc/sys/vm/page-cluster
	    elif [[ $CPU_CLASS == "high" ]]; then
	        echo 20 |  tee /proc/sys/vm/compaction_proactiveness
	        echo 5 |  tee /proc/sys/vm/page_lock_unfairness
			echo 7 |  tee /proc/sys/vm/page-cluster
	    fi
    elif [[ "$CPU_OPTIMIZATION_GOAL" == "throughput" ]]; then
	    if [[ $CPU_CLASS == "verylow" ]]; then
	        echo 10 |  tee /proc/sys/vm/compaction_proactiveness
	        echo 5 |  tee /proc/sys/vm/page_lock_unfairness
			echo 9 |  tee /proc/sys/vm/page-cluster
	    elif [[ $CPU_CLASS == "low" ]]; then
	        echo 20 |  tee /proc/sys/vm/compaction_proactiveness
	        echo 10 |  tee /proc/sys/vm/page_lock_unfairness
			echo 10 |  tee /proc/sys/vm/page-cluster
	    elif [[ $CPU_CLASS == "mid" ]]; then
	        echo 30 |  tee /proc/sys/vm/compaction_proactiveness
	        echo 15 |  tee /proc/sys/vm/page_lock_unfairness
			echo 11 |  tee /proc/sys/vm/page-cluster
	    elif [[ $CPU_CLASS == "high" ]]; then
	        echo 40 |  tee /proc/sys/vm/compaction_proactiveness
	        echo 20 |  tee /proc/sys/vm/page_lock_unfairness
			echo 12 |  tee /proc/sys/vm/page-cluster
	    fi
    fi

	if [[ "$RAM_OPTIMIZATION_GOAL" == "latency" ]]; then
		if [[ $RAM_CLASS == "verylow" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 40 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 20 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			else
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 10 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 5 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			fi
		elif [[ $RAM_CLASS == "low" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 80 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 40 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			else
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 20 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 10 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			fi
		elif [[ $RAM_CLASS == "mid" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 120 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 60 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			else
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 30 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 15 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			fi
		elif [[ $RAM_CLASS == "high" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 160 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 80 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			else
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 40 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 20 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			fi
		elif [[ $RAM_CLASS == "veryhigh" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 100 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 50 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			else
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 50 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 25 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			fi
		fi
	elif [[ "$RAM_OPTIMIZATION_GOAL" == "throughput" ]]; then
		if [[ $RAM_CLASS == "verylow" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 200 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 100 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			else
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 100 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 50 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			fi
		elif [[ $RAM_CLASS == "low" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 400 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 200 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			else
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 200 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 100 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			fi
		elif [[ $RAM_CLASS == "mid" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 600 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 300 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			else
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 300 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 150 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			fi
		elif [[ $RAM_CLASS == "high" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 800 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 400 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			else
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 400 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 200 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			fi
		elif [[ $RAM_CLASS == "veryhigh" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" ]]; then
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 1000 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 500 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			else
				if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
					echo 500 |  tee /proc/sys/vm/watermark_scale_factor
				else
					echo 250 |  tee /proc/sys/vm/watermark_scale_factor
				fi
				echo 0 |  tee /proc/sys/vm/watermark_boost_factor
			fi
		fi
	fi

	if [[ $RAM_CLASS == "verylow" ]]; then
		echo 262144 |  tee /proc/sys/vm/min_free_kbytes
		echo 65536 |  tee /proc/sys/vm/max_map_count
	elif [[ $RAM_CLASS == "low" ]]; then
		echo 524288 |  tee /proc/sys/vm/min_free_kbytes
		echo 131072 |  tee /proc/sys/vm/max_map_count
	elif [[ $RAM_CLASS == "mid" ]]; then
		echo 786432 |  tee /proc/sys/vm/min_free_kbytes
		echo 262144 |  tee /proc/sys/vm/max_map_count
	elif [[ $RAM_CLASS == "high" ]]; then
		echo 1048576 |  tee /proc/sys/vm/min_free_kbytes
		echo 327680 |  tee /proc/sys/vm/max_map_count
	elif [[ $RAM_CLASS == "veryhigh" ]]; then
		echo 1310720 |  tee /proc/sys/vm/min_free_kbytes
		echo 393216 |  tee /proc/sys/vm/max_map_count
	fi


	if [[ $OPTIMIZATION_PROFILE_USECASE == "server" ]]; then
		if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
			echo 4 |  tee /proc/sys/vm/zone_reclaim_mode
		else
			echo 1 |  tee /proc/sys/vm/zone_reclaim_mode
		fi
		
		if [[ $RAM_CLASS == "verylow" || $RAM_CLASS == "low" || $RAM_CLASS == "mid" ]]; then
			echo 0 |  tee /proc/sys/vm/overcommit_memory
		else
			if [[ "$CPU_CLASS" == "verylow" || "$CPU_CLASS" == "low" ]]; then
				echo 1 |  tee /proc/sys/vm/overcommit_memory
			else
				echo 2 |  tee /proc/sys/vm/overcommit_memory
			fi
		fi
	else
		echo 0 |  tee /proc/sys/vm/overcommit_memory
		if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
			echo 4 |  tee /proc/sys/vm/zone_reclaim_mode
		elif [[ $RAM_CLASS == "verylow" || $RAM_CLASS == "low" || $RAM_CLASS == "mid" ]]; then
			echo 1 |  tee /proc/sys/vm/zone_reclaim_mode
		else
			echo 0 |  tee /proc/sys/vm/zone_reclaim_mode
		fi
	fi

	store_tmpfs_ram_value /proc/sys/vm/stat_interval &
	store_tmpfs_ram_value /proc/sys/vm/overcommit_ratio &
	store_tmpfs_ram_value /proc/sys/vm/dirty_background_bytes &
	store_tmpfs_ram_value /proc/sys/vm/dirty_bytes &
	store_tmpfs_ram_value /proc/sys/vm/dirty_expire_centisecs &
	store_tmpfs_ram_value /proc/sys/vm/dirty_writeback_centisecs &
	store_tmpfs_ram_value /proc/sys/vm/laptop_mode &
	store_tmpfs_ram_value /proc/sys/vm/compaction_proactiveness &
	store_tmpfs_ram_value /proc/sys/vm/page_lock_unfairness &
	store_tmpfs_ram_value /proc/sys/vm/page-cluster &
	store_tmpfs_ram_value /proc/sys/vm/watermark_scale_factor &
	store_tmpfs_ram_value /proc/sys/vm/watermark_boost_factor &
	store_tmpfs_ram_value /proc/sys/vm/min_free_kbytes &
	store_tmpfs_ram_value /proc/sys/vm/max_map_count &
	store_tmpfs_ram_value /proc/sys/vm/min_free_kbytes &
	store_tmpfs_ram_value /proc/sys/vm/zone_reclaim_mode &
	store_tmpfs_ram_value /proc/sys/vm/overcommit_memory &
	wait
	
}

ram_zram_configuration(){

	#DEFAULT VALUES
	ZRAM_ALGO="zstd"
	ZRAM_PERCENTAGE=100
	ZRAM_AMOUNT="1G"
	ZRAM_PRIORITY=500

	if [[ $ZSWAP_ACTIVE == "true" ]]; then
		if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
			ZRAM_PERCENTAGE=25
		elif [[ $RAM_CLASS == "verylow" || $RAM_CLASS == "low" ]]; then
			ZRAM_PERCENTAGE="75"
		else
			ZRAM_PERCENTAGE=50
		fi
	else
		ZRAM_PERCENTAGE=100
	fi

    if [[ "$CPU_CLASS" == "verylow" || "$CPU_CLASS" == "low" ]]; then
		if [[ $RAM_CLASS == "verylow" || $RAM_CLASS == "low" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "hdd" || $STORAGE_ROOT_DEVICE_TYPE == "usb" ]]; then
            	ZRAM_ALGO="zstd"
			else
				if [[ $ZSWAP_ACTIVE == "true" ]]; then
            		ZRAM_ALGO="zstd"
				else
					ZRAM_ALGO="lz4hc"
				fi
			fi
		else
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "hdd" || $STORAGE_ROOT_DEVICE_TYPE == "usb" ]]; then
				if [[ $ZSWAP_ACTIVE == "true" ]]; then
            		ZRAM_ALGO="zstd"
				else
					ZRAM_ALGO="lz4hc"
				fi
			else
				if [[ $ZSWAP_ACTIVE == "true" ]]; then
            		ZRAM_ALGO="lz4hc"
				else
					ZRAM_ALGO="lz4"
				fi
			fi
		fi
	elif [[ "$CPU_CLASS" == "mid" || "$CPU_CLASS" == "high" ]]; then
		if [[ $RAM_CLASS == "verylow" || $RAM_CLASS == "low" || $RAM_CLASS == "mid" ]]; then
			ZRAM_ALGO="zstd"
		elif [[ $RAM_CLASS == "high" ]]; then
			if [[ $STORAGE_ROOT_DEVICE_TYPE == "hdd" || $STORAGE_ROOT_DEVICE_TYPE == "usb" ]]; then
                ZRAM_ALGO="zstd"
            else
				if [[ $ZSWAP_ACTIVE == "true" ]]; then
            		ZRAM_ALGO="zstd"
				else
					ZRAM_ALGO="lz4hc"
				fi
            fi
        else
            if [[ $STORAGE_DEVICE_TYPE == "ssd" || $STORAGE_ROOT_DEVICE_TYPE == "hdd" || $STORAGE_ROOT_DEVICE_TYPE == "usb" ]]; then
                if [[ $ZSWAP_ACTIVE == "true" ]]; then
            		ZRAM_ALGO="zstd"
				else
					ZRAM_ALGO="lz4hc"
				fi
            else
				if [[ $ZSWAP_ACTIVE == "true" ]]; then
            		ZRAM_ALGO="lz4hc"
				else
					ZRAM_ALGO="lz4"
				fi
            fi
        fi
	fi

	if [[ $ZRAM_PERCENTAGE == "100" ]]; then
		ZRAM_AMOUNT=$(( RAM_GB_PHYSICAL + 1 ))
	else
		ZRAM_AMOUNT=$(( RAM_GB_PHYSICAL * ZRAM_PERCENTAGE / 100 ))
	fi

	modprobe zram
	echo ${ZRAM_ALGO} | tee $SYSTEM_ZRAM_BLOCK_DEVICE_DIR/comp_algorithm
	echo "${ZRAM_AMOUNT}G" | tee $SYSTEM_ZRAM_BLOCK_DEVICE_DIR/disksize
	mkswap $SYSTEM_ZRAM_DEVICE_DIR
	swapon -p ${ZRAM_PRIORITY} $SYSTEM_ZRAM_DEVICE_DIR

	store_tmpfs_ram_value $SYSTEM_ZRAM_BLOCK_DEVICE_DIR/comp_algorithm &
	store_tmpfs_ram_value $SYSTEM_ZRAM_BLOCK_DEVICE_DIR/disksize &
	wait

}

ram_zswap_configuration(){

	#IMPORTANT: ZSWAP REQUIRES ANOTHER SWAP DEVICE TO WORK (CAN BE ENABLED AFTER THIS)
	#ZSWAP DOES NOT CREATE A SWAP DEVICE

	#DEFAULT VALUES
	ZSWAP_ALGO="zstd"
	ZSWAP_MAX_POOL_PERCENT="50"
	ZSWAP_ACCEPT_THRESHOLD_PERCENT="90"

	if [[ $ZRAM_ACTIVE == "true" ]]; then
		if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" ]]; then
			ZSWAP_MAX_POOL_PERCENT="75"
		elif [[ $RAM_CLASS == "verylow" || $RAM_CLASS == "low" ]]; then
			ZSWAP_MAX_POOL_PERCENT="25"
		else
			ZSWAP_MAX_POOL_PERCENT="50"
		fi
	else
		ZSWAP_MAX_POOL_PERCENT="100"
	fi

	if [[ $RAM_CLASS == "verylow" ]]; then
		if [[ $ZRAM_ACTIVE == "true" ]]; then
			ZSWAP_ACCEPT_THRESHOLD_PERCENT="60"
		else
			ZSWAP_ACCEPT_THRESHOLD_PERCENT="65"
		fi
	elif [[ $RAM_CLASS == "low" ]]; then
		if [[ $ZRAM_ACTIVE == "true" ]]; then
			ZSWAP_ACCEPT_THRESHOLD_PERCENT="70"
		else
			ZSWAP_ACCEPT_THRESHOLD_PERCENT="75"
		fi
	elif [[ $RAM_CLASS == "mid" ]]; then
		if [[ $ZRAM_ACTIVE == "true" ]]; then
			ZSWAP_ACCEPT_THRESHOLD_PERCENT="80"
		else
			ZSWAP_ACCEPT_THRESHOLD_PERCENT="85"
		fi
	elif [[ $RAM_CLASS == "high" ]]; then
		if [[ $ZRAM_ACTIVE == "true" ]]; then
			ZSWAP_ACCEPT_THRESHOLD_PERCENT="90"
		else
			ZSWAP_ACCEPT_THRESHOLD_PERCENT="95"
		fi
	elif [[ $RAM_CLASS == "veryhigh" ]]; then
		if [[ $ZRAM_ACTIVE == "true" ]]; then
			ZSWAP_ACCEPT_THRESHOLD_PERCENT="95"
		else
			ZSWAP_ACCEPT_THRESHOLD_PERCENT="98"
		fi
	fi

	if [[ "$CPU_CLASS" == "verylow" || "$CPU_CLASS" == "low" ]]; then
		if [[ $RAM_CLASS == "verylow" || $RAM_CLASS == "low" ]]; then
			if [[ $STORAGE_SWAP_DEVICE_TYPE == "hdd" || $STORAGE_SWAP_DEVICE_TYPE == "usb" ]]; then
				if [[ $ZRAM_ACTIVE == "true" ]]; then
            		ZSWAP_ALGO="lz4hc"
				else
					ZSWAP_ALGO="zstd"
				fi
			else
				if [[ $ZRAM_ACTIVE == "true" ]]; then
            		ZSWAP_ALGO="lz4"
				else
					ZSWAP_ALGO="lz4hc"
				fi
			fi
		else
			if [[ $STORAGE_SWAP_DEVICE_TYPE == "hdd" || $STORAGE_SWAP_DEVICE_TYPE == "usb" ]]; then
				if [[ $ZRAM_ACTIVE == "true" ]]; then
            		ZSWAP_ALGO="lz4"
				else
					ZSWAP_ALGO="lz4hc"
				fi
			else
				ZSWAP_ALGO="lz4"
			fi
		fi
	elif [[ "$CPU_CLASS" == "mid" || "$CPU_CLASS" == "high" ]]; then
		if [[ $RAM_CLASS == "verylow" || $RAM_CLASS == "low" || $RAM_CLASS == "mid" ]]; then
			if [[ $ZRAM_ACTIVE == "true" ]]; then
				ZSWAP_ALGO="lz4hc"
			else
				ZSWAP_ALGO="zstd"
			fi
		elif [[ $RAM_CLASS == "high" ]]; then
			if [[ $STORAGE_SWAP_DEVICE_TYPE == "hdd" || $STORAGE_SWAP_DEVICE_TYPE == "usb" ]]; then
                if [[ $ZRAM_ACTIVE == "true" ]]; then
            		ZSWAP_ALGO="lz4hc"
				else
					ZSWAP_ALGO="zstd"
				fi
            else
				if [[ $ZRAM_ACTIVE == "true" ]]; then
            		ZSWAP_ALGO="lz4"
				else
					ZSWAP_ALGO="lz4hc"
				fi
            fi
        else
            if [[ $STORAGE_SWAP_DEVICE_TYPE == "ssd" || $STORAGE_SWAP_DEVICE_TYPE == "hdd" || $STORAGE_SWAP_DEVICE_TYPE == "usb" ]]; then
                if [[ $ZRAM_ACTIVE == "true" ]]; then
            		ZSWAP_ALGO="lz4"
				else
					ZSWAP_ALGO="lz4hc"
				fi
            else
				ZSWAP_ALGO="lz4"
            fi
        fi
	fi

	modprobe zswap
	echo 1 | tee /sys/module/zswap/parameters/enabled
	echo Y | tee /sys/module/zswap/parameters/shrinker_enabled
	echo ${ZSWAP_ALGO} | tee /sys/module/zswap/parameters/compressor
	echo ${ZSWAP_MAX_POOL_PERCENT} | tee /sys/module/zswap/parameters/max_pool_percent
	echo ${ZSWAP_ACCEPT_THRESHOLD_PERCENT} | tee /sys/module/zswap/parameters/accept_threshold_percent

	store_tmpfs_ram_value /sys/module/zswap/parameters/enabled &
	store_tmpfs_ram_value /sys/module/zswap/parameters/shrinker_enabled &
	store_tmpfs_ram_value /sys/module/zswap/parameters/compressor &
	store_tmpfs_ram_value /sys/module/zswap/parameters/max_pool_percent &
	store_tmpfs_ram_value /sys/module/zswap/parameters/accept_threshold_percent &
	wait

}

ram_disable_swapfiles(){
	if [[ -e $SYSTEM_DEFAULT_SWAPFILE ]]; then
		swapoff $SYSTEM_DEFAULT_SWAPFILE
	fi

	if [[ -e $SYSTEM_DEFAULT_SWAPFILE_2 ]]; then
		swapoff $SYSTEM_DEFAULT_SWAPFILE_2
	fi
}

ZSWAP_ACTIVE="false"
ZRAM_ACTIVE="false"
create_ram_data_folders

if [[ $SYSTEM_SWAP_PARTITION_DETECTED == "true" && $OPTIMIZATION_PROFILE_USECASE == "server" && $OPTIMIZATION_PROFILE != "zram_basic" ]]; then
	ZSWAP_ACTIVE="true"
	ram_zswap_configuration &
elif [[ $OPTIMIZATION_PROFILE_USECASE == "server" && $OPTIMIZATION_PROFILE != "zram_basic" ]]; then
	ZSWAP_ACTIVE="true"
	ZRAM_ACTIVE="true"
	ram_zswap_configuration &
	ram_zram_configuration &
elif [[ $RAM_CLASS != "verylow" && $RAM_CLASS != "low" && $OPTIMIZATION_PROFILE_USECASE != "gaming" && $OPTIMIZATION_PROFILE != "zram_basic" ]]; then
	ZSWAP_ACTIVE="true"
	ZRAM_ACTIVE="true"
	ram_zswap_configuration &
	ram_zram_configuration &
else
	ZRAM_ACTIVE="true"
	ram_zram_configuration &
fi

ram_disable_swapfiles &

if [[ $OPTIMIZATION_PROFILE != "zram_basic" ]]; then
	if [[ $OPTIMIZATION_PROFILE == "zram+swap_basic" ]]; then
		ram_swappiness &
	else
		ram_swappiness &
		if [[ "$CPU_CLASS" == "high" ]]; then
			if [[ $OPTIMIZATION_PROFILE_USECASE == "server" ]]; then
				ram_deduplication &
			fi
		fi
		ram_vm_optimizations &
	fi
fi
wait
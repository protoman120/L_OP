#!/bin/bash

#L_OP MAIN SCRIPT

if [[ $EUID -ne 0 ]]; then
    echo "Root access required, please retry with sudo."
    exit 1
fi

SCRIPT_MENU_TITLE_BARS="###################################"

script_check_folder_name(){
    if [[ $SCRIPT_DEV_BRANCH == "DEV" ]]; then
        if [[ $SCRIPT_MAIN_FOLDER_NAME != $SCRIPT_NAME ]]; then
            cd $SCRIPT_MAIN_FOLDER
            cd ..
            mv ./$SCRIPT_MAIN_FOLDER_NAME ./$SCRIPT_NAME
            cd ./$SCRIPT_NAME
            #Updates current directory
            source ./utility_scripts/script_directories.sh
        fi
    else
        if [[ $SCRIPT_MAIN_FOLDER_NAME != $SCRIPT_NAME_RELEASE ]]; then
            cd $SCRIPT_MAIN_FOLDER
            cd ..
            mv ./$SCRIPT_MAIN_FOLDER_NAME ./$SCRIPT_NAME_RELEASE
            cd ./$SCRIPT_NAME_RELEASE
            #Updates current directory
            source ./utility_scripts/script_directories.sh
        fi
    fi
}

script_check_install_dir(){
    if [[ $SCRIPT_DEV_BRANCH == "DEV" ]]; then
        SCRIPT_INSTALL_DIR=$SCRIPT_INSTALLED_DIR
        TESTING_MODE="true"
    else
        SCRIPT_INSTALL_DIR=$SCRIPT_INSTALLED_DIR_RELEASE
        TESTING_MODE="false"
    fi
}

script_clear_screen(){
    if [[ "$TESTING_MODE" == "false" ]]; then
        clear
    fi
}

run_script(){
    SCRIPT_DIR="$1"
    SCRIPT_NAME=$(basename $SCRIPT_DIR)

    echo "$SCRIPT_NAME started"
    $SCRIPT_DIR
    echo "$SCRIPT_NAME finished"
}

script_system_hardware_analysis(){
    run_script $CPU_ANALYSIS
    #gpu_analysis requires cpu_analysis to be completed first
    run_script $GPU_ANALYSIS &
    run_script $RAM_ANALYSIS &
    run_script $STORAGE_ANALYSIS &
    wait
}

script_system_software_analysis(){
    run_script $OS_ANALYSIS &
    wait
}

script_system_user_software_analysis(){
    run_script $DE_ANALYSIS &
    wait
}

script_system_hardware_optimizations(){

    if [[ $OPTIMIZATION_CPU_ENABLED == "enabled" ]]; then
        run_script $CPU_OPTIMIZATIONS &
    fi

    if [[ $OPTIMIZATION_GPU_ENABLED == "enabled" ]]; then
        run_script $GPU_OPTIMIZATIONS &
    fi
    
    if [[ $OPTIMIZATION_RAM_ENABLED == "enabled" ]]; then
        run_script $RAM_OPTIMIZATIONS &
    fi

    if [[ $OPTIMIZATION_STORAGE_ENABLED == "enabled" ]]; then
        run_script $STORAGE_OPTIMIZATIONS &
        run_script $STORAGE_ANALYSIS &
    fi

    wait
}

script_system_software_optimizations(){
    
    echo "Starting software optimizations:"
    echo "TMPFS: $OPTIMIZATION_TMPFS_CACHING_ENABLED"

    if [[ $OPTIMIZATION_OS_ENABLED == "enabled" ]]; then
        $KERNEL_OPTIMIZATIONS
    fi
    
    if [[ $OPTIMIZATION_NETWORK_ENABLED == "enabled" ]]; then
        $NETWORK_OPTIMIZATIONS
    fi

    if [[ $OPTIMIZATION_TMPFS_CACHING_ENABLED == "enabled" ]]; then
        $TMPFS_CACHING_SETUP
    fi

    if [[ $OPTIMIZATION_BOOTLOADER_ENABLED == "enabled" ]]; then
        #$BOOTLOADER_OPTIMIZATIONS
        echo ""
    fi

}

script_system_user_software_optimizations(){

    if [[ $OPTIMIZATION_DE_ENABLED == "enabled" ]]; then
        #$DE_OPTIMIZATIONS
        echo ""
    fi

}

setup_active_optimizations(){

    if [[ $OPTIMIZATION_PROFILE_USECASE == "gaming" ]]; then
        if [[ $RAM_CLASS == "high" || $RAM_CLASS == "veryhigh" ]]; then
            if [[ $CPU_CLASS == "mid" || $CPU_CLASS == "high" ]]; then
                TARGET_RAM_PRESSURE="mid"
            else
                TARGET_RAM_PRESSURE="high"
            fi
        else
            if [[ $CPU_CLASS == "mid" || $CPU_CLASS == "high" ]]; then
                TARGET_RAM_PRESSURE="low"
            else
                TARGET_RAM_PRESSURE="mid"
            fi
        fi
    elif [[ $OPTIMIZATION_PROFILE_USECASE == "desktop" || $OPTIMIZATION_PROFILE_USECASE == "server" ]]; then
        if [[ $RAM_CLASS == "high" || $RAM_CLASS == "veryhigh" ]]; then
            if [[ $CPU_CLASS == "mid" || $CPU_CLASS == "high" ]]; then
                TARGET_RAM_PRESSURE="high"
            else
                TARGET_RAM_PRESSURE="veryhigh"
            fi
        else
            if [[ $CPU_CLASS == "mid" || $CPU_CLASS == "high" ]]; then
                TARGET_RAM_PRESSURE="mid"
            else
                TARGET_RAM_PRESSURE="high"
            fi
        fi
    else
        TARGET_RAM_PRESSURE="mid"
    fi

    ACTIVE_OPTIMIZATIONS="enabled"

    if [[ $OPTIMIZATION_CPU_ENABLED == "enabled" ]]; then
        ACTIVE_CPU_OPTIMIZATION_ENABLED="enabled"
    else
        ACTIVE_CPU_OPTIMIZATION_ENABLED="disabled"
    fi

    if [[ $OPTIMIZATION_RAM_ENABLED == "enabled" ]]; then
        ACTIVE_RAM_OPTIMIZATION_ENABLED="enabled"
    else
        ACTIVE_RAM_OPTIMIZATION_ENABLED="disabled"
    fi

    if [[ $OPTIMIZATION_STORAGE_ENABLED == "enabled" ]] && [[ $OPTIMIZATION_PROFILE_USECASE == "server" || $OPTIMIZATION_PROFILE_USECASE == "server" || $CPU_CLASS == "mid" || $CPU_CLASS == "high" ]]; then
        ACTIVE_STORAGE_OPTIMIZATION_ENABLED="enabled"
    else
        ACTIVE_STORAGE_OPTIMIZATION_ENABLED="disabled"
    fi
    
}

pc_info(){
	MENU_SPACING="#############"

	echo ""
	echo "$MENU_SPACING $SCRIPT_NAME $MENU_SPACING"
	echo ""
	echo "PC SPECS:"
	echo ""
	
	echo "CPU:"
	echo "	- MODEL: $CPU_MODEL"
	echo "	- VENDOR ID: $CPU_VENDOR_ID"
	
	if (( CPU_MULTITHREADING_ENABLED > 1 )); then
		echo "	- MULTITHREADING: ENABLED"
	else
		echo "	- MULTITHREADING: DISABLED"
	fi
	
	echo "	- CORES: $CPU_CORES"
	echo "	- THREADS: $CPU_THREADS"

	if (( CPU_MIN_FREQ > 1000000 )); then
		echo "	- MIN. FREQ.: $CPU_MIN_FREQ_HUMAN_READABLE_GHZ Ghz"
	else
		echo "	- MIN. FREQ.: $CPU_MIN_FREQ_HUMAN_READABLE_MHZ Mhz"
	fi

	if (( CPU_MAX_FREQ > 1000000 )); then
		echo "	- MAX. FREQ.: $CPU_MAX_FREQ_HUMAN_READABLE_GHZ Ghz"
	else
		echo "	- MAX. FREQ.: $CPU_MAX_FREQ_HUMAN_READABLE_MHZ Mhz"
	fi
	
	if [[ "$CPU_VENDOR_ID" == "GenuineIntel" ]]; then
		echo "	- MAX TDP: $(($CURRENT_CPU_TDP_INTEL_HUMAN_READABLE+1)) W"
	fi
	
	echo "	- L3 CACHE: $CPU_L3_CACHE_SIZE_MB MB"
	echo "	- L2 CACHE: $CPU_L2_CACHE_SIZE_MB MB"
	
	if [[ "$CPU_L1D_CACHE_SIZE_KB" == "$CPU_L1I_CACHE_SIZE_KB" ]]; then
		echo "	- L1 CACHE: $CPU_L1D_CACHE_SIZE_KB KB"
	else
		echo "	- L1D (L1 DATA) CACHE: $CPU_L1D_CACHE_SIZE_KB KB"
		echo "	- L1I (L1 INSTRUCTION) CACHE: $CPU_L1I_CACHE_SIZE_KB KB"
	fi
	
	echo ""
	echo "RAM:"
	echo "	- AMOUNT: $RAM_GB_PHYSICAL GB"
	echo "	- GENERATION: $RAM_GENERATION"
	echo "	- SPEED: $RAM_SPEED MT/S"
	
	echo ""
	echo "OS:"
	if [[ "$SYSTEM_DISTRO_BASE_1" != "" ]]; then
		echo "	- DISTRIBUTION: $SYSTEM_CURRENT_DISTRO_VERSION ($SYSTEM_DISTRO_BASE_1 based)"
	else
		echo "	- DISTRIBUTION: $SYSTEM_CURRENT_DISTRO_VERSION"
	fi
	echo "	- KERNEL VERSION: $SYSTEM_KERNEL_VERSION"
}

profile_save_optimization_goals() {

    cat > "$SAVED_OPTIMIZATION_GOALS" <<EOF
        #SYSTEM USER

        export SYSTEM_USER=$(printf '%q' "$SYSTEM_USER")
        export SYSTEM_SETUP_USER=$(printf '%q' "$SYSTEM_SETUP_USER")

        SYSTEM_PORTABLE_INSTALL=$(printf '%q' "$SYSTEM_PORTABLE_INSTALL")

        #SCANNED HARDWARE (USED TO DETECT HARDWARE CHANGES ON PORTABLE INSTALLS):
        
        #ROOT STORAGE:
        STORAGE_ROOT_DEVICE_TYPE=$(printf '%q' "$STORAGE_ROOT_DEVICE_TYPE")
        #SWAP:
        SCANNED_SYSTEM_SWAP_PARTITION_DETECTED=$(printf '%q' "$SYSTEM_SWAP_PARTITION_DETECTED")
        #CPU:
        SCANNED_CPU_VENDOR_ID=$(printf '%q' "$SCANNED_CPU_VENDOR_ID")
        SCANNED_CPU_CLASSIFICATION=$(printf '%q' "$CPU_CLASS")
        #RAM:
        SCANNED_RAM_CLASSIFICATION=$(printf '%q' "$RAM_CLASS")

        #SELECTED PROFILE:

        OPTIMIZATION_PROFILE=$(printf '%q' "$OPTIMIZATION_PROFILE")
        OPTIMIZATION_PROFILE_USECASE=$(printf '%q' "$OPTIMIZATION_PROFILE_USECASE") 

        #HARDWARE OPTIMIZATIONS:
	
        #CPU OPTIMIZATIONS:
        OPTIMIZATION_CPU_ENABLED=$(printf '%q' "$OPTIMIZATION_CPU_ENABLED")      
        CPU_OPTIMIZATION_GOAL=$(printf '%q' "$CPU_OPTIMIZATION_GOAL")
        CPU_COOLING_OPTIMIZATION=$(printf '%q' "$CPU_COOLING_OPTIMIZATION")

        #GPU OPTIMIZATIONS:
        OPTIMIZATION_GPU_ENABLED=$(printf '%q' "$OPTIMIZATION_GPU_ENABLED")
        GPU_OPTIMIZATION_GOAL=$(printf '%q' "$GPU_OPTIMIZATION_GOAL")
        GPU_COOLING_OPTIMIZATION=$(printf '%q' "$GPU_COOLING_OPTIMIZATION")

        #RAM OPTIMIZATIONS:
        OPTIMIZATION_RAM_ENABLED=$(printf '%q' "$OPTIMIZATION_RAM_ENABLED")
        RAM_OPTIMIZATION_GOAL=$(printf '%q' "$RAM_OPTIMIZATION_GOAL")

        #NETWORK OPTIMIZATIONS:
        OPTIMIZATION_NETWORK_ENABLED=$(printf '%q' "$OPTIMIZATION_NETWORK_ENABLED")
        NETWORK_OPTIMIZATION_GOAL=$(printf '%q' "$NETWORK_OPTIMIZATION_GOAL")

        #STORAGE_OPTIMIZATIONS:
        OPTIMIZATION_STORAGE_ENABLED=$(printf '%q' "$OPTIMIZATION_STORAGE_ENABLED")
        HDD_STORAGE_OPTIMIZATION_GOAL=$(printf '%q' "$HDD_STORAGE_OPTIMIZATION_GOAL")
        SSD_STORAGE_OPTIMIZATION_GOAL=$(printf '%q' "$SSD_STORAGE_OPTIMIZATION_GOAL")
        USB_STORAGE_OPTIMIZATION_GOAL=$(printf '%q' "$USB_STORAGE_OPTIMIZATION_GOAL")
        NVME_STORAGE_OPTIMIZATION_GOAL=$(printf '%q' "$NVME_STORAGE_OPTIMIZATION_GOAL")

        #SOFTWARE OPTIMIZATIONS:
        OPTIMIZATION_OS_ENABLED=$(printf '%q' "$OPTIMIZATION_OS_ENABLED")
        OPTIMIZATION_TMPFS_CACHING_ENABLED=$(printf '%q' "$OPTIMIZATION_TMPFS_CACHING_ENABLED")
        OPTIMIZATION_DE_ENABLED=$(printf '%q' "$OPTIMIZATION_DE_ENABLED")
        OPTIMIZATION_BOOTLOADER_ENABLED=$(printf '%q' "$OPTIMIZATION_BOOTLOADER_ENABLED")

        #USER_SETTINGS:
        CPU_MULTITHREADING_SETTING=$(printf '%q' "$CPU_MULTITHREADING_SETTING")
        ADDITIONAL_CPU_COOLING=$(printf '%q' "$ADDITIONAL_CPU_COOLING")
        ADDITIONAL_GPU_COOLING=$(printf '%q' "$ADDITIONAL_GPU_COOLING")
        EXTREME_CPU_COOLING=$(printf '%q' "$EXTREME_CPU_COOLING")
        EXTREME_GPU_COOLING=$(printf '%q' "$EXTREME_GPU_COOLING")
        COMPATIBILITY_MODE=$(printf '%q' "$COMPATIBILITY_MODE")

        #ACTIVE_OPTIMIZATIONS:
        ACTIVE_OPTIMIZATIONS=$(printf '%q' "$ACTIVE_OPTIMIZATIONS")
        ACTIVE_CPU_OPTIMIZATION_ENABLED=$(printf '%q' "$ACTIVE_CPU_OPTIMIZATION_ENABLED")
        TARGET_CPU_TEMP=$(printf '%q' "$TARGET_CPU_TEMP")
        CRITICAL_CPU_TEMP=$(printf '%q' "$CRITICAL_CPU_TEMP")
        ACTIVE_RAM_OPTIMIZATION_ENABLED=$(printf '%q' "$ACTIVE_RAM_OPTIMIZATION_ENABLED")
        TARGET_RAM_PRESSURE=$(printf '%q' "$TARGET_RAM_PRESSURE")
        ACTIVE_STORAGE_OPTIMIZATION_ENABLED=$(printf '%q' "$ACTIVE_STORAGE_OPTIMIZATION_ENABLED")
EOF

}

profile_selection_ui() {

    FILECOUNTER=1

    if [[ $BASIC_INSTALL_SCRIPT == "true" ]]; then
        DIR=$SCRIPT_BASIC_PROFILES
    elif [[ $SCRIPT_UTILITIES_SETUP == "true" ]]; then
        DIR=$SCRIPT_EXTRA_UTILITY_SCRIPTS
    else
        DIR=$SCRIPT_PROFILES
    fi

    for FOUNDFILE in $DIR/*; do
        if [[ -f "$FOUNDFILE" ]]; then
            FILENAME[$FILECOUNTER]=$FOUNDFILE
	   		echo "$FILECOUNTER -> $(basename "$FOUNDFILE")"
		    ((FILECOUNTER++))
		fi
	done

    if [[ $INSTALL_SCRIPT == "true" && $BASIC_INSTALL_SCRIPT != "true" && $SCRIPT_UTILITIES_SETUP != "true" ]]; then
        echo "$FILECOUNTER -> Basic profiles"
    elif [[ $BASIC_INSTALL_SCRIPT == "true" && $SCRIPT_UTILITIES_SETUP != "true" ]]; then
        echo "$FILECOUNTER -> Regular profiles"
    fi

    echo "Select a profile:"
	read PROFILE_SELECTION
	while [[ $PROFILE_SELECTION == "" ]] || (($PROFILE_SELECTION > $FILECOUNTER)) || (($PROFILE_SELECTION < 0)) ; do
		echo "ERROR: The selection is invalid."
        echo "Select a profile:"
	    read PROFILE_SELECTION
	done
    SELECTED_PROFILE="${FILENAME[$PROFILE_SELECTION]}"
    echo "$SCRIPT_MENU_TITLE_BARS"
    echo "SELECTED OPTION: $(basename "$SELECTED_PROFILE")"
    echo "$SCRIPT_MENU_TITLE_BARS"

    if [[ $BASIC_INSTALL_SCRIPT != "true" && $SCRIPT_UTILITIES_SETUP != "true" ]]; then
        if (( $PROFILE_SELECTION == $FILECOUNTER )); then
            BASIC_INSTALL_SCRIPT="true"
            script_clear_screen
            profile_selection_ui
        else
            source $SELECTED_PROFILE
        fi
    elif [[ $BASIC_INSTALL_SCRIPT == "true" && $SCRIPT_UTILITIES_SETUP != "true" ]]; then
        if (( $PROFILE_SELECTION == $FILECOUNTER )); then
            BASIC_INSTALL_SCRIPT="false"
            script_clear_screen
            profile_selection_ui
        else
            source $SELECTED_PROFILE
        fi
    else
        if [[ $SCRIPT_UTILITIES_SETUP == "true" ]]; then
            $SELECTED_PROFILE
        else
            source $SELECTED_PROFILE
        fi
    fi
}

script_utilities_menu(){
    UTILITIES_SETUP="true"
	profile_selection_ui
}

uninstall_script(){

    if [[ $OPTIMIZATION_BOOTLOADER_ENABLED == "enabled" ]]; then
        $BOOTLOADER_REMOVE_OPTIMIZATIONS
    fi
    $SCRIPT_INCOMPATIBLE_SERVICES_HANDLER disable
    $SCRIPT_REMOVE_SERVICES
    $TMPFS_CACHING_SERVICES_REMOVAL
    $SCRIPT_TERMINAL_COMMANDS_REMOVAL
    rm -r $SCRIPT_SAVED_DATA
    rm -r $SCRIPT_INSTALL_DIR

    if [[ $INSTALLING_SCRIPT != "true" ]]; then
        ask_system_reboot
    fi

}

install_script(){

    #USER SETTINGS VARIABLES SETUP
    ADDITIONAL_CPU_COOLING="disabled"
    ADDITIONAL_GPU_COOLING="disabled"
    EXTREME_CPU_COOLING="disabled"
    EXTREME_GPU_COOLING="disabled"
    COMPATIBILITY_MODE="disabled"
    ACTIVE_OPTIMIZATIONS="disabled"
    ACTIVE_CPU_OPTIMIZATION_ENABLED="disabled"
    TARGET_CPU_TEMP=65
    CRITICAL_CPU_TEMP=90
    ACTIVE_RAM_OPTIMIZATION_ENABLED="disabled"
    TARGET_RAM_PRESSURE="mid"

	#PROFILE SELECTION
	profile_selection_ui
    #profile_selection_simple

    if [ -e $SCRIPT_INSTALL_DIR ]; then
        echo "L_OP ALREADY INSTALLED, UNINSTALL FIRST, THEN REINSTALL"
        return 0
    fi

    if [ ! -e "$SCRIPT_SAVED_DATA" ]; then
        mkdir -p "$SCRIPT_SAVED_DATA"
    fi

    if [ ! -e "$SCRIPT_TMPFS_DATA" ]; then
        mkdir -p "$SCRIPT_TMPFS_DATA"
    fi

    script_system_software_analysis
    script_system_user_software_analysis
	script_system_hardware_analysis

    source $SAVED_ROOT_STORAGE_DATA
    source $SAVED_OS_DATA

    if [[ $SYSTEM_VM == "true" ]]; then
        while true; do
            read -rp "Virtualized environment detected, is this a VM/Container? (Y/N): " answer
            case "$answer" in
                [Yy])
                    SYSTEM_PORTABLE_INSTALL="true"
                    CPU_COOLING_OPTIMIZATION="disabled"
                    GPU_COOLING_OPTIMIZATION="disabled"
                    break
                    ;;
                [Nn])
                    SYSTEM_PORTABLE_INSTALL="false"
                    break
                    ;;
                *)
                    echo ""
                    ;;
            esac
        done
    elif [[ $STORAGE_ROOT_DEVICE_TYPE == "usb" ]]; then
        while true; do
            read -rp "USB device detected as root storage, is this a portable install? (Y/N): " answer
            case "$answer" in
                [Yy])
                    SYSTEM_PORTABLE_INSTALL="true"
                    break
                    ;;
                [Nn])
                    SYSTEM_PORTABLE_INSTALL="false"
                    break
                    ;;
                *)
                    echo ""
                    ;;
            esac
        done
    else
        SYSTEM_PORTABLE_INSTALL="false"
    fi

    source $SAVED_CPU_DATA
    source $SAVED_RAM_DATA

    setup_active_optimizations

    #HARDWARE-BASED USER SETTINGS VARIABLES SETUP
    if [[ $CPU_MULTITHREADING_ACTIVE == "false" && $SYSTEM_PORTABLE_INSTALL == "false" ]]; then
        CPU_MULTITHREADING_SETTING="disabled"
    else
        CPU_MULTITHREADING_SETTING="enabled"
    fi

    #DISABLES FUNCTIONALITY THAT NEEDS A REWORK
    if [[ $OPTIMIZATION_BOOTLOADER_ENABLED == "enabled" ]]; then
        OPTIMIZATION_BOOTLOADER_ENABLED="disabled_until_reworked"
    fi
    if [[ $OPTIMIZATION_DE_ENABLED == "enabled" ]]; then
        OPTIMIZATION_DE_ENABLED="disabled_until_reworked"
    fi

    CHANGE_PROFILE_SETTINGS="false"
    while true; do
        read -rp "Want to modify profile settings? (Y/N): " answer
        case "$answer" in
            [Yy])
                CHANGE_PROFILE_SETTINGS="true"
                break
                ;;
            [Nn])
                CHANGE_PROFILE_SETTINGS="false"
                break
                ;;
            *)
                echo ""
                ;;
        esac
    done

    if [[ $CHANGE_PROFILE_SETTINGS == "true" ]]; then
        script_profile_settings
    fi

    #THIS IS HERE BECOUSE THIS FILE INCLUDES THE SELECTION FOR PORTABLE INSTALL AND PROFILE SETTINGS
    profile_save_optimization_goals

    cp -r $SCRIPT_MAIN_FOLDER $SCRIPT_INSTALL_DIR

    #SERVICES SETUP
    $SCRIPT_INCOMPATIBLE_SERVICES_HANDLER enable
    $SCRIPT_SETUP_SERVICES
    $TMPFS_CACHING_SERVICES_SETUP
    $SCRIPT_TERMINAL_COMMANDS_SETUP

    #HAS TO BE APPLIED HERE SO IT'S APPLIED ON REBOOT
    if [[ $OPTIMIZATION_BOOTLOADER_ENABLED == "enabled" ]]; then
        #$BOOTLOADER_OPTIMIZATIONS
        echo ""
    fi

	ask_system_reboot

}

ask_system_reboot(){
    while true; do
        read -rp "Changes applied, a reboot is required to apply them, reboot now? (Y/N): " answer
        case "$answer" in
            [Yy])
                reboot
                break
                ;;
            [Nn])
                echo "Changes will be applied on next reboot"
                break
                ;;
            *)
                echo ""
                ;;
        esac
    done
}

script_main_menu(){
    script_clear_screen
    echo "$SCRIPT_MENU_TITLE_BARS"
    echo "$SCRIPT_NAME"
    echo "$SCRIPT_MENU_TITLE_BARS"

    echo ""
    echo "Available Options:"
    PS3='Choose an option: '
    options=("Install" "Uninstall" "Change_Profile" "Profile_Settings" "Other_Utilties" "Quit")
    select opt in "${options[@]}"
    do
        case $opt in
            "Install")
                if [[ -e $SCRIPT_INSTALL_DIR || -e $SCRIPT_L_OP_SERVICE || -e $SCRIPT_L_OP_USER_SERVICE ]]; then
                    echo "L_OP ALREADY INSTALLED, UNINSTALL FIRST BEFORE REINSTALLING"
                else
                    script_clear_screen
                    INSTALLING_SCRIPT="true"
                    echo "$SCRIPT_MENU_TITLE_BARS"
                    echo "$SCRIPT_NAME: PROFILE SELECTION"
                    echo "$SCRIPT_MENU_TITLE_BARS"
                    INSTALL_SCRIPT="true"
                    install_script
                fi
                break
                ;;
            "Uninstall")
                if [[ -e $SCRIPT_INSTALL_DIR || -e $SCRIPT_L_OP_SERVICE || -e $SCRIPT_L_OP_USER_SERVICE ]]; then
                    script_clear_screen
                    echo "$SCRIPT_MENU_TITLE_BARS"
                    echo "$SCRIPT_NAME: UNINSTALLING"
                    echo "$SCRIPT_MENU_TITLE_BARS"
				    uninstall_script
                    echo "L_OP UNINSTALLED"
                else
                    echo "L_OP NOT INSTALLED"
                    return 0
                fi
				break
                ;;
            "Change_Profile")
                if [[ -e $SCRIPT_INSTALL_DIR && -e $SCRIPT_L_OP_SERVICE && -e $SCRIPT_L_OP_USER_SERVICE ]]; then
                    cd $SCRIPT_INSTALL_DIR
                    source ./utility_scripts/script_directories.sh
                    source $SAVED_OPTIMIZATION_GOALS
                    script_clear_screen
                    echo "$SCRIPT_MENU_TITLE_BARS"
                    echo "$SCRIPT_NAME: CHANGE PROFILE"
                    echo "$SCRIPT_MENU_TITLE_BARS"
                    INSTALL_SCRIPT="true"
                    profile_selection_ui
                    if [[ $OPTIMIZATION_BOOTLOADER_ENABLED == "enabled" && BASIC_INSTALL_SCRIPT="true" ]]; then
                        #$BOOTLOADER_REMOVE_OPTIMIZATIONS
                        echo ""
                    fi
                    profile_save_optimization_goals
                    ask_system_reboot
                else
                    echo "L_OP NOT INSTALLED, CANNOT CHANGE PROFILE, PLEASE INSTALL FIRST"
                    return 0
                fi
                break
                ;;
            "Profile_Settings")
                cd $SCRIPT_INSTALL_DIR
                source ./utility_scripts/script_directories.sh
                source $SAVED_OPTIMIZATION_GOALS
                script_clear_screen
                if [[ -e $SCRIPT_INSTALL_DIR && -e $SCRIPT_L_OP_SERVICE && -e $SCRIPT_L_OP_USER_SERVICE ]]; then
                    script_profile_settings
                    profile_save_optimization_goals
                    ask_system_reboot
                else
                    echo "L_OP NOT INSTALLED, CANNOT CHANGE PROFILE SETTINGS, PLEASE INSTALL FIRST"
                    return 0
                fi
                break
                ;;
            "Other_Utilties")
                script_clear_screen
                echo "$SCRIPT_MENU_TITLE_BARS"
                echo "$SCRIPT_NAME: UTILITY SELECTION"
                echo "$SCRIPT_MENU_TITLE_BARS"
                SCRIPT_UTILITIES_SETUP="true"
                profile_selection_ui
                break
                ;;
            "Quit")
                break
                ;;
            *) echo "invalid option $REPLY";;
        esac
    done

}

script_profile_settings(){
    script_clear_screen
    echo "$SCRIPT_MENU_TITLE_BARS"
    echo "$SCRIPT_NAME SETTINGS"
    echo ""
    echo "Current Settings:"
    echo "$SCRIPT_MENU_TITLE_BARS"
    echo "SCAN_HARDWARE_ON_BOOT : $SYSTEM_PORTABLE_INSTALL"
    echo "If enabled, hardware will be scanned again before applying optimizations."
    echo "$SCRIPT_MENU_TITLE_BARS"
    echo "CPU_MULTITHREADING : $CPU_MULTITHREADING_SETTING"
    echo "If enabled/disabled, will set hyperthreading on/off. Disabling can help lower temperatures and improve performance on some workloads."
    echo "NOTE: Even if enabled, the hardware needs to have support for multithreading, otherwise this will do nothing."
    echo "$SCRIPT_MENU_TITLE_BARS"
    echo "CPU_COOLING: $CPU_COOLING_OPTIMIZATION"
    echo "If disabled, might improve CPU performance, at the cost of higher temperatures."
    echo "NOTE: If CPU_COOLING is disabled, ADDITIONAL_CPU_COOLING and EXTREME_CPU_COOLING cannot be enabled."
    echo "$SCRIPT_MENU_TITLE_BARS"
    echo "GPU_COOLING: $GPU_COOLING_OPTIMIZATION"
    echo "If disabled, might improve GPU performance, at the cost of higher temperatures."
    echo "$SCRIPT_MENU_TITLE_BARS"
    echo "ADDITIONAL_CPU_COOLING: $ADDITIONAL_CPU_COOLING"
    echo "EXTREME_CPU_COOLING: $EXTREME_CPU_COOLING"
    echo "If ADDITIONAL_CPU_COOLING/EXTREME_CPU_COOLING is enabled, will lower CPU performance, but will lower CPU temperature."
    echo "$SCRIPT_MENU_TITLE_BARS"
    echo "ADDITIONAL_GPU_COOLING: $ADDITIONAL_GPU_COOLING"
    echo "EXTREME_GPU_COOLING: $EXTREME_GPU_COOLING"
    echo "If ADDITIONAL_GPU_COOLING/EXTREME_GPU_COOLING is enabled, will lower GPU performance, but will lower GPU temperature."
    echo "$SCRIPT_MENU_TITLE_BARS"
    echo "TMPFS_CACHING: $OPTIMIZATION_TMPFS_CACHING_ENABLED"
    echo "If enabled, will increase storage lifespan and performance, at the cost of higher RAM usage."
    echo "$SCRIPT_MENU_TITLE_BARS"
    echo "COMPATIBILITY_MODE: $COMPATIBILITY_MODE"
    echo "If enabled, hardware optimizations will be applied later on during the boot process, this helps on some systems where firmware might interfiere when applying the optimizations."
    echo "This should only be used if you get wierd behaviour on your system after intallation. (Ex. CPU locked at min freq.)"
    echo "NOTE: Some optimizations might not be able to be applied this way."
    echo "$SCRIPT_MENU_TITLE_BARS"
    echo "ACTIVE_OPTIMIZATIONS: $ACTIVE_OPTIMIZATIONS"
    echo "TARGET_CPU_TEMP: $TARGET_CPU_TEMP"
    echo "CRITICAL_CPU_TEMP: $CRITICAL_CPU_TEMP"
    echo "NOTE: Temperature must be in Celcius."
    echo "$SCRIPT_MENU_TITLE_BARS"
    echo ""
    echo "Available options to toggle:"
    PS3='Choose an option: '
    options=("SCAN_HARDWARE_ON_BOOT" "CPU_MULTITHREADING" "CPU_COOLING" "GPU_COOLING" "ADDITIONAL_CPU_COOLING" "EXTREME_CPU_COOLING" "ADDITIONAL_GPU_COOLING" "EXTREME_GPU_COOLING" "TMPFS_CACHING" "COMPATIBILITY_MODE" "ACTIVE_OPTIMIZATIONS" "TARGET_CPU_TEMP" "CRITICAL_CPU_TEMP" "Quit")
    select opt in "${options[@]}"
    do
        case $opt in
            "SCAN_HARDWARE_ON_BOOT")
                if [[ $SYSTEM_PORTABLE_INSTALL == "true" ]]; then
                    SYSTEM_PORTABLE_INSTALL="false"
                else
                    SYSTEM_PORTABLE_INSTALL="true"
                fi
                script_profile_settings
                break
                ;;
            "CPU_MULTITHREADING")
                if [[ $CPU_MULTITHREADING_SETTING == "enabled" ]]; then
                    CPU_MULTITHREADING_SETTING="disabled"
                else
                    CPU_MULTITHREADING_SETTING="enabled"
                fi
                script_profile_settings
                break
                ;;
            "CPU_COOLING")
                if [[ $CPU_COOLING_OPTIMIZATION == "enabled" ]]; then
                    CPU_COOLING_OPTIMIZATION="disabled"
                    ADDITIONAL_CPU_COOLING="disabled"
                else
                    CPU_COOLING_OPTIMIZATION="enabled"
                fi
                script_profile_settings
                break
                ;;
            "GPU_COOLING")
                if [[ $GPU_COOLING_OPTIMIZATION == "enabled" ]]; then
                    GPU_COOLING_OPTIMIZATION="disabled"
                    ADDITIONAL_GPU_COOLING="disabled"
                else
                    GPU_COOLING_OPTIMIZATION="enabled"
                fi
                script_profile_settings
				break
                ;;
            "ADDITIONAL_CPU_COOLING")
                if [[ $ADDITIONAL_CPU_COOLING == "enabled" ]]; then
                    ADDITIONAL_CPU_COOLING="disabled"
                else
                    if [[ $CPU_COOLING_OPTIMIZATION == "enabled" ]]; then
                        while true; do
                            read -rp "WARNING: Enabling this will significantly reduce CPU performance, proceed? (y/n): " answer
                            case "$answer" in
                                [Yy])
                                    ADDITIONAL_CPU_COOLING="enabled"
                                    EXTREME_CPU_COOLING="disabled"
                                    break
                                    ;;
                                [Nn])
                                    ADDITIONAL_CPU_COOLING="disabled"
                                    break
                                    ;;
                                *)
                                    echo ""
                                    ;;
                            esac
                        done
                    else
                        echo "CPU Cooling Optimizations must be enabled to enable this setting"
                    fi
                fi
                script_profile_settings
                break
                ;;
            "EXTREME_CPU_COOLING")
                if [[ $EXTREME_CPU_COOLING == "enabled" ]]; then
                    EXTREME_CPU_COOLING="disabled"
                else
                    if [[ $CPU_COOLING_OPTIMIZATION == "enabled" ]]; then
                        while true; do
                            read -rp "WARNING: Enabling this WILL LOWER CPU PERFORMANCE A LOT, proceed? (y/n): " answer
                            case "$answer" in
                                [Yy])
                                    EXTREME_CPU_COOLING="enabled"
                                    ADDITIONAL_CPU_COOLING="disabled"
                                    break
                                    ;;
                                [Nn])
                                    EXTREME_CPU_COOLING="disabled"
                                    break
                                    ;;
                                *)
                                    echo ""
                                    ;;
                            esac
                        done
                    else
                        echo "CPU Cooling Optimizations must be enabled to enable this setting"
                    fi
                fi
                script_profile_settings
                break
                ;;
            "ADDITIONAL_GPU_COOLING")
                if [[ $ADDITIONAL_GPU_COOLING == "enabled" ]]; then
                    ADDITIONAL_GPU_COOLING="disabled"
                else
                    if [[ $GPU_COOLING_OPTIMIZATION == "enabled" ]]; then
                        while true; do
                            read -rp "WARNING: Enabling this will significantly reduce GPU performance, proceed? (y/n): " answer
                            case "$answer" in
                                [Yy])
                                    ADDITIONAL_GPU_COOLING="enabled"
                                    EXTREME_GPU_COOLING="disabled"
                                    break
                                    ;;
                                [Nn])
                                    ADDITIONAL_GPU_COOLING="disabled"
                                    break
                                    ;;
                                *)
                                    echo ""
                                    ;;
                            esac
                        done
                    else
                        echo "GPU Cooling Optimizations must be enabled to enable this setting"
                    fi
                fi
                script_profile_settings
				break
                ;;
            "EXTREME_GPU_COOLING")
                if [[ $ADDITIONAL_GPU_COOLING == "enabled" ]]; then
                    EXTREME_GPU_COOLING="disabled"
                else
                    if [[ $GPU_COOLING_OPTIMIZATION == "enabled" ]]; then
                        while true; do
                            read -rp "WARNING: Enabling this WILL LOWER GPU PERFORMANCE A LOT, proceed? (y/n): " answer
                            case "$answer" in
                                [Yy])
                                    EXTREME_GPU_COOLING="enabled"
                                    ADDITIONAL_GPU_COOLING="disabled"
                                    break
                                    ;;
                                [Nn])
                                    EXTREME_GPU_COOLING="disabled"
                                    break
                                    ;;
                                *)
                                    echo ""
                                    ;;
                            esac
                        done
                    else
                        echo "GPU Cooling Optimizations must be enabled to enable this setting"
                    fi
                fi
                script_profile_settings
				break
                ;;
            "TMPFS_CACHING")
                if [[ $OPTIMIZATION_TMPFS_CACHING_ENABLED == "enabled" ]]; then
                    OPTIMIZATION_TMPFS_CACHING_ENABLED="disabled"
                else
                    OPTIMIZATION_TMPFS_CACHING_ENABLED="enabled"
                fi
                script_profile_settings
				break
                ;;
            "COMPATIBILITY_MODE")
                if [[ $COMPATIBILITY_MODE == "enabled" ]]; then
                    COMPATIBILITY_MODE="disabled"
                else
                    COMPATIBILITY_MODE="enabled"
                fi
                script_profile_settings
				break
                ;;
            "ACTIVE_OPTIMIZATIONS")
                if [[ $ACTIVE_OPTIMIZATIONS == "enabled" ]]; then
                    ACTIVE_OPTIMIZATIONS="disabled"
                else
                    ACTIVE_OPTIMIZATIONS="enabled"
                fi
                script_profile_settings
				break
                ;;
            "TARGET_CPU_TEMP")
                read -rp "Enter the new target CPU temperature value (in Celcius): " NEW_TEMP
                TARGET_CPU_TEMP=$NEW_TEMP
                script_profile_settings
				break
                ;;
            "CRITICAL_CPU_TEMP")
                read -rp "Enter the new critical CPU temperature value (in Celcius): " NEW_TEMP
                CRITICAL_CPU_TEMP=$NEW_TEMP
                script_profile_settings
				break
                ;;
            "Quit")
                break
                ;;
            *) echo "invalid option $REPLY";;
        esac
    done
}

script_tmpfs_save_data_setup(){
    TMFS_ARGUMENTS="mode=1777,noatime,x-gvfs-hide,x-gdu-hide"

    mkdir -p "$SCRIPT_SAVED_DATA"

    if [ -e "$SCRIPT_SAVED_DATA" ]; then
        mount -t tmpfs -o "$TMFS_ARGUMENTS" tmpfs "$SCRIPT_SAVED_DATA"
    fi
}

script_tmpfs_storage_dir_setup(){
    TMFS_ARGUMENTS="mode=1777,noatime,x-gvfs-hide,x-gdu-hide"

    if [ -e "$SAVED_STORAGE_DATA_FOLDER" ]; then
        mount -t tmpfs -o "$TMFS_ARGUMENTS" tmpfs "$SAVED_STORAGE_DATA_FOLDER"
    fi
}

#MAIN LOGIC STARTS HERE:

if [[ "$@" == "apply_optimizations" ]]; then

    #############################################################################
    #IMPORTANT: SCRIPT DIRS SETUP (OPTIMIZATIONS - MAIN/TMFPS SCRIPT ONLY)
    source ./utility_scripts/script_directories.sh
    source $SAVED_OPTIMIZATION_GOALS
    #############################################################################

    if [[ $SYSTEM_PORTABLE_INSTALL == "true" ]]; then
        #SAVE DATA ON TMPFS TO REDUCE DISK WRITES
        script_tmpfs_save_data_setup

        #REGENERATE ANALYSIS DATA
        script_system_software_analysis
        script_system_hardware_analysis

        if [[ $OPTIMIZATION_BOOTLOADER_ENABLED == "enabled" ]]; then
            #source $SAVED_CPU_DATA
            #source $SAVED_RAM_DATA
            #source $SAVED_SWAP_STORAGE_DATA
            echo ""
            #IF BOOTLOADER ARGS NEED TO BE UPDATED, REBOOT COMPUTER ONCE (IT'S ONLY NEEDED FOR PORTABLE INSTALLS)
            if [[ "$SCANNED_CPU_CLASSIFICATION" != "$CPU_CLASS" || "$SCANNED_RAM_CLASSIFICATION" != "$RAM_CLASS" || "$SCANNED_SYSTEM_SWAP_PARTITION_DETECTED" != "$SYSTEM_SWAP_PARTITION_DETECTED" ]]; then
                #$BOOTLOADER_OPTIMIZATIONS
                echo ""
                #UPDATE OPTIMIZATION GOALS FILE WITH THE NEWLY SCANNED HARDWARE, OR ELSE IT WILL TRIGGER A REBOOT LOOP
                #profile_save_optimization_goals
                #reboot
            fi
	    fi
    else
        script_tmpfs_storage_dir_setup
    fi

    if [[ $COMPATIBILITY_MODE == "disabled" ]]; then
        script_system_hardware_optimizations &
        script_system_software_optimizations &
        wait
    fi

elif [[ "$@" == "apply_user_optimizations" ]]; then

    #############################################################################
    #IMPORTANT: SCRIPT DIRS SETUP (OPTIMIZATIONS - MAIN/TMFPS SCRIPT ONLY)
    source ./utility_scripts/script_directories.sh
    source $SAVED_OPTIMIZATION_GOALS
    #############################################################################

    #if [[ $SYSTEM_PORTABLE_INSTALL == "true" ]]; then
        #REGENERATE ANALYSIS DATA
        #script_system_user_software_analysis
    #fi

    if [[ $COMPATIBILITY_MODE == "enabled" ]]; then
        script_system_hardware_optimizations &
        script_system_software_optimizations &
        wait
    fi
    
    script_system_user_software_optimizations

    while [[ $ACTIVE_OPTIMIZATIONS == "enabled" ]]; do
        #VARIABLE INITIALIZATION
        CPU_TEMP=0
        CURRENT_CPU_TEMP_CLASS=""
        TARGET_CPU_TEMP_CLASS=""
        CPU_TEMP_CLASS_DIFF=0

        CURRENT_RAM_PRESSURE=0
        RAM_PRESSURE_DIFF=0
        
        if [[ $SYSTEM_VM == "false" ]]; then
            if [[ $ACTIVE_CPU_OPTIMIZATION_ENABLED == "enabled" ]]; then
                CPU_TEMP=$($SCRIPT_HARDWARE_MODIFIERS "find_cpu_temp")
                CURRENT_CPU_TEMP_CLASS=$($SCRIPT_HARDWARE_MODIFIERS "find_current_cpu_temp_class" $CPU_TEMP)
                TARGET_CPU_TEMP_CLASS=$($SCRIPT_HARDWARE_MODIFIERS "find_target_cpu_temp_class")

                if [[ $TARGET_CPU_TEMP_CLASS == "critical" ]]; then
                    TARGET_CPU_TEMP=$($SCRIPT_HARDWARE_MODIFIERS "fix_target_cpu_temp")
                    TARGET_CPU_TEMP_CLASS=$($SCRIPT_HARDWARE_MODIFIERS "fix_target_cpu_temp_class" $TARGET_CPU_TEMP)
                fi

                CPU_TEMP_CLASS_DIFF=$($SCRIPT_HARDWARE_MODIFIERS "set_cpu_temp_class_modifier" $CURRENT_CPU_TEMP_CLASS $TARGET_CPU_TEMP_CLASS)
            fi
        fi

        if [[ $ACTIVE_RAM_OPTIMIZATION_ENABLED == "enabled" ]]; then
            CURRENT_RAM_PRESSURE=$($SCRIPT_HARDWARE_MODIFIERS "detect_current_ram_pressure")
            RAM_PRESSURE_DIFF=$($SCRIPT_HARDWARE_MODIFIERS "set_ram_pressure_modifier" $CURRENT_RAM_PRESSURE $TARGET_RAM_PRESSURE)

            $ACTIVE_RAM_OPTIMIZATIONS $CURRENT_RAM_PRESSURE $RAM_PRESSURE_DIFF $CPU_TEMP_CLASS_DIFF &
        fi

        if [[ $SYSTEM_VM == "false" ]]; then
            if [[ $ACTIVE_CPU_OPTIMIZATION_ENABLED == "enabled" ]]; then
                $ACTIVE_CPU_OPTIMIZATIONS $CPU_TEMP $CURRENT_CPU_TEMP_CLASS $TARGET_CPU_TEMP_CLASS $CPU_TEMP_CLASS_DIFF $RAM_PRESSURE_DIFF &
            fi
            if [[ $ACTIVE_STORAGE_OPTIMIZATION_ENABLED == "enabled" ]]; then
                $ACTIVE_STORAGE_OPTIMIZATIONS &
            fi
        fi
        wait

        if [[ $CPU_CLASS == "verylow" ]]; then
            sleep 5
        elif [[ $CPU_CLASS == "low" ]]; then
            sleep 4
        elif [[ $CPU_CLASS == "mid" ]]; then
            sleep 2
        else
            sleep 1
        fi
    done

elif [[ "$@" == "apply_active_optimizations" ]]; then

    ##################################################################
    #IMPORTANT: SCRIPT DIRS SETUP
    source ./utility_scripts/script_directories.sh
    source $SAVED_OPTIMIZATION_GOALS
    source $SAVED_CPU_DATA
    source $SAVED_OS_DATA
    ##################################################################

    if [[ $ACTIVE_OPTIMIZATIONS == "enabled" ]]; then
        #VARIABLE INITIALIZATION
        CPU_TEMP=0
        CURRENT_CPU_TEMP_CLASS=""
        TARGET_CPU_TEMP_CLASS=""
        CPU_TEMP_CLASS_DIFF=0

        CURRENT_RAM_PRESSURE=0
        RAM_PRESSURE_DIFF=0
        
        if [[ $SYSTEM_VM == "false" ]]; then
            if [[ $ACTIVE_CPU_OPTIMIZATION_ENABLED == "enabled" ]]; then
                CPU_TEMP=$($SCRIPT_HARDWARE_MODIFIERS "find_cpu_temp")
                CURRENT_CPU_TEMP_CLASS=$($SCRIPT_HARDWARE_MODIFIERS "find_current_cpu_temp_class" $CPU_TEMP)
                TARGET_CPU_TEMP_CLASS=$($SCRIPT_HARDWARE_MODIFIERS "find_target_cpu_temp_class")

                if [[ $TARGET_CPU_TEMP_CLASS == "critical" ]]; then
                    TARGET_CPU_TEMP=$($SCRIPT_HARDWARE_MODIFIERS "fix_target_cpu_temp")
                    TARGET_CPU_TEMP_CLASS=$($SCRIPT_HARDWARE_MODIFIERS "fix_target_cpu_temp_class" $TARGET_CPU_TEMP)
                fi

                CPU_TEMP_CLASS_DIFF=$($SCRIPT_HARDWARE_MODIFIERS "set_cpu_temp_class_modifier" $CURRENT_CPU_TEMP_CLASS $TARGET_CPU_TEMP_CLASS)
            fi
        fi

        if [[ $ACTIVE_RAM_OPTIMIZATION_ENABLED == "enabled" ]]; then
            CURRENT_RAM_PRESSURE=$($SCRIPT_HARDWARE_MODIFIERS "detect_current_ram_pressure")
            RAM_PRESSURE_DIFF=$($SCRIPT_HARDWARE_MODIFIERS "set_ram_pressure_modifier" $CURRENT_RAM_PRESSURE $TARGET_RAM_PRESSURE)

            $ACTIVE_RAM_OPTIMIZATIONS $CURRENT_RAM_PRESSURE $RAM_PRESSURE_DIFF $CPU_TEMP_CLASS_DIFF &
        fi

        if [[ $SYSTEM_VM == "false" ]]; then
            if [[ $ACTIVE_CPU_OPTIMIZATION_ENABLED == "enabled" ]]; then
                $ACTIVE_CPU_OPTIMIZATIONS $CPU_TEMP $CURRENT_CPU_TEMP_CLASS $TARGET_CPU_TEMP_CLASS $CPU_TEMP_CLASS_DIFF $RAM_PRESSURE_DIFF &
            fi
            if [[ $ACTIVE_STORAGE_OPTIMIZATION_ENABLED == "enabled" ]]; then
                $ACTIVE_STORAGE_OPTIMIZATIONS &
            fi
        fi
        wait

        if [[ $CPU_CLASS == "verylow" ]]; then
            sleep 3
        elif [[ $CPU_CLASS == "low" ]]; then
            sleep 2
        else
            sleep 1
        fi

    else
        sleep 100000
    fi
    #+1 second from systemd service

else

    ##################################################################
    #IMPORTANT: SCRIPT DIRS SETUP
    source ./utility_scripts/script_directories.sh
    ##################################################################

    script_check_folder_name
    script_check_install_dir
    chmod -R +x "$SCRIPT_MAIN_FOLDER"

    if [[ -e $SCRIPT_MAIN_FOLDER ]]; then
        SCRIPT_BEING_INSTALLED="false"
    else
        SCRIPT_BEING_INSTALLED="true"
        #RELOAD SCRIPT DIRECTORIES
        ./utility_scripts/script_directories.sh
    fi

    #SCRIPT MAIN ACTION
    script_main_menu

fi

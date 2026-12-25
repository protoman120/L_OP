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

tmpfs_cache_dir()(

    SYSTEM_DIR="$1"
    TMPFS_FOLDER_DIR="$2"

    if [ -e "$SYSTEM_DIR" ]; then
        TMPFS_DIR="${TMPFS_FOLDER_DIR}${SYSTEM_DIR}"

        mkdir -p "$TMPFS_DIR"

        #mount -t tmpfs -o "$TMFS_ARGUMENTS" tmpfs "$TMPFS_DIR"
        mount --bind "$TMPFS_DIR" "$SYSTEM_DIR"
    fi

)

mount_tmpfs_cache_dir()(
    SYSTEM_DIR="$1"
    tmpfs_cache_dir "$SYSTEM_DIR" "$MAIN_TMPFS_CACHE_DIR"
    mount -o remount,bind,x-gvfs-hide "$SYSTEM_DIR"
)

add_tmpfs_system_caches(){

    SYSTEM_CACHE_DIRS+=(
        "/tmp"
        "/dev/shm"
        "/var/log"
        #CACHING "/var/cache" BREAKS LINUX MINT'S UPDATE MANAGER, MAYBE OTHERS TOO
        #"/var/cache"
        "/var/lib/systemd/coredump"
        "/var/crash"
        
        "/home/$SYSTEM_USER/.cache"
    )

    for SYSTEM_CACHE_DIR in "${SYSTEM_CACHE_DIRS[@]}"; do
        mount_tmpfs_cache_dir $SYSTEM_CACHE_DIR &
    done
    wait
}

add_tmpfs_extra_system_caches(){

    OTHER_CACHE_DIRS+=(
        "/var/cache/debconf"
        "/var/cache/ldconfig"
        "/var/cache/man"
        "/var/cache/fwupd"
        "/var/cache/PackageKit"
        "/var/lib/snapd/cache"
        "/var/cache/debconf"

        "/home/$SYSTEM_USER/.config/*/cache"
        "/home/$SYSTEM_USER/.config/*/cache*"
        "/home/$SYSTEM_USER/.config/*/*cache"
        "/home/$SYSTEM_USER/.config/*/*cache*"
        "/home/$SYSTEM_USER/.config/*/Cache"
        "/home/$SYSTEM_USER/.config/*/Cache*"
        "/home/$SYSTEM_USER/.config/*/*Cache"
        "/home/$SYSTEM_USER/.config/*/*Cache*"
    )

    for OTHER_CACHE_DIR in "${OTHER_CACHE_DIRS[@]}"; do
        #NOTE: DO NOT USE "$OTHER_CACHES" WITH "" AS THE /*/ WILL NOT BE REPLACED BY THE DIFFERENT FOLDER NAMES AND THUS NOT WORK
        mount_tmpfs_cache_dir $OTHER_CACHE_DIR &
    done
    wait
}

add_tmpfs_flatpak_caches(){

    for FLATPAK_CACHE_DIR in "/home/$SYSTEM_USER/.var/app/*/cache"; do
        #NOTE: DO NOT USE "$FLATPAK_CACHE_DIR" WITH "" AS THE /*/ WILL NOT BE REPLACED BY THE DIFFERENT FOLDER NAMES AND THUS NOT WORK
        mount_tmpfs_cache_dir $FLATPAK_CACHE_DIR &
    done
    wait
}

add_tmpfs_gaming_caches(){

    HEROIC_CACHE_DIRS=(
        "/home/$SYSTEM_USER/.config/heroic/GPUCache"
        "/home/$SYSTEM_USER/.config/heroic/Cache"
        "/home/$SYSTEM_USER/Games/Heroic/Prefixes/*/shadercache"
    )

    for HEROIC_SHADERCACHE_DIR in "${HEROIC_CACHE_DIRS[@]}"; do
        mount_tmpfs_cache_dir $HEROIC_SHADERCACHE_DIR &
    done

    STEAM_CACHE_DIRS=(
        "/home/$SYSTEM_USER/.local/share/Steam/steamapps/shadercache"
        "/home/$SYSTEM_USER/.steam/steam/appcache"
        "/home/$SYSTEM_USER/.steam/debian-installation/steamapps/shadercache"
        "/home/$SYSTEM_USER/.steam/debian-installation/appcache"
        "/mnt/*/SteamLibrary/steamapps/shadercache"
    )

    for STEAM_CACHE_DIR in "${STEAM_CACHE_DIRS[@]}"; do
        mount_tmpfs_cache_dir $STEAM_CACHE_DIR &
    done

    PRISM_LAUNCHER_MINECRAFT_CACHE_DIRS=(
        "/home/$SYSTEM_USER/.var/app/org.prismlauncher.PrismLauncher/data/PrismLauncher/instances/*/minecraft/cache"
        "/home/$SYSTEM_USER/.var/app/org.prismlauncher.PrismLauncher/data/PrismLauncher/instances/*/minecraft/tmp"
        "/home/$SYSTEM_USER/.var/app/org.prismlauncher.PrismLauncher/data/PrismLauncher/instances/*/minecraft/cache"
        "/home/$SYSTEM_USER/.var/app/org.prismlauncher.PrismLauncher/data/PrismLauncher/instances/*/minecraft/.cache"
        "/home/$SYSTEM_USER/.var/app/org.prismlauncher.PrismLauncher/data/PrismLauncher/instances/*/minecraft/*/.cache"
        "/home/$SYSTEM_USER/.var/app/org.prismlauncher.PrismLauncher/data/PrismLauncher/instances/*/minecraft/config/*/cache"
        "/home/$SYSTEM_USER/.var/app/org.prismlauncher.PrismLauncher/data/PrismLauncher/instances/*/minecraft/config/*/.cache"
    )

    for PRISM_LAUNCHER_MINECRAFT_CACHE_DIR in "${PRISM_LAUNCHER_MINECRAFT_CACHE_DIRS[@]}"; do
        #NOTE: DO NOT USE "$PRISM_LAUNCHER_MINECRAFT_CACHE_DIR" WITH "" AS THE /*/ WILL NOT BE REPLACED BY THE DIFFERENT FOLDER NAMES AND THUS NOT WORK
        mount_tmpfs_cache_dir $PRISM_LAUNCHER_MINECRAFT_CACHE_DIR &
    done
    wait
}

add_tmpfs_server_caches(){
    PUFFERPANEL_MINECRAFT_SERVER_CACHE_DIRS=(
        "/var/lib/pufferpanel/cache"

        #IF USED, SERVERS CANNOT BE RESTARTED UNLESS A FULL SYSTEM REBOOT IS DONE
        #"/var/lib/pufferpanel/servers/*/logs"
        #"/var/lib/pufferpanel/servers/*/tmp"
        #"/var/lib/pufferpanel/servers/*/cache"
        #"/var/lib/pufferpanel/servers/*/.cache"
        #"/var/lib/pufferpanel/servers/*/*/.cache"
        #"/var/lib/pufferpanel/servers/*/config/*/cache"
        #"/var/lib/pufferpanel/servers/*/config/*/.cache"
    )

    for PUFFERPANEL_MINECRAFT_CACHE_DIR in "${PUFFERPANEL_MINECRAFT_SERVER_CACHE_DIRS[@]}"; do
        #NOTE: DO NOT USE "$PUFFERPANEL_MINECRAFT_CACHE_DIR" WITH "" AS THE /*/ WILL NOT BE REPLACED BY THE DIFFERENT FOLDER NAMES AND THUS NOT WORK
        mount_tmpfs_cache_dir $PUFFERPANEL_MINECRAFT_CACHE_DIR &
    done
    wait
}

dirs_to_tmpfs(){

    if [[ "$TMPFS_SYSTEM_CACHES_ENABLED" == "true" ]]; then
        add_tmpfs_system_caches &
    fi

    if [[ "$TMPFS_EXTRA_SYSTEM_CACHES_ENABLED" == "true" ]]; then
        add_tmpfs_extra_system_caches &
    fi

    if [[ "$TMPFS_FLATPAK_CACHES_ENABLED" == "true" ]]; then
        add_tmpfs_flatpak_caches &
    fi

    if [[ "$TMPFS_GAMING_CACHES_ENABLED" == "true" ]]; then
        add_tmpfs_gaming_caches &
    fi

    if [[ "$TMPFS_SERVER_CACHES_ENABLED" == "true" ]]; then
        add_tmpfs_server_caches &
    fi
    wait
}


if [[ "$OPTIMIZATION_TMPFS_CACHING_ENABLED" == "enabled" ]]; then

    TMFS_ARGUMENTS="mode=1777,noatime,x-gvfs-hide,x-gdu-hide"

    MAIN_TMPFS_CACHE_DIR="${SCRIPT_TMPFS_DATA}/TMPFS_CACHED_DATA"

    mkdir -p "$MAIN_TMPFS_CACHE_DIR"

    if [ -e "$MAIN_TMPFS_CACHE_DIR" ]; then
            mount -t tmpfs -o "$TMFS_ARGUMENTS" tmpfs "$MAIN_TMPFS_CACHE_DIR"
    fi

    #VARIABLE INITIALIZATION:
    TMPFS_SYSTEM_CACHES_ENABLED="false"
    TMPFS_EXTRA_SYSTEM_CACHES_ENABLED="false"
    TMPFS_FLATPAK_CACHES_ENABLED="false"
    TMPFS_GAMING_CACHES_ENABLED="false"
    TMPFS_SERVER_CACHES_ENABLED="false"

    if [[ $RAM_CLASS == "verylow" ]]; then

        TMPFS_SYSTEM_CACHES_ENABLED="false"
        TMPFS_EXTRA_SYSTEM_CACHES_ENABLED="false"
        TMPFS_FLATPAK_CACHES_ENABLED="false"
        TMPFS_GAMING_CACHES_ENABLED="false"
        TMPFS_SERVER_CACHES_ENABLED="false"

    elif [[ $RAM_CLASS == "low" || $RAM_CLASS == "mid" ]]; then

        if [[ $CPU_CLASS == "verylow" ]]; then
            TMPFS_SYSTEM_CACHES_ENABLED="false"
        else
            TMPFS_SYSTEM_CACHES_ENABLED="true"
        fi

        TMPFS_EXTRA_SYSTEM_CACHES_ENABLED="false"
        TMPFS_FLATPAK_CACHES_ENABLED="false"
        TMPFS_GAMING_CACHES_ENABLED="false"
        TMPFS_SERVER_CACHES_ENABLED="false"

    elif [[ $RAM_CLASS == "high" || $RAM_CLASS == "veryhigh" ]]; then
        if [[ "$STORAGE_ROOT_DEVICE_TYPE" == "hdd" || "$STORAGE_ROOT_DEVICE_TYPE" == "usb" ]]; then
            
            if [[ $CPU_CLASS == "verylow" ]]; then
                TMPFS_SYSTEM_CACHES_ENABLED="false"
                TMPFS_EXTRA_SYSTEM_CACHES_ENABLED="false"
            else
                TMPFS_SYSTEM_CACHES_ENABLED="true"
                TMPFS_EXTRA_SYSTEM_CACHES_ENABLED="true"
            fi

            if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
                TMPFS_FLATPAK_CACHES_ENABLED="false"
            else
                TMPFS_FLATPAK_CACHES_ENABLED="true"
            fi

            if [[ $CPU_CLASS == "high" ]]; then
                TMPFS_GAMING_CACHES_ENABLED="false"
            else
                TMPFS_GAMING_CACHES_ENABLED="true"
            fi

            if [[ $OPTIMIZATION_PROFILE_USECASE == "server" ]]; then
                if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
                    TMPFS_SERVER_CACHES_ENABLED="false"
                else
                    TMPFS_SERVER_CACHES_ENABLED="true"
                fi
            else
                TMPFS_SERVER_CACHES_ENABLED="false"
            fi

        else

            if [[ $CPU_CLASS == "verylow" ]]; then
                TMPFS_SYSTEM_CACHES_ENABLED="false"
                TMPFS_EXTRA_SYSTEM_CACHES_ENABLED="false"
            else
                TMPFS_SYSTEM_CACHES_ENABLED="true"
                TMPFS_EXTRA_SYSTEM_CACHES_ENABLED="true"
            fi

            if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
                TMPFS_FLATPAK_CACHES_ENABLED="false"
            else
                TMPFS_FLATPAK_CACHES_ENABLED="true"
            fi

            TMPFS_GAMING_CACHES_ENABLED="false"

            if [[ $OPTIMIZATION_PROFILE_USECASE == "server" ]]; then
                if [[ $CPU_CLASS == "verylow" || $CPU_CLASS == "low" ]]; then
                    TMPFS_SERVER_CACHES_ENABLED="false"
                else
                    TMPFS_SERVER_CACHES_ENABLED="true"
                fi
            else
                TMPFS_SERVER_CACHES_ENABLED="false"
            fi
        fi
    fi

    dirs_to_tmpfs
    chmod -R 1777 "$MAIN_TMPFS_CACHE_DIR"
    
fi
#!/bin/bash

disable_zramswap_service(){
    if systemctl cat zramswap.service &>/dev/null; then
        systemctl disable zramswap.service
        systemctl mask zramswap.service
    fi
}

enable_zramswap_service(){
    if systemctl cat zramswap.service &>/dev/null; then
        systemctl unmask zramswap.service
        systemctl enable zramswap.service
    fi
}

disable_power_profiles_daemon_service(){
    if systemctl cat power-profiles-daemon.service &>/dev/null; then
        systemctl disable power-profiles-daemon.service
        systemctl mask power-profiles-daemon.service
    fi
}

enable_power_profiles_daemon_service(){
    if systemctl cat power-profiles-daemon.service &>/dev/null; then
        systemctl unmask power-profiles-daemon.service
        systemctl enable power-profiles-daemon.service
    fi
}

disable_tuned_service(){
    if systemctl cat power-profiles-daemon.service &>/dev/null; then
        systemctl disable power-profiles-daemon.service
        systemctl mask power-profiles-daemon.service
    fi
}

enable_tuned_service(){
    if systemctl cat tuned.service &>/dev/null; then
        systemctl unmask tuned.service
        systemctl enable tuned.service
    fi
}

if [[ "$@" == "enable" ]]; then

    disable_zramswap_service &
    disable_power_profiles_daemon_service &
    disable_tuned_service &
    wait

elif [[ "$@" == "disable" ]]; then

    enable_zramswap_service &

    if systemctl cat tuned.service &>/dev/null; then
        enable_tuned_service &
    else
        enable_power_profiles_daemon_service &
    fi
    wait
    
fi
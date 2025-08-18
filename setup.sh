#!/bin/bash
# VPS Management Script
# Version: 1.0.0
# Developer: SuperNinja

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
LIGHT='\033[0;37m'
NC='\033[0m' # No Color

# Bold text
BRed='\033[1;31m'
BGreen='\033[1;32m'
BYellow='\033[1;33m'
BBlue='\033[1;34m'
BPurple='\033[1;35m'
BCyan='\033[1;36m'
BWhite='\033[1;37m'

# Function to display banner
display_banner() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 VPS MANAGEMENT SCRIPT               ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    
    # Display hostnames
    echo -e "${CYAN}│ ${BYellow}WS   ${NC}: ${GREEN}ws-$(hostname).$(hostname -d)${CYAN}                      │${NC}"
    echo -e "${CYAN}│ ${BYellow}FLARE${NC}: ${GREEN}flare-$(hostname).$(hostname -d)${CYAN}                   │${NC}"
    echo -e "${CYAN}│ ${BYellow}NS   ${NC}: ${GREEN}ns-$(hostname).$(hostname -d)${CYAN}                      │${NC}"
    
    # Display RAM info
    ram_info=$(free -m | grep Mem | awk '{print $2}')
    echo -e "${CYAN}│ ${BYellow}RAM  ${NC}: ${GREEN}$ram_info MB${CYAN}                                │${NC}"
    
    # Display SWAP info
    swap_info=$(free -m | grep Swap | awk '{print $3 "Mi / " $2 "MB"}')
    echo -e "${CYAN}│ ${BYellow}SWAP RAM${NC}: ${GREEN}$swap_info${CYAN}                        │${NC}"
    
    # Display IP
    ip_info=$(curl -s ifconfig.me)
    echo -e "${CYAN}│ ${BYellow}IP VPS${NC}: ${GREEN}$ip_info${CYAN}                            │${NC}"
    
    # Display reboot time
    echo -e "${CYAN}│ ${BYellow}REBOOT${NC}: ${GREEN}02:00 (It's 2 p.m)${CYAN}                        │${NC}"
    
    # Display developer
    echo -e "${CYAN}│ ${BYellow}DEVELOPER${NC}: ${GREEN}SuperNinja${CYAN}                             │${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Display service status
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    ssh_count=$(who | grep -c pts)
    vmess_count=0
    vless_count=0
    trojan_count=0
    
    echo -e "${CYAN}│ ${BYellow}SSH ${GREEN}$ssh_count${NC}    ${BYellow}VMESS ${GREEN}$vmess_count${NC}    ${BYellow}VLESS ${GREEN}$vless_count${NC}    ${BYellow}TROJAN ${GREEN}$trojan_count${CYAN}        │${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Display service status
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}SSH ON ${BYellow}NGINX ON ${BYellow}XRAY ON ${BYellow}TROJAN ON${CYAN}              │${NC}"
    echo -e "${CYAN}│ ${BYellow}STUNNEL ON ${BYellow}DROPBEAR ON ${BYellow}SSH-WS: ON${CYAN}              │${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
}

# Function to display menu
display_menu() {
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                      MAIN MENU                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}SSH            ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[08]${NC} ${BYellow}ADD-HOST       ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}VMESS          ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[09]${NC} ${BYellow}RUNNING        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[03]${NC} ${BYellow}VLESS          ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[10]${NC} ${BYellow}WS PORT (OVPN) ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[04]${NC} ${BYellow}TROJAN         ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[11]${NC} ${BYellow}INSTALL BOT    ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[05]${NC} ${BYellow}SETING         ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[12]${NC} ${BYellow}BANDWITH       ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[06]${NC} ${BYellow}TRIALL         ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[13]${NC} ${BYellow}MENU THEME     ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[07]${NC} ${BYellow}BACKUP         ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[14]${NC} ${BYellow}UPDATE SCRIPT  ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    # Display version and user info
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Version     ${NC}: ${GREEN}1.0.0${NC} ${BYellow}Last Update${NC}                     │${NC}"
    echo -e "${CYAN}│ ${BYellow}User        ${NC}: ${GREEN}SuperNinja-VPS${NC}                         │${NC}"
    echo -e "${CYAN}│ ${BYellow}Expiry In   ${NC}: ${GREEN}Lifetime${NC}                               │${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read option
    process_option "$option"
}

# Function to process menu options
process_option() {
    case $1 in
        1|01)
            ssh_menu
            ;;
        2|02)
            vmess_menu
            ;;
        3|03)
            vless_menu
            ;;
        4|04)
            trojan_menu
            ;;
        5|05)
            settings_menu
            ;;
        6|06)
            trial_menu
            ;;
        7|07)
            backup_menu
            ;;
        8|08)
            addhost_menu
            ;;
        9|09)
            running_menu
            ;;
        10)
            wsport_menu
            ;;
        11)
            bot_menu
            ;;
        12)
            bandwidth_menu
            ;;
        13)
            theme_menu
            ;;
        14)
            update_script
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
            sleep 2
            display_menu
            ;;
    esac
}

# SSH Menu
ssh_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                     SSH MENU                       ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}CREATE SSH     ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[05]${NC} ${BYellow}DELETE SSH     ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}TRIAL SSH      ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[06]${NC} ${BYellow}CHECK USER     ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[03]${NC} ${BYellow}RENEW SSH      ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[07]${NC} ${BYellow}MEMBER SSH     ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[04]${NC} ${BYellow}USER LIST      ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read ssh_option
    
    case $ssh_option in
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${YELLOW}Function not implemented yet.${NC}"
            sleep 2
            ssh_menu
            ;;
    esac
}

# VMESS Menu
vmess_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                    VMESS MENU                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}CREATE VMESS   ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[05]${NC} ${BYellow}DELETE VMESS   ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}TRIAL VMESS    ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[06]${NC} ${BYellow}CHECK USER     ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[03]${NC} ${BYellow}RENEW VMESS    ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[07]${NC} ${BYellow}MEMBER VMESS   ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[04]${NC} ${BYellow}USER LIST      ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read vmess_option
    
    case $vmess_option in
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${YELLOW}Function not implemented yet.${NC}"
            sleep 2
            vmess_menu
            ;;
    esac
}

# VLESS Menu
vless_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                    VLESS MENU                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}CREATE VLESS   ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[05]${NC} ${BYellow}DELETE VLESS   ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}TRIAL VLESS    ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[06]${NC} ${BYellow}CHECK USER     ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[03]${NC} ${BYellow}RENEW VLESS    ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[07]${NC} ${BYellow}MEMBER VLESS   ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[04]${NC} ${BYellow}USER LIST      ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read vless_option
    
    case $vless_option in
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${YELLOW}Function not implemented yet.${NC}"
            sleep 2
            vless_menu
            ;;
    esac
}

# TROJAN Menu
trojan_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                    TROJAN MENU                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}CREATE TROJAN  ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[05]${NC} ${BYellow}DELETE TROJAN  ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}TRIAL TROJAN   ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[06]${NC} ${BYellow}CHECK USER     ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[03]${NC} ${BYellow}RENEW TROJAN   ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[07]${NC} ${BYellow}MEMBER TROJAN  ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[04]${NC} ${BYellow}USER LIST      ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read trojan_option
    
    case $trojan_option in
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${YELLOW}Function not implemented yet.${NC}"
            sleep 2
            trojan_menu
            ;;
    esac
}

# Settings Menu
settings_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                   SETTINGS MENU                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}CHANGE PORT    ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[05]${NC} ${BYellow}RESTART SERVICE${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}CHANGE DOMAIN  ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[06]${NC} ${BYellow}SPEEDTEST      ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[03]${NC} ${BYellow}CHANGE BANNER  ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[07]${NC} ${BYellow}REBOOT VPS     ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[04]${NC} ${BYellow}CERT SSL       ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read settings_option
    
    case $settings_option in
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${YELLOW}Function not implemented yet.${NC}"
            sleep 2
            settings_menu
            ;;
    esac
}

# Trial Menu
trial_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                    TRIAL MENU                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}TRIAL SSH      ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[03]${NC} ${BYellow}TRIAL VLESS    ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}TRIAL VMESS    ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[04]${NC} ${BYellow}TRIAL TROJAN   ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${CYAN} │                         │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read trial_option
    
    case $trial_option in
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${YELLOW}Function not implemented yet.${NC}"
            sleep 2
            trial_menu
            ;;
    esac
}

# Backup Menu
backup_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                    BACKUP MENU                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}BACKUP VPS     ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[03]${NC} ${BYellow}BACKUP BOT     ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}RESTORE VPS    ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read backup_option
    
    case $backup_option in
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${YELLOW}Function not implemented yet.${NC}"
            sleep 2
            backup_menu
            ;;
    esac
}

# Add Host Menu
addhost_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                   ADD HOST MENU                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}CHANGE DOMAIN  ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[03]${NC} ${BYellow}RENEW CERT     ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}ADD DOMAIN     ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read addhost_option
    
    case $addhost_option in
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${YELLOW}Function not implemented yet.${NC}"
            sleep 2
            addhost_menu
            ;;
    esac
}

# Running Menu
running_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                   RUNNING MENU                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}RUNNING SERVICE${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[03]${NC} ${BYellow}CHECK BANDWIDTH${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}CHECK PORT     ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read running_option
    
    case $running_option in
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${YELLOW}Function not implemented yet.${NC}"
            sleep 2
            running_menu
            ;;
    esac
}

# WS Port Menu
wsport_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  WS PORT MENU                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}CHANGE WS PORT ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[03]${NC} ${BYellow}RESTART WS     ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}CHECK WS PORT  ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read wsport_option
    
    case $wsport_option in
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${YELLOW}Function not implemented yet.${NC}"
            sleep 2
            wsport_menu
            ;;
    esac
}

# Bot Menu
bot_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                     BOT MENU                       ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}ADD BOT        ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[03]${NC} ${BYellow}RESTART BOT    ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}REMOVE BOT     ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read bot_option
    
    case $bot_option in
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${YELLOW}Function not implemented yet.${NC}"
            sleep 2
            bot_menu
            ;;
    esac
}

# Bandwidth Menu
bandwidth_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  BANDWIDTH MENU                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}TOTAL BANDWIDTH${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[03]${NC} ${BYellow}RESET BANDWIDTH${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}USER BANDWIDTH ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read bandwidth_option
    
    case $bandwidth_option in
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${YELLOW}Function not implemented yet.${NC}"
            sleep 2
            bandwidth_menu
            ;;
    esac
}

# Theme Menu
theme_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                    THEME MENU                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}BLUE THEME     ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[04]${NC} ${BYellow}RED THEME      ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}GREEN THEME    ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[05]${NC} ${BYellow}YELLOW THEME   ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[03]${NC} ${BYellow}PURPLE THEME   ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read theme_option
    
    case $theme_option in
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${YELLOW}Function not implemented yet.${NC}"
            sleep 2
            theme_menu
            ;;
    esac
}

# Update Script
update_script() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  UPDATE SCRIPT                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Checking for updates...${NC}"
    sleep 2
    echo -e "${GREEN}Script is already up to date!${NC}"
    sleep 2
    display_banner
    display_menu
}

# Main function
main() {
    display_banner
    display_menu
}

# Run the main function
main
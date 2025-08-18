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

# Script directory
SCRIPT_DIR="/usr/local/bin"

# Function to display banner
display_banner() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 VPS MANAGEMENT SCRIPT               ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    
    # Display hostnames
    hostname=$(hostname)
    domain=$(hostname -d)
    
    ws_domain="ws-$hostname.$domain"
    flare_domain="flare-$hostname.$domain"
    ns_domain="ns-$hostname.$domain"
    
    echo -e "${CYAN}│ ${BYellow}WS   ${NC}: ${GREEN}$ws_domain${CYAN}                      │${NC}"
    echo -e "${CYAN}│ ${BYellow}FLARE${NC}: ${GREEN}$flare_domain${CYAN}                   │${NC}"
    echo -e "${CYAN}│ ${BYellow}NS   ${NC}: ${GREEN}$ns_domain${CYAN}                      │${NC}"
    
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
    vmess_count=$(ls -1 /etc/xray/vmess/ 2>/dev/null | wc -l)
    vless_count=$(ls -1 /etc/xray/vless/ 2>/dev/null | wc -l)
    trojan_count=$(ls -1 /etc/xray/trojan/ 2>/dev/null | wc -l)
    
    echo -e "${CYAN}│ ${BYellow}SSH ${GREEN}$ssh_count${NC}    ${BYellow}VMESS ${GREEN}$vmess_count${NC}    ${BYellow}VLESS ${GREEN}$vless_count${NC}    ${BYellow}TROJAN ${GREEN}$trojan_count${CYAN}        │${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Display service status
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    
    # Check SSH status
    ssh_status=$(systemctl is-active ssh)
    if [ "$ssh_status" == "active" ]; then
        ssh_status="${BYellow}SSH ON${NC}"
    else
        ssh_status="${BRed}SSH OFF${NC}"
    fi
    
    # Check NGINX status
    nginx_status=$(systemctl is-active nginx)
    if [ "$nginx_status" == "active" ]; then
        nginx_status="${BYellow}NGINX ON${NC}"
    else
        nginx_status="${BRed}NGINX OFF${NC}"
    fi
    
    # Check XRay status
    xray_status=$(systemctl is-active xray)
    if [ "$xray_status" == "active" ]; then
        xray_status="${BYellow}XRAY ON${NC}"
    else
        xray_status="${BRed}XRAY OFF${NC}"
    fi
    
    # Check TROJAN status
    trojan_status="${BYellow}TROJAN ON${NC}"
    
    echo -e "${CYAN}│ $ssh_status ${nginx_status} ${xray_status} ${trojan_status}${CYAN}              │${NC}"
    
    # Check STUNNEL status
    stunnel_status=$(systemctl is-active stunnel4)
    if [ "$stunnel_status" == "active" ]; then
        stunnel_status="${BYellow}STUNNEL ON${NC}"
    else
        stunnel_status="${BRed}STUNNEL OFF${NC}"
    fi
    
    # Check DROPBEAR status
    dropbear_status=$(systemctl is-active dropbear)
    if [ "$dropbear_status" == "active" ]; then
        dropbear_status="${BYellow}DROPBEAR ON${NC}"
    else
        dropbear_status="${BRed}DROPBEAR OFF${NC}"
    fi
    
    # Check SSH-WS status
    ws_status=$(systemctl is-active ws-ssh)
    if [ "$ws_status" == "active" ]; then
        ws_status="${BYellow}SSH-WS: ON${NC}"
    else
        ws_status="${BRed}SSH-WS: OFF${NC}"
    fi
    
    echo -e "${CYAN}│ $stunnel_status ${dropbear_status} ${ws_status}${CYAN}              │${NC}"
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
            bash "$SCRIPT_DIR/ssh-manager.sh" menu
            ;;
        2|02)
            bash "$SCRIPT_DIR/vmess-manager.sh" menu
            ;;
        3|03)
            bash "$SCRIPT_DIR/vless-manager.sh" menu
            ;;
        4|04)
            bash "$SCRIPT_DIR/trojan-manager.sh" menu
            ;;
        5|05)
            settings_menu
            ;;
        6|06)
            bash "$SCRIPT_DIR/trial-manager.sh" menu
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
            bash "$SCRIPT_DIR/theme-manager.sh" menu
            ;;
        14)
            bash "$SCRIPT_DIR/update-manager.sh" menu
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
            sleep 2
            ;;
    esac
    
    # Return to main menu after processing option
    display_banner
    display_menu
}

# SSH Menu
ssh_menu() {
    bash "$SCRIPT_DIR/ssh-manager.sh" menu
}

# VMESS Menu
vmess_menu() {
    bash "$SCRIPT_DIR/vmess-manager.sh" menu
}

# VLESS Menu
vless_menu() {
    bash "$SCRIPT_DIR/vless-manager.sh" menu
}

# TROJAN Menu
trojan_menu() {
    bash "$SCRIPT_DIR/trojan-manager.sh" menu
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
        1|01)
            bash "$SCRIPT_DIR/system-manager.sh" change-port
            ;;
        2|02)
            bash "$SCRIPT_DIR/host-manager.sh" change-domain
            ;;
        3|03)
            bash "$SCRIPT_DIR/system-manager.sh" change-banner
            ;;
        4|04)
            bash "$SCRIPT_DIR/host-manager.sh" renew-cert
            ;;
        5|05)
            bash "$SCRIPT_DIR/system-manager.sh" restart-services
            ;;
        6|06)
            bash "$SCRIPT_DIR/system-manager.sh" speedtest
            ;;
        7|07)
            bash "$SCRIPT_DIR/system-manager.sh" reboot
            ;;
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
            sleep 2
            settings_menu
            ;;
    esac
}

# Trial Menu
trial_menu() {
    bash "$SCRIPT_DIR/trial-manager.sh" menu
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
        1|01)
            bash "$SCRIPT_DIR/backup-manager.sh" backup
            ;;
        2|02)
            bash "$SCRIPT_DIR/backup-manager.sh" restore
            ;;
        3|03)
            bash "$SCRIPT_DIR/backup-manager.sh" backup-bot
            ;;
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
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
        1|01)
            bash "$SCRIPT_DIR/host-manager.sh" change-domain
            ;;
        2|02)
            bash "$SCRIPT_DIR/host-manager.sh" add-domain
            ;;
        3|03)
            bash "$SCRIPT_DIR/host-manager.sh" renew-cert
            ;;
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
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
        1|01)
            bash "$SCRIPT_DIR/system-manager.sh" check-services
            ;;
        2|02)
            bash "$SCRIPT_DIR/system-manager.sh" check-ports
            ;;
        3|03)
            bash "$SCRIPT_DIR/system-manager.sh" check-bandwidth
            ;;
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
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
        1|01)
            bash "$SCRIPT_DIR/ws-manager.sh" change
            ;;
        2|02)
            bash "$SCRIPT_DIR/ws-manager.sh" check
            ;;
        3|03)
            bash "$SCRIPT_DIR/ws-manager.sh" restart
            ;;
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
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
        1|01)
            bash "$SCRIPT_DIR/bot-manager.sh" add
            ;;
        2|02)
            bash "$SCRIPT_DIR/bot-manager.sh" remove
            ;;
        3|03)
            bash "$SCRIPT_DIR/bot-manager.sh" restart
            ;;
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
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
        1|01)
            bash "$SCRIPT_DIR/system-manager.sh" total-bandwidth
            ;;
        2|02)
            bash "$SCRIPT_DIR/system-manager.sh" user-bandwidth
            ;;
        3|03)
            bash "$SCRIPT_DIR/system-manager.sh" reset-bandwidth
            ;;
        0|00)
            display_banner
            display_menu
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
            sleep 2
            bandwidth_menu
            ;;
    esac
}

# Theme Menu
theme_menu() {
    bash "$SCRIPT_DIR/theme-manager.sh" menu
}

# Update Script
update_script() {
    bash "$SCRIPT_DIR/update-manager.sh" menu
}

# Main function
main() {
    # Check if script is run as root
    if [ "$(id -u)" != "0" ]; then
        echo -e "${RED}Error: This script must be run as root!${NC}"
        exit 1
    fi
    
    # Check if theme configuration exists
    if [ -f "$SCRIPT_DIR/theme.conf" ]; then
        source "$SCRIPT_DIR/theme.conf"
    fi
    
    # Display banner and menu
    display_banner
    display_menu
}

# Run the main function
main
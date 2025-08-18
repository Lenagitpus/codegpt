#!/bin/bash
# Trial Account Management Script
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

# Function to create trial SSH account
create_trial_ssh() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  TRIAL SSH USER                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Creating trial SSH account...${NC}"
    
    # Generate random username and password
    username="trial$(date +%s | sha256sum | base64 | head -c 6)"
    password=$(date +%s | sha256sum | base64 | head -c 12)
    
    # Set expiry to 1 day
    expiry_days=1
    expiry_date=$(date -d "+$expiry_days days" +"%Y-%m-%d")
    
    # Create user
    useradd -e "$expiry_date" -s /bin/false -M "$username"
    echo "$username:$password" | chpasswd
    
    # Get server IP
    server_ip=$(curl -s ifconfig.me)
    
    # Display user information
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}               TRIAL SSH USER CREATED                ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Username   ${NC}: ${GREEN}$username${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Password   ${NC}: ${GREEN}$password${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Expiry Date${NC}: ${GREEN}$expiry_date (1 day)${NC}                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}IP Address ${NC}: ${GREEN}$server_ip${NC}                           ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}SSH Port   ${NC}: ${GREEN}22, 80, 143, 443${NC}                        ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Dropbear   ${NC}: ${GREEN}80, 143, 443${NC}                            ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Stunnel    ${NC}: ${GREEN}443, 777${NC}                                ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}WebSocket  ${NC}: ${GREEN}80, 443${NC}                                 ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to create trial VMESS account
create_trial_vmess() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 TRIAL VMESS USER                   ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Creating trial VMESS account...${NC}"
    
    # Check if XRay is installed
    if [ ! -f "/usr/local/etc/xray/config.json" ]; then
        echo -e "${RED}Error: XRay is not installed or config file not found!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Check if jq is installed
    if ! command -v jq &>/dev/null; then
        echo -e "${YELLOW}Installing jq...${NC}"
        apt update
        apt install -y jq
    fi
    
    # Generate random username
    username="trial$(date +%s | sha256sum | base64 | head -c 6)"
    
    # Generate UUID
    uuid=$(cat /proc/sys/kernel/random/uuid)
    
    # Set expiry to 1 day
    expiry_days=1
    expiry_date=$(date -d "+$expiry_days days" +"%Y-%m-%d")
    
    # Add user to XRay config
    # First, create a temporary file with the new user
    tmp_file=$(mktemp)
    
    # Extract the clients array for VMESS
    vmess_clients=$(jq '.inbounds[] | select(.protocol=="vmess") | .settings.clients' "/usr/local/etc/xray/config.json")
    
    # Add the new client to the array
    new_client="{&quot;id&quot;: &quot;$uuid&quot;, &quot;email&quot;: &quot;$username@vmess&quot;, &quot;alterId&quot;: 0}"
    updated_clients=$(echo "$vmess_clients" | jq ". + [$new_client]")
    
    # Update the config file
    jq --argjson clients "$updated_clients" '(.inbounds[] | select(.protocol=="vmess") | .settings.clients) = $clients' "/usr/local/etc/xray/config.json" > "$tmp_file"
    
    # Replace the original config with the updated one
    mv "$tmp_file" "/usr/local/etc/xray/config.json"
    
    # Restart XRay service
    systemctl restart xray
    
    # Get server information
    server_ip=$(curl -s ifconfig.me)
    
    # Get domain names
    hostname=$(hostname)
    domain=$(hostname -d)
    
    # Create domain names
    ws_domain="ws-$hostname.$domain"
    flare_domain="flare-$hostname.$domain"
    ns_domain="ns-$hostname.$domain"
    
    # Create VMESS link
    vmess_json="{&quot;v&quot;:&quot;2&quot;,&quot;ps&quot;:&quot;$username&quot;,&quot;add&quot;:&quot;$flare_domain&quot;,&quot;port&quot;:&quot;443&quot;,&quot;id&quot;:&quot;$uuid&quot;,&quot;aid&quot;:&quot;0&quot;,&quot;net&quot;:&quot;ws&quot;,&quot;type&quot;:&quot;none&quot;,&quot;host&quot;:&quot;$flare_domain&quot;,&quot;path&quot;:&quot;/vmess&quot;,&quot;tls&quot;:&quot;tls&quot;}"
    vmess_link="vmess://$(echo "$vmess_json" | base64 -w 0)"
    
    # Save user information
    mkdir -p /etc/xray/vmess
    echo "$username:$uuid:$expiry_date" > "/etc/xray/vmess/$username"
    
    # Display user information
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}              TRIAL VMESS USER CREATED               ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Username   ${NC}: ${GREEN}$username${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}UUID       ${NC}: ${GREEN}$uuid${NC}      ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Expiry Date${NC}: ${GREEN}$expiry_date (1 day)${NC}                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Domain     ${NC}: ${GREEN}$flare_domain${NC}                   ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Port       ${NC}: ${GREEN}443${NC}                                     ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Path       ${NC}: ${GREEN}/vmess${NC}                                  ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Network    ${NC}: ${GREEN}WebSocket (WS)${NC}                          ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}TLS        ${NC}: ${GREEN}TLS${NC}                                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}VMESS Link ${NC}:                                      ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}$vmess_link${NC}      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to create trial VLESS account
create_trial_vless() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 TRIAL VLESS USER                   ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Creating trial VLESS account...${NC}"
    
    # Check if XRay is installed
    if [ ! -f "/usr/local/etc/xray/config.json" ]; then
        echo -e "${RED}Error: XRay is not installed or config file not found!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Check if jq is installed
    if ! command -v jq &>/dev/null; then
        echo -e "${YELLOW}Installing jq...${NC}"
        apt update
        apt install -y jq
    fi
    
    # Generate random username
    username="trial$(date +%s | sha256sum | base64 | head -c 6)"
    
    # Generate UUID
    uuid=$(cat /proc/sys/kernel/random/uuid)
    
    # Set expiry to 1 day
    expiry_days=1
    expiry_date=$(date -d "+$expiry_days days" +"%Y-%m-%d")
    
    # Add user to XRay config
    # First, create a temporary file with the new user
    tmp_file=$(mktemp)
    
    # Extract the clients array for VLESS
    vless_clients=$(jq '.inbounds[] | select(.protocol=="vless") | .settings.clients' "/usr/local/etc/xray/config.json")
    
    # Add the new client to the array
    new_client="{&quot;id&quot;: &quot;$uuid&quot;, &quot;email&quot;: &quot;$username@vless&quot;}"
    updated_clients=$(echo "$vless_clients" | jq ". + [$new_client]")
    
    # Update the config file
    jq --argjson clients "$updated_clients" '(.inbounds[] | select(.protocol=="vless") | .settings.clients) = $clients' "/usr/local/etc/xray/config.json" > "$tmp_file"
    
    # Replace the original config with the updated one
    mv "$tmp_file" "/usr/local/etc/xray/config.json"
    
    # Restart XRay service
    systemctl restart xray
    
    # Get server information
    server_ip=$(curl -s ifconfig.me)
    
    # Get domain names
    hostname=$(hostname)
    domain=$(hostname -d)
    
    # Create domain names
    ws_domain="ws-$hostname.$domain"
    flare_domain="flare-$hostname.$domain"
    ns_domain="ns-$hostname.$domain"
    
    # Create VLESS link
    vless_link="vless://$uuid@$flare_domain:443?encryption=none&security=tls&type=ws&host=$flare_domain&path=%2Fvless#$username"
    
    # Save user information
    mkdir -p /etc/xray/vless
    echo "$username:$uuid:$expiry_date" > "/etc/xray/vless/$username"
    
    # Display user information
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}              TRIAL VLESS USER CREATED               ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Username   ${NC}: ${GREEN}$username${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}UUID       ${NC}: ${GREEN}$uuid${NC}      ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Expiry Date${NC}: ${GREEN}$expiry_date (1 day)${NC}                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Domain     ${NC}: ${GREEN}$flare_domain${NC}                   ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Port       ${NC}: ${GREEN}443${NC}                                     ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Path       ${NC}: ${GREEN}/vless${NC}                                  ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Network    ${NC}: ${GREEN}WebSocket (WS)${NC}                          ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}TLS        ${NC}: ${GREEN}TLS${NC}                                     ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Encryption ${NC}: ${GREEN}none${NC}                                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}VLESS Link ${NC}:                                      ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}$vless_link${NC}      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to create trial TROJAN account
create_trial_trojan() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                TRIAL TROJAN USER                   ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Creating trial TROJAN account...${NC}"
    
    # Check if XRay is installed
    if [ ! -f "/usr/local/etc/xray/config.json" ]; then
        echo -e "${RED}Error: XRay is not installed or config file not found!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Check if jq is installed
    if ! command -v jq &>/dev/null; then
        echo -e "${YELLOW}Installing jq...${NC}"
        apt update
        apt install -y jq
    fi
    
    # Generate random username
    username="trial$(date +%s | sha256sum | base64 | head -c 6)"
    
    # Generate password
    password=$(tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 16)
    
    # Set expiry to 1 day
    expiry_days=1
    expiry_date=$(date -d "+$expiry_days days" +"%Y-%m-%d")
    
    # Add user to XRay config
    # First, create a temporary file with the new user
    tmp_file=$(mktemp)
    
    # Extract the clients array for TROJAN
    trojan_clients=$(jq '.inbounds[] | select(.protocol=="trojan") | .settings.clients' "/usr/local/etc/xray/config.json")
    
    # Add the new client to the array
    new_client="{&quot;password&quot;: &quot;$password&quot;, &quot;email&quot;: &quot;$username@trojan&quot;}"
    updated_clients=$(echo "$trojan_clients" | jq ". + [$new_client]")
    
    # Update the config file
    jq --argjson clients "$updated_clients" '(.inbounds[] | select(.protocol=="trojan") | .settings.clients) = $clients' "/usr/local/etc/xray/config.json" > "$tmp_file"
    
    # Replace the original config with the updated one
    mv "$tmp_file" "/usr/local/etc/xray/config.json"
    
    # Restart XRay service
    systemctl restart xray
    
    # Get server information
    server_ip=$(curl -s ifconfig.me)
    
    # Get domain names
    hostname=$(hostname)
    domain=$(hostname -d)
    
    # Create domain names
    ws_domain="ws-$hostname.$domain"
    flare_domain="flare-$hostname.$domain"
    ns_domain="ns-$hostname.$domain"
    
    # Create TROJAN link
    trojan_link="trojan://$password@$flare_domain:443?security=tls&type=ws&host=$flare_domain&path=%2Ftrojan#$username"
    
    # Save user information
    mkdir -p /etc/xray/trojan
    echo "$username:$password:$expiry_date" > "/etc/xray/trojan/$username"
    
    # Display user information
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}              TRIAL TROJAN USER CREATED              ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Username   ${NC}: ${GREEN}$username${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Password   ${NC}: ${GREEN}$password${NC}                           ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Expiry Date${NC}: ${GREEN}$expiry_date (1 day)${NC}                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Domain     ${NC}: ${GREEN}$flare_domain${NC}                   ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Port       ${NC}: ${GREEN}443${NC}                                     ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Path       ${NC}: ${GREEN}/trojan${NC}                                 ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Network    ${NC}: ${GREEN}WebSocket (WS)${NC}                          ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}TLS        ${NC}: ${GREEN}TLS${NC}                                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}TROJAN Link${NC}:                                      ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}$trojan_link${NC}      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to show trial menu
show_trial_menu() {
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
        1|01)
            create_trial_ssh
            ;;
        2|02)
            create_trial_vmess
            ;;
        3|03)
            create_trial_vless
            ;;
        4|04)
            create_trial_trojan
            ;;
        0|00)
            return 0
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
            sleep 2
            show_trial_menu
            ;;
    esac
}

# Main function
main() {
    # Check if script is run as root
    if [ "$(id -u)" != "0" ]; then
        echo -e "${RED}Error: This script must be run as root!${NC}"
        exit 1
    fi
    
    # Process command line arguments
    case "$1" in
        ssh)
            create_trial_ssh
            ;;
        vmess)
            create_trial_vmess
            ;;
        vless)
            create_trial_vless
            ;;
        trojan)
            create_trial_trojan
            ;;
        menu)
            show_trial_menu
            ;;
        *)
            show_trial_menu
            ;;
    esac
}

# Run main function with command line arguments
main "$@"
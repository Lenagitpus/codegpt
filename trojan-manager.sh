#!/bin/bash
# TROJAN User Management Script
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

# XRay config file
XRAY_CONFIG="/usr/local/etc/xray/config.json"

# Function to generate random UUID
generate_uuid() {
    cat /proc/sys/kernel/random/uuid
}

# Function to generate random password
generate_password() {
    tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 16
}

# Function to get server IP
get_server_ip() {
    curl -s ifconfig.me
}

# Function to get domain names
get_domain_names() {
    # Get hostname and domain
    hostname=$(hostname)
    domain=$(hostname -d)
    
    # Create domain names
    ws_domain="ws-$hostname.$domain"
    flare_domain="flare-$hostname.$domain"
    ns_domain="ns-$hostname.$domain"
    
    echo "$ws_domain $flare_domain $ns_domain"
}

# Function to create TROJAN user
create_trojan_user() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                CREATE TROJAN USER                  ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get username
    echo -e "${YELLOW}Enter username:${NC} \c"
    read username
    
    # Check if username already exists
    if grep -q "&quot;email&quot;: &quot;$username@trojan&quot;" "$XRAY_CONFIG"; then
        echo -e "${RED}Error: User $username already exists!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Generate password
    password=$(generate_password)
    
    # Get expiry days
    echo -e "${YELLOW}Enter expiry days (default: 30):${NC} \c"
    read expiry_days
    
    # Set default expiry days if not provided
    if [ -z "$expiry_days" ]; then
        expiry_days=30
    fi
    
    # Calculate expiry date
    expiry_date=$(date -d "+$expiry_days days" +"%Y-%m-%d")
    
    # Add user to XRay config
    # First, create a temporary file with the new user
    tmp_file=$(mktemp)
    
    # Extract the clients array for TROJAN
    trojan_clients=$(jq '.inbounds[] | select(.protocol=="trojan") | .settings.clients' "$XRAY_CONFIG")
    
    # Add the new client to the array
    new_client="{&quot;password&quot;: &quot;$password&quot;, &quot;email&quot;: &quot;$username@trojan&quot;}"
    updated_clients=$(echo "$trojan_clients" | jq ". + [$new_client]")
    
    # Update the config file
    jq --argjson clients "$updated_clients" '(.inbounds[] | select(.protocol=="trojan") | .settings.clients) = $clients' "$XRAY_CONFIG" > "$tmp_file"
    
    # Replace the original config with the updated one
    mv "$tmp_file" "$XRAY_CONFIG"
    
    # Restart XRay service
    systemctl restart xray
    
    # Get server information
    server_ip=$(get_server_ip)
    domains=$(get_domain_names)
    read -r ws_domain flare_domain ns_domain <<< "$domains"
    
    # Create TROJAN link
    trojan_link="trojan://$password@$flare_domain:443?security=tls&type=ws&host=$flare_domain&path=%2Ftrojan#$username"
    
    # Save user information
    mkdir -p /etc/xray/trojan
    echo "$username:$password:$expiry_date" > "/etc/xray/trojan/$username"
    
    # Display user information
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}               TROJAN USER CREATED                  ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Username   ${NC}: ${GREEN}$username${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Password   ${NC}: ${GREEN}$password${NC}                           ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Expiry Date${NC}: ${GREEN}$expiry_date${NC}                            ${CYAN}│${NC}"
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

# Function to create trial TROJAN user
create_trial_trojan_user() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}               CREATE TRIAL TROJAN                  ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Generate random username
    username="trial$(date +%s | sha256sum | base64 | head -c 6)"
    
    # Generate password
    password=$(generate_password)
    
    # Set expiry to 1 day
    expiry_days=1
    expiry_date=$(date -d "+$expiry_days days" +"%Y-%m-%d")
    
    # Add user to XRay config
    # First, create a temporary file with the new user
    tmp_file=$(mktemp)
    
    # Extract the clients array for TROJAN
    trojan_clients=$(jq '.inbounds[] | select(.protocol=="trojan") | .settings.clients' "$XRAY_CONFIG")
    
    # Add the new client to the array
    new_client="{&quot;password&quot;: &quot;$password&quot;, &quot;email&quot;: &quot;$username@trojan&quot;}"
    updated_clients=$(echo "$trojan_clients" | jq ". + [$new_client]")
    
    # Update the config file
    jq --argjson clients "$updated_clients" '(.inbounds[] | select(.protocol=="trojan") | .settings.clients) = $clients' "$XRAY_CONFIG" > "$tmp_file"
    
    # Replace the original config with the updated one
    mv "$tmp_file" "$XRAY_CONFIG"
    
    # Restart XRay service
    systemctl restart xray
    
    # Get server information
    server_ip=$(get_server_ip)
    domains=$(get_domain_names)
    read -r ws_domain flare_domain ns_domain <<< "$domains"
    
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

# Function to renew TROJAN user
renew_trojan_user() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 RENEW TROJAN USER                  ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get username
    echo -e "${YELLOW}Enter username:${NC} \c"
    read username
    
    # Check if username exists
    if [ ! -f "/etc/xray/trojan/$username" ]; then
        echo -e "${RED}Error: User $username does not exist!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Get user information
    user_info=$(cat "/etc/xray/trojan/$username")
    IFS=':' read -r user_name password old_expiry <<< "$user_info"
    
    # Get expiry days
    echo -e "${YELLOW}Enter new expiry days:${NC} \c"
    read expiry_days
    
    # Set default expiry days if not provided
    if [ -z "$expiry_days" ]; then
        expiry_days=30
    fi
    
    # Calculate new expiry date
    new_expiry=$(date -d "+$expiry_days days" +"%Y-%m-%d")
    
    # Update user information
    echo "$username:$password:$new_expiry" > "/etc/xray/trojan/$username"
    
    # Display user information
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}               TROJAN USER RENEWED                  ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Username   ${NC}: ${GREEN}$username${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Password   ${NC}: ${GREEN}$password${NC}                           ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Old Expiry ${NC}: ${GREEN}$old_expiry${NC}                             ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}New Expiry ${NC}: ${GREEN}$new_expiry${NC}                             ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to list TROJAN users
list_trojan_users() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 TROJAN USER LIST                   ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if any users exist
    if [ ! -d "/etc/xray/trojan" ] || [ -z "$(ls -A /etc/xray/trojan 2>/dev/null)" ]; then
        echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
        echo -e "${CYAN}│ ${RED}No TROJAN users found!${NC}                            ${CYAN}│${NC}"
        echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 0
    fi
    
    # Get list of TROJAN users
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Username       Password               Expiry Date ${CYAN}│${NC}"
    echo -e "${CYAN}├─────────────────────────────────────────────────────┤${NC}"
    
    for user_file in /etc/xray/trojan/*; do
        user_info=$(cat "$user_file")
        IFS=':' read -r user_name password expiry <<< "$user_info"
        
        # Check if account is expired
        expiry_seconds=$(date -d "$expiry" +%s)
        current_seconds=$(date +%s)
        
        if [ "$expiry_seconds" -lt "$current_seconds" ]; then
            status="${RED}Expired${NC}"
        else
            status="${GREEN}Active${NC}"
        fi
        
        # Display user information
        echo -e "${CYAN}│ ${BWhite}$user_name${NC}\t${BWhite}${password:0:8}...${NC}\t${BWhite}$expiry${NC} $status ${CYAN}│${NC}"
    done
    
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to delete TROJAN user
delete_trojan_user() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                DELETE TROJAN USER                  ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get username
    echo -e "${YELLOW}Enter username to delete:${NC} \c"
    read username
    
    # Check if username exists
    if [ ! -f "/etc/xray/trojan/$username" ]; then
        echo -e "${RED}Error: User $username does not exist!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Get user information
    user_info=$(cat "/etc/xray/trojan/$username")
    IFS=':' read -r user_name password expiry <<< "$user_info"
    
    # Confirm deletion
    echo -e "${RED}Are you sure you want to delete user $username? (y/n):${NC} \c"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        # Remove user from XRay config
        tmp_file=$(mktemp)
        
        # Extract the clients array for TROJAN and remove the user
        jq --arg email "$username@trojan" '(.inbounds[] | select(.protocol=="trojan") | .settings.clients) |= map(select(.email != $email))' "$XRAY_CONFIG" > "$tmp_file"
        
        # Replace the original config with the updated one
        mv "$tmp_file" "$XRAY_CONFIG"
        
        # Restart XRay service
        systemctl restart xray
        
        # Remove user file
        rm -f "/etc/xray/trojan/$username"
        
        echo -e "${GREEN}User $username has been deleted successfully!${NC}"
    else
        echo -e "${YELLOW}Deletion cancelled.${NC}"
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to check TROJAN user
check_trojan_user() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 CHECK TROJAN USER                  ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get username
    echo -e "${YELLOW}Enter username to check:${NC} \c"
    read username
    
    # Check if username exists
    if [ ! -f "/etc/xray/trojan/$username" ]; then
        echo -e "${RED}Error: User $username does not exist!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Get user information
    user_info=$(cat "/etc/xray/trojan/$username")
    IFS=':' read -r user_name password expiry <<< "$user_info"
    
    # Check if account is expired
    expiry_seconds=$(date -d "$expiry" +%s)
    current_seconds=$(date +%s)
    
    if [ "$expiry_seconds" -lt "$current_seconds" ]; then
        status="${RED}Expired${NC}"
    else
        status="${GREEN}Active${NC}"
        
        # Calculate remaining days
        remaining_seconds=$((expiry_seconds - current_seconds))
        remaining_days=$((remaining_seconds / 86400))
    fi
    
    # Get server information
    domains=$(get_domain_names)
    read -r ws_domain flare_domain ns_domain <<< "$domains"
    
    # Create TROJAN link
    trojan_link="trojan://$password@$flare_domain:443?security=tls&type=ws&host=$flare_domain&path=%2Ftrojan#$username"
    
    # Display user information
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Username   ${NC}: ${GREEN}$username${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Password   ${NC}: ${GREEN}$password${NC}                           ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Expiry Date${NC}: ${GREEN}$expiry${NC}                             ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Status     ${NC}: $status                                  ${CYAN}│${NC}"
    
    if [[ "$status" == "${GREEN}Active${NC}" ]]; then
        echo -e "${CYAN}│ ${BYellow}Remaining  ${NC}: ${GREEN}$remaining_days days${NC}                           ${CYAN}│${NC}"
    fi
    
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

# Function to show TROJAN member count
show_trojan_member_count() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                TROJAN MEMBER COUNT                 ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Count active and expired users
    active_count=0
    expired_count=0
    
    # Check if any users exist
    if [ ! -d "/etc/xray/trojan" ] || [ -z "$(ls -A /etc/xray/trojan 2>/dev/null)" ]; then
        echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
        echo -e "${CYAN}│ ${RED}No TROJAN users found!${NC}                            ${CYAN}│${NC}"
        echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 0
    fi
    
    # Count users
    for user_file in /etc/xray/trojan/*; do
        user_info=$(cat "$user_file")
        IFS=':' read -r user_name password expiry <<< "$user_info"
        
        # Check if account is expired
        expiry_seconds=$(date -d "$expiry" +%s)
        current_seconds=$(date +%s)
        
        if [ "$expiry_seconds" -lt "$current_seconds" ]; then
            ((expired_count++))
        else
            ((active_count++))
        fi
    done
    
    # Display counts
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Active Users ${NC}: ${GREEN}$active_count${NC}                                ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Expired Users${NC}: ${GREEN}$expired_count${NC}                                ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Total Users  ${NC}: ${GREEN}$((active_count + expired_count))${NC}                                ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Main function
main() {
    # Check if script is run as root
    if [ "$(id -u)" != "0" ]; then
        echo -e "${RED}Error: This script must be run as root!${NC}"
        exit 1
    fi
    
    # Check if XRay is installed
    if [ ! -f "$XRAY_CONFIG" ]; then
        echo -e "${RED}Error: XRay is not installed or config file not found!${NC}"
        exit 1
    fi
    
    # Check if jq is installed
    if ! command -v jq &>/dev/null; then
        echo -e "${YELLOW}Installing jq...${NC}"
        apt update
        apt install -y jq
    fi
    
    # Process command line arguments
    case "$1" in
        create)
            create_trojan_user
            ;;
        trial)
            create_trial_trojan_user
            ;;
        renew)
            renew_trojan_user
            ;;
        list)
            list_trojan_users
            ;;
        delete)
            delete_trojan_user
            ;;
        check)
            check_trojan_user
            ;;
        member)
            show_trojan_member_count
            ;;
        *)
            echo -e "${RED}Usage: $0 {create|trial|renew|list|delete|check|member}${NC}"
            exit 1
            ;;
    esac
}

# Run main function with command line arguments
main "$@"
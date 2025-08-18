#!/bin/bash
# SSH User Management Script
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

# Function to create SSH user
create_ssh_user() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  CREATE SSH USER                   ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get username
    echo -e "${YELLOW}Enter username:${NC} \c"
    read username
    
    # Check if username already exists
    if id "$username" &>/dev/null; then
        echo -e "${RED}Error: User $username already exists!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Get password
    echo -e "${YELLOW}Enter password:${NC} \c"
    read password
    
    # Get expiry days
    echo -e "${YELLOW}Enter expiry days (default: 30):${NC} \c"
    read expiry_days
    
    # Set default expiry days if not provided
    if [ -z "$expiry_days" ]; then
        expiry_days=30
    fi
    
    # Calculate expiry date
    expiry_date=$(date -d "+$expiry_days days" +"%Y-%m-%d")
    
    # Create user
    useradd -e "$expiry_date" -s /bin/false -M "$username"
    echo "$username:$password" | chpasswd
    
    # Get server IP
    server_ip=$(curl -s ifconfig.me)
    
    # Display user information
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                SSH USER CREATED                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Username   ${NC}: ${GREEN}$username${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Password   ${NC}: ${GREEN}$password${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Expiry Date${NC}: ${GREEN}$expiry_date${NC}                            ${CYAN}│${NC}"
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

# Function to create trial SSH user
create_trial_ssh_user() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 CREATE TRIAL SSH                   ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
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

# Function to renew SSH user
renew_ssh_user() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                   RENEW SSH USER                   ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get username
    echo -e "${YELLOW}Enter username:${NC} \c"
    read username
    
    # Check if username exists
    if ! id "$username" &>/dev/null; then
        echo -e "${RED}Error: User $username does not exist!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Get expiry days
    echo -e "${YELLOW}Enter new expiry days:${NC} \c"
    read expiry_days
    
    # Set default expiry days if not provided
    if [ -z "$expiry_days" ]; then
        expiry_days=30
    fi
    
    # Calculate expiry date
    expiry_date=$(date -d "+$expiry_days days" +"%Y-%m-%d")
    
    # Renew user
    chage -E "$expiry_date" "$username"
    
    # Display user information
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                SSH USER RENEWED                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Username   ${NC}: ${GREEN}$username${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}New Expiry ${NC}: ${GREEN}$expiry_date${NC}                            ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to list SSH users
list_ssh_users() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                   SSH USER LIST                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get list of SSH users
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Username       Expiry Date       Status            ${CYAN}│${NC}"
    echo -e "${CYAN}├─────────────────────────────────────────────────────┤${NC}"
    
    # Get all users with UID >= 1000 (regular users)
    for user in $(awk -F: '$3 >= 1000 && $3 != 65534 {print $1}' /etc/passwd); do
        # Skip system users
        if [[ "$user" == "nobody" ]]; then
            continue
        fi
        
        # Get expiry date
        expiry=$(chage -l "$user" | grep "Account expires" | awk -F: '{print $2}' | sed 's/^ *//')
        
        # Check if account is expired
        if [[ "$expiry" == "never" ]]; then
            status="${GREEN}Active${NC}"
        else
            expiry_seconds=$(date -d "$expiry" +%s)
            current_seconds=$(date +%s)
            
            if [ "$expiry_seconds" -lt "$current_seconds" ]; then
                status="${RED}Expired${NC}"
            else
                status="${GREEN}Active${NC}"
            fi
        fi
        
        # Display user information
        echo -e "${CYAN}│ ${BWhite}$user${NC}\t\t${BWhite}$expiry${NC}\t${status}   ${CYAN}│${NC}"
    done
    
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to delete SSH user
delete_ssh_user() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  DELETE SSH USER                   ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get username
    echo -e "${YELLOW}Enter username to delete:${NC} \c"
    read username
    
    # Check if username exists
    if ! id "$username" &>/dev/null; then
        echo -e "${RED}Error: User $username does not exist!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Confirm deletion
    echo -e "${RED}Are you sure you want to delete user $username? (y/n):${NC} \c"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        # Delete user
        userdel -r "$username" 2>/dev/null
        
        echo -e "${GREEN}User $username has been deleted successfully!${NC}"
    else
        echo -e "${YELLOW}Deletion cancelled.${NC}"
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to check SSH user
check_ssh_user() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  CHECK SSH USER                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get username
    echo -e "${YELLOW}Enter username to check:${NC} \c"
    read username
    
    # Check if username exists
    if ! id "$username" &>/dev/null; then
        echo -e "${RED}Error: User $username does not exist!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Get user information
    expiry=$(chage -l "$username" | grep "Account expires" | awk -F: '{print $2}' | sed 's/^ *//')
    
    # Check if account is expired
    if [[ "$expiry" == "never" ]]; then
        status="${GREEN}Active${NC}"
    else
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
    fi
    
    # Display user information
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Username   ${NC}: ${GREEN}$username${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Expiry Date${NC}: ${GREEN}$expiry${NC}                            ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Status     ${NC}: $status                                  ${CYAN}│${NC}"
    
    if [[ "$status" == "${GREEN}Active${NC}" && "$expiry" != "never" ]]; then
        echo -e "${CYAN}│ ${BYellow}Remaining  ${NC}: ${GREEN}$remaining_days days${NC}                           ${CYAN}│${NC}"
    fi
    
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if user is currently logged in
    logged_in=$(who | grep -c "^$username ")
    
    if [ "$logged_in" -gt 0 ]; then
        echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
        echo -e "${CYAN}│ ${BYellow}User is currently logged in with $logged_in session(s)${NC}      ${CYAN}│${NC}"
        echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
        
        # Show login details
        echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
        echo -e "${CYAN}│ ${BYellow}Login Details:${NC}                                    ${CYAN}│${NC}"
        who | grep "^$username " | while read -r line; do
            echo -e "${CYAN}│ ${GREEN}$line${NC}                       ${CYAN}│${NC}"
        done
        echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    else
        echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
        echo -e "${CYAN}│ ${BYellow}User is not currently logged in${NC}                   ${CYAN}│${NC}"
        echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to show SSH member count
show_ssh_member_count() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  SSH MEMBER COUNT                  ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Count active and expired users
    active_count=0
    expired_count=0
    
    # Get all users with UID >= 1000 (regular users)
    for user in $(awk -F: '$3 >= 1000 && $3 != 65534 {print $1}' /etc/passwd); do
        # Skip system users
        if [[ "$user" == "nobody" ]]; then
            continue
        fi
        
        # Get expiry date
        expiry=$(chage -l "$user" | grep "Account expires" | awk -F: '{print $2}' | sed 's/^ *//')
        
        # Check if account is expired
        if [[ "$expiry" == "never" ]]; then
            ((active_count++))
        else
            expiry_seconds=$(date -d "$expiry" +%s)
            current_seconds=$(date +%s)
            
            if [ "$expiry_seconds" -lt "$current_seconds" ]; then
                ((expired_count++))
            else
                ((active_count++))
            fi
        fi
    done
    
    # Count online users
    online_count=$(who | cut -d ' ' -f1 | sort | uniq | wc -l)
    
    # Display counts
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Active Users ${NC}: ${GREEN}$active_count${NC}                                ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Expired Users${NC}: ${GREEN}$expired_count${NC}                                ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Online Users ${NC}: ${GREEN}$online_count${NC}                                ${CYAN}│${NC}"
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
    
    # Process command line arguments
    case "$1" in
        create)
            create_ssh_user
            ;;
        trial)
            create_trial_ssh_user
            ;;
        renew)
            renew_ssh_user
            ;;
        list)
            list_ssh_users
            ;;
        delete)
            delete_ssh_user
            ;;
        check)
            check_ssh_user
            ;;
        member)
            show_ssh_member_count
            ;;
        *)
            echo -e "${RED}Usage: $0 {create|trial|renew|list|delete|check|member}${NC}"
            exit 1
            ;;
    esac
}

# Run main function with command line arguments
main "$@"
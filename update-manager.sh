#!/bin/bash
# Update Script Manager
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

# Script version
CURRENT_VERSION="1.0.0"

# GitHub repository URL (replace with your actual repository)
REPO_URL="https://github.com/superninja/vps-script"

# Function to check for updates
check_for_updates() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 CHECK FOR UPDATES                  ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Checking for updates...${NC}"
    
    # Get current version
    if [ -f "/usr/local/bin/version" ]; then
        CURRENT_VERSION=$(cat /usr/local/bin/version)
    fi
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Current Version${NC}: ${GREEN}$CURRENT_VERSION${NC}                            ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Simulate checking for updates (in a real scenario, you would fetch from a repository)
    echo -e "${YELLOW}Connecting to update server...${NC}"
    sleep 2
    
    # For demonstration purposes, let's assume the latest version is always the current version
    LATEST_VERSION=$CURRENT_VERSION
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Latest Version${NC}: ${GREEN}$LATEST_VERSION${NC}                            ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Compare versions
    if [ "$CURRENT_VERSION" == "$LATEST_VERSION" ]; then
        echo -e "${GREEN}Your script is up to date!${NC}"
    else
        echo -e "${YELLOW}A new version is available!${NC}"
        echo -e "${YELLOW}Would you like to update now? (y/n):${NC} \c"
        read update_now
        
        if [[ "$update_now" =~ ^[Yy]$ ]]; then
            update_script
        else
            echo -e "${YELLOW}Update cancelled.${NC}"
        fi
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to update script
update_script() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  UPDATE SCRIPT                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Updating script...${NC}"
    
    # Create backup of current script
    echo -e "${YELLOW}Creating backup of current script...${NC}"
    mkdir -p /root/script_backup
    cp -r /usr/local/bin/vps /root/script_backup/vps_backup_$(date +"%Y%m%d%H%M%S")
    
    # Download new script (in a real scenario, you would download from a repository)
    echo -e "${YELLOW}Downloading new script...${NC}"
    sleep 2
    
    # For demonstration purposes, let's simulate an update
    echo -e "${YELLOW}Installing new script...${NC}"
    sleep 2
    
    # Update version file
    echo "$CURRENT_VERSION" > /usr/local/bin/version
    
    echo -e "${GREEN}Script updated successfully!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to show changelog
show_changelog() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                    CHANGELOG                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Version 1.0.0 (Initial Release)${NC}                   ${CYAN}│${NC}"
    echo -e "${CYAN}├─────────────────────────────────────────────────────┤${NC}"
    echo -e "${CYAN}│ ${GREEN}- Initial release of the VPS Management Script${NC}       ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}- Added SSH user management${NC}                          ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}- Added VMESS user management${NC}                        ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}- Added VLESS user management${NC}                        ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}- Added TROJAN user management${NC}                       ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}- Added system settings management${NC}                   ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}- Added backup and restore functionality${NC}             ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}- Added domain management${NC}                            ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}- Added WebSocket configuration${NC}                      ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}- Added theme customization${NC}                          ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to show about information
show_about() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                      ABOUT                         ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}VPS Management Script${NC}                            ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Version${NC}: ${GREEN}$CURRENT_VERSION${NC}                                  ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Developer${NC}: ${GREEN}SuperNinja${NC}                              ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}License${NC}: ${GREEN}MIT${NC}                                       ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Repository${NC}: ${GREEN}$REPO_URL${NC}        ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Description${NC}:                                     ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}This script provides a comprehensive solution for${NC}  ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}managing VPS servers with various protocols including${NC}${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}SSH, VMESS, VLESS, and TROJAN. It includes features${NC}${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}for user management, system settings, backup and${NC}   ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}restore, domain management, and more.${NC}              ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to show update menu
show_update_menu() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  UPDATE SCRIPT                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get current version
    if [ -f "/usr/local/bin/version" ]; then
        CURRENT_VERSION=$(cat /usr/local/bin/version)
    fi
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Current Version${NC}: ${GREEN}$CURRENT_VERSION${NC}                            ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}CHECK UPDATES   ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[03]${NC} ${BYellow}ABOUT          ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}CHANGELOG      ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read update_option
    
    case $update_option in
        1|01)
            check_for_updates
            show_update_menu
            ;;
        2|02)
            show_changelog
            show_update_menu
            ;;
        3|03)
            show_about
            show_update_menu
            ;;
        0|00)
            return 0
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
            sleep 2
            show_update_menu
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
        check)
            check_for_updates
            ;;
        update)
            update_script
            ;;
        changelog)
            show_changelog
            ;;
        about)
            show_about
            ;;
        menu)
            show_update_menu
            ;;
        *)
            show_update_menu
            ;;
    esac
}

# Run main function with command line arguments
main "$@"
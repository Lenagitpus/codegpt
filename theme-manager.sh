#!/bin/bash
# Theme Management Script
# Version: 1.0.0
# Developer: SuperNinja

# Default color codes
DEFAULT_CYAN='\033[0;36m'
DEFAULT_GREEN='\033[0;32m'
DEFAULT_YELLOW='\033[0;33m'
DEFAULT_RED='\033[0;31m'
DEFAULT_BLUE='\033[0;34m'
DEFAULT_PURPLE='\033[0;35m'
DEFAULT_WHITE='\033[0;37m'
DEFAULT_NC='\033[0m' # No Color

# Default bold text
DEFAULT_BCYAN='\033[1;36m'
DEFAULT_BGREEN='\033[1;32m'
DEFAULT_BYELLOW='\033[1;33m'
DEFAULT_BRED='\033[1;31m'
DEFAULT_BBLUE='\033[1;34m'
DEFAULT_BPURPLE='\033[1;35m'
DEFAULT_BWHITE='\033[1;37m'

# Current color codes (will be updated based on theme)
CYAN=$DEFAULT_CYAN
GREEN=$DEFAULT_GREEN
YELLOW=$DEFAULT_YELLOW
RED=$DEFAULT_RED
BLUE=$DEFAULT_BLUE
PURPLE=$DEFAULT_PURPLE
WHITE=$DEFAULT_WHITE
NC=$DEFAULT_NC

# Current bold text
BCYAN=$DEFAULT_BCYAN
BGREEN=$DEFAULT_BGREEN
BYELLOW=$DEFAULT_BYELLOW
BRED=$DEFAULT_BRED
BBLUE=$DEFAULT_BBLUE
BPURPLE=$DEFAULT_BPURPLE
BWHITE=$DEFAULT_BWHITE

# Theme configuration file
THEME_CONFIG="/usr/local/bin/theme.conf"

# Function to save theme configuration
save_theme_config() {
    cat > "$THEME_CONFIG" << EOF
# Theme Configuration
# Version: 1.0.0
# Developer: SuperNinja

# Color codes
CYAN='$CYAN'
GREEN='$GREEN'
YELLOW='$YELLOW'
RED='$RED'
BLUE='$BLUE'
PURPLE='$PURPLE'
WHITE='$WHITE'
NC='$NC'

# Bold text
BCYAN='$BCYAN'
BGREEN='$BGREEN'
BYELLOW='$BYELLOW'
BRED='$BRED'
BBLUE='$BBLUE'
BPURPLE='$BPURPLE'
BWHITE='$BWHITE'

# Theme name
THEME_NAME='$1'
EOF
}

# Function to load theme configuration
load_theme_config() {
    if [ -f "$THEME_CONFIG" ]; then
        source "$THEME_CONFIG"
    else
        # Create default theme configuration if it doesn't exist
        save_theme_config "Default"
    fi
}

# Function to display banner
display_banner() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPURPLE}                    THEME MENU                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get current theme
    current_theme=$(grep "THEME_NAME" "$THEME_CONFIG" 2>/dev/null | cut -d "'" -f 2)
    if [ -z "$current_theme" ]; then
        current_theme="Default"
    fi
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYELLOW}Current Theme${NC}: ${GREEN}$current_theme${NC}                              ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
}

# Function to set blue theme
set_blue_theme() {
    # Set color codes
    CYAN='\033[0;36m'
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    RED='\033[0;31m'
    BLUE='\033[0;34m'
    PURPLE='\033[0;35m'
    WHITE='\033[0;37m'
    NC='\033[0m'
    
    # Set bold text
    BCYAN='\033[1;36m'
    BGREEN='\033[1;32m'
    BYELLOW='\033[1;33m'
    BRED='\033[1;31m'
    BBLUE='\033[1;34m'
    BPURPLE='\033[1;35m'
    BWHITE='\033[1;37m'
    
    # Save theme configuration
    save_theme_config "Blue"
    
    # Update main script
    update_main_script
    
    echo -e "${GREEN}Blue theme applied successfully!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to set green theme
set_green_theme() {
    # Set color codes
    CYAN='\033[0;32m'
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    RED='\033[0;31m'
    BLUE='\033[0;34m'
    PURPLE='\033[0;35m'
    WHITE='\033[0;37m'
    NC='\033[0m'
    
    # Set bold text
    BCYAN='\033[1;32m'
    BGREEN='\033[1;32m'
    BYELLOW='\033[1;33m'
    BRED='\033[1;31m'
    BBLUE='\033[1;34m'
    BPURPLE='\033[1;35m'
    BWHITE='\033[1;37m'
    
    # Save theme configuration
    save_theme_config "Green"
    
    # Update main script
    update_main_script
    
    echo -e "${GREEN}Green theme applied successfully!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to set purple theme
set_purple_theme() {
    # Set color codes
    CYAN='\033[0;35m'
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    RED='\033[0;31m'
    BLUE='\033[0;34m'
    PURPLE='\033[0;35m'
    WHITE='\033[0;37m'
    NC='\033[0m'
    
    # Set bold text
    BCYAN='\033[1;35m'
    BGREEN='\033[1;32m'
    BYELLOW='\033[1;33m'
    BRED='\033[1;31m'
    BBLUE='\033[1;34m'
    BPURPLE='\033[1;35m'
    BWHITE='\033[1;37m'
    
    # Save theme configuration
    save_theme_config "Purple"
    
    # Update main script
    update_main_script
    
    echo -e "${GREEN}Purple theme applied successfully!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to set red theme
set_red_theme() {
    # Set color codes
    CYAN='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    RED='\033[0;31m'
    BLUE='\033[0;34m'
    PURPLE='\033[0;35m'
    WHITE='\033[0;37m'
    NC='\033[0m'
    
    # Set bold text
    BCYAN='\033[1;31m'
    BGREEN='\033[1;32m'
    BYELLOW='\033[1;33m'
    BRED='\033[1;31m'
    BBLUE='\033[1;34m'
    BPURPLE='\033[1;35m'
    BWHITE='\033[1;37m'
    
    # Save theme configuration
    save_theme_config "Red"
    
    # Update main script
    update_main_script
    
    echo -e "${GREEN}Red theme applied successfully!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to set yellow theme
set_yellow_theme() {
    # Set color codes
    CYAN='\033[0;33m'
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    RED='\033[0;31m'
    BLUE='\033[0;34m'
    PURPLE='\033[0;35m'
    WHITE='\033[0;37m'
    NC='\033[0m'
    
    # Set bold text
    BCYAN='\033[1;33m'
    BGREEN='\033[1;32m'
    BYELLOW='\033[1;33m'
    BRED='\033[1;31m'
    BBLUE='\033[1;34m'
    BPURPLE='\033[1;35m'
    BWHITE='\033[1;37m'
    
    # Save theme configuration
    save_theme_config "Yellow"
    
    # Update main script
    update_main_script
    
    echo -e "${GREEN}Yellow theme applied successfully!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to update main script with new theme
update_main_script() {
    # Get main script path
    main_script="/usr/local/bin/vps"
    
    if [ -f "$main_script" ]; then
        # Create a temporary file
        tmp_file=$(mktemp)
        
        # Update color codes in main script
        sed -e "s/^RED=.*/RED='$RED'/g" \
            -e "s/^GREEN=.*/GREEN='$GREEN'/g" \
            -e "s/^YELLOW=.*/YELLOW='$YELLOW'/g" \
            -e "s/^BLUE=.*/BLUE='$BLUE'/g" \
            -e "s/^PURPLE=.*/PURPLE='$PURPLE'/g" \
            -e "s/^CYAN=.*/CYAN='$CYAN'/g" \
            -e "s/^LIGHT=.*/LIGHT='$WHITE'/g" \
            -e "s/^NC=.*/NC='$NC'/g" \
            -e "s/^BRed=.*/BRed='$BRED'/g" \
            -e "s/^BGreen=.*/BGreen='$BGREEN'/g" \
            -e "s/^BYellow=.*/BYellow='$BYELLOW'/g" \
            -e "s/^BBlue=.*/BBlue='$BBLUE'/g" \
            -e "s/^BPurple=.*/BPurple='$BPURPLE'/g" \
            -e "s/^BCyan=.*/BCyan='$BCYAN'/g" \
            -e "s/^BWhite=.*/BWhite='$BWHITE'/g" \
            "$main_script" > "$tmp_file"
        
        # Replace the original script with the updated one
        mv "$tmp_file" "$main_script"
        chmod +x "$main_script"
    fi
}

# Function to show theme menu
show_theme_menu() {
    # Load theme configuration
    load_theme_config
    
    # Display banner
    display_banner
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWHITE}[01]${NC} ${BYELLOW}BLUE THEME     ${BWHITE}[Menu]${CYAN} │${CYAN} │ ${BWHITE}[04]${NC} ${BYELLOW}RED THEME      ${BWHITE}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWHITE}[02]${NC} ${BYELLOW}GREEN THEME    ${BWHITE}[Menu]${CYAN} │${CYAN} │ ${BWHITE}[05]${NC} ${BYELLOW}YELLOW THEME   ${BWHITE}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWHITE}[03]${NC} ${BYELLOW}PURPLE THEME   ${BWHITE}[Menu]${CYAN} │${CYAN} │ ${BWHITE}[00]${NC} ${BYELLOW}GO BACK        ${BWHITE}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYELLOW}Select menu ${NC}: ${BWHITE}\c"
    read theme_option
    
    case $theme_option in
        1|01)
            set_blue_theme
            ;;
        2|02)
            set_green_theme
            ;;
        3|03)
            set_purple_theme
            ;;
        4|04)
            set_red_theme
            ;;
        5|05)
            set_yellow_theme
            ;;
        0|00)
            return 0
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
            sleep 2
            show_theme_menu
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
        blue)
            set_blue_theme
            ;;
        green)
            set_green_theme
            ;;
        purple)
            set_purple_theme
            ;;
        red)
            set_red_theme
            ;;
        yellow)
            set_yellow_theme
            ;;
        menu)
            show_theme_menu
            ;;
        *)
            show_theme_menu
            ;;
    esac
}

# Run main function with command line arguments
main "$@"
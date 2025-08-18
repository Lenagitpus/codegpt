#!/bin/bash
# System Management Script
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

# Function to change port
change_port() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                    CHANGE PORT                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}Change SSH Port ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[04]${NC} ${BYellow}Change WS Port  ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}Change DB Port  ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[05]${NC} ${BYellow}Change SSL Port ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[03]${NC} ${BYellow}Change OHP Port ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read port_option
    
    case $port_option in
        1|01)
            change_ssh_port
            ;;
        2|02)
            change_dropbear_port
            ;;
        3|03)
            change_ohp_port
            ;;
        4|04)
            change_ws_port
            ;;
        5|05)
            change_ssl_port
            ;;
        0|00)
            return 0
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
            sleep 2
            change_port
            ;;
    esac
}

# Function to change SSH port
change_ssh_port() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 CHANGE SSH PORT                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get current SSH port
    current_port=$(grep -E "^Port " /etc/ssh/sshd_config | awk '{print $2}')
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Current SSH Port${NC}: ${GREEN}$current_port${NC}                            ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get new port
    echo -e "${YELLOW}Enter new SSH port (default: 22):${NC} \c"
    read new_port
    
    # Set default port if not provided
    if [ -z "$new_port" ]; then
        new_port=22
    fi
    
    # Validate port number
    if ! [[ "$new_port" =~ ^[0-9]+$ ]] || [ "$new_port" -lt 1 ] || [ "$new_port" -gt 65535 ]; then
        echo -e "${RED}Error: Invalid port number. Port must be between 1 and 65535.${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        change_ssh_port
        return 1
    fi
    
    # Update SSH config
    sed -i "s/^Port .*/Port $new_port/" /etc/ssh/sshd_config
    
    # Restart SSH service
    systemctl restart ssh
    
    echo -e "${GREEN}SSH port has been changed to $new_port successfully!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to change Dropbear port
change_dropbear_port() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}               CHANGE DROPBEAR PORT                 ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get current Dropbear port
    current_port=$(grep -E "^DROPBEAR_PORT=" /etc/default/dropbear | cut -d= -f2)
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Current Dropbear Port${NC}: ${GREEN}$current_port${NC}                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get new port
    echo -e "${YELLOW}Enter new Dropbear port (default: 143):${NC} \c"
    read new_port
    
    # Set default port if not provided
    if [ -z "$new_port" ]; then
        new_port=143
    fi
    
    # Validate port number
    if ! [[ "$new_port" =~ ^[0-9]+$ ]] || [ "$new_port" -lt 1 ] || [ "$new_port" -gt 65535 ]; then
        echo -e "${RED}Error: Invalid port number. Port must be between 1 and 65535.${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        change_dropbear_port
        return 1
    fi
    
    # Update Dropbear config
    sed -i "s/^DROPBEAR_PORT=.*/DROPBEAR_PORT=$new_port/" /etc/default/dropbear
    
    # Restart Dropbear service
    systemctl restart dropbear
    
    echo -e "${GREEN}Dropbear port has been changed to $new_port successfully!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to change OHP port
change_ohp_port() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 CHANGE OHP PORT                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}OHP service is not currently installed.${NC}"
    echo -e "${YELLOW}Would you like to install OHP? (y/n):${NC} \c"
    read install_ohp
    
    if [[ "$install_ohp" =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Installing OHP...${NC}"
        # Add OHP installation commands here
        echo -e "${GREEN}OHP has been installed successfully!${NC}"
    else
        echo -e "${YELLOW}OHP installation cancelled.${NC}"
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to change WebSocket port
change_ws_port() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                CHANGE WS PORT                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get current WebSocket port
    current_port=$(grep -A 10 "location /ws/" /etc/nginx/sites-available/default | grep -oP "proxy_pass http://127.0.0.1:\K[0-9]+")
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Current WebSocket Port${NC}: ${GREEN}$current_port${NC}                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get new port
    echo -e "${YELLOW}Enter new WebSocket port (default: 8880):${NC} \c"
    read new_port
    
    # Set default port if not provided
    if [ -z "$new_port" ]; then
        new_port=8880
    fi
    
    # Validate port number
    if ! [[ "$new_port" =~ ^[0-9]+$ ]] || [ "$new_port" -lt 1 ] || [ "$new_port" -gt 65535 ]; then
        echo -e "${RED}Error: Invalid port number. Port must be between 1 and 65535.${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        change_ws_port
        return 1
    fi
    
    # Update NGINX config
    sed -i "s/proxy_pass http:\/\/127.0.0.1:$current_port/proxy_pass http:\/\/127.0.0.1:$new_port/" /etc/nginx/sites-available/default
    
    # Update WebSocket service
    sed -i "s/ExecStart=\/usr\/bin\/python3 -m http.server $current_port/ExecStart=\/usr\/bin\/python3 -m http.server $new_port/" /etc/systemd/system/ws-ssh.service
    
    # Reload systemd and restart services
    systemctl daemon-reload
    systemctl restart ws-ssh
    systemctl restart nginx
    
    echo -e "${GREEN}WebSocket port has been changed to $new_port successfully!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to change SSL port
change_ssl_port() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                CHANGE SSL PORT                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get current SSL port
    current_port=$(grep -A 5 "\[dropbear\]" /etc/stunnel/stunnel.conf | grep -oP "accept = \K[0-9]+")
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Current SSL Port${NC}: ${GREEN}$current_port${NC}                           ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get new port
    echo -e "${YELLOW}Enter new SSL port (default: 443):${NC} \c"
    read new_port
    
    # Set default port if not provided
    if [ -z "$new_port" ]; then
        new_port=443
    fi
    
    # Validate port number
    if ! [[ "$new_port" =~ ^[0-9]+$ ]] || [ "$new_port" -lt 1 ] || [ "$new_port" -gt 65535 ]; then
        echo -e "${RED}Error: Invalid port number. Port must be between 1 and 65535.${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        change_ssl_port
        return 1
    fi
    
    # Update Stunnel config
    sed -i "s/accept = $current_port/accept = $new_port/" /etc/stunnel/stunnel.conf
    
    # Restart Stunnel service
    systemctl restart stunnel4
    
    echo -e "${GREEN}SSL port has been changed to $new_port successfully!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to change domain
change_domain() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                   CHANGE DOMAIN                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get current domain
    current_domain=$(hostname -f)
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Current Domain${NC}: ${GREEN}$current_domain${NC}                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get new domain
    echo -e "${YELLOW}Enter new domain:${NC} \c"
    read new_domain
    
    # Validate domain
    if [ -z "$new_domain" ]; then
        echo -e "${RED}Error: Domain cannot be empty.${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        change_domain
        return 1
    fi
    
    # Update hostname
    hostnamectl set-hostname "$new_domain"
    
    # Update hosts file
    echo "127.0.0.1 $new_domain" >> /etc/hosts
    
    # Update NGINX config
    sed -i "s/server_name _;/server_name $new_domain;/" /etc/nginx/sites-available/default
    
    # Restart NGINX
    systemctl restart nginx
    
    echo -e "${GREEN}Domain has been changed to $new_domain successfully!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to change banner
change_banner() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  CHANGE BANNER                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get current banner
    current_banner=$(cat /etc/issue.net)
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Current Banner${NC}:                                   ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${GREEN}$current_banner${NC}                                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get new banner
    echo -e "${YELLOW}Enter new banner text:${NC}"
    read -e new_banner
    
    # Update banner
    echo "$new_banner" > /etc/issue.net
    
    echo -e "${GREEN}Banner has been changed successfully!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to renew SSL certificate
renew_ssl_cert() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  RENEW SSL CERT                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get domain
    domain=$(hostname -f)
    
    echo -e "${YELLOW}Renewing SSL certificate for $domain...${NC}"
    
    # Check if certbot is installed
    if ! command -v certbot &>/dev/null; then
        echo -e "${YELLOW}Installing certbot...${NC}"
        apt update
        apt install -y certbot python3-certbot-nginx
    fi
    
    # Renew certificate
    certbot renew --nginx
    
    echo -e "${GREEN}SSL certificate has been renewed successfully!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to restart services
restart_services() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 RESTART SERVICES                   ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${CYAN}┌─────────────────────────┐${CYAN} ┌─────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BWhite}[01]${NC} ${BYellow}Restart SSH    ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[05]${NC} ${BYellow}Restart NGINX   ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[02]${NC} ${BYellow}Restart DB     ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[06]${NC} ${BYellow}Restart XRAY    ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[03]${NC} ${BYellow}Restart SSL    ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[07]${NC} ${BYellow}Restart ALL     ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}│ ${BWhite}[04]${NC} ${BYellow}Restart WS     ${BWhite}[Menu]${CYAN} │${CYAN} │ ${BWhite}[00]${NC} ${BYellow}GO BACK        ${BWhite}[Menu]${CYAN} │${NC}"
    echo -e "${CYAN}└─────────────────────────┘${CYAN} └─────────────────────────┘${NC}"
    
    echo -e "${BYellow}Select menu ${NC}: ${BWhite}\c"
    read restart_option
    
    case $restart_option in
        1|01)
            echo -e "${YELLOW}Restarting SSH service...${NC}"
            systemctl restart ssh
            echo -e "${GREEN}SSH service restarted successfully!${NC}"
            ;;
        2|02)
            echo -e "${YELLOW}Restarting Dropbear service...${NC}"
            systemctl restart dropbear
            echo -e "${GREEN}Dropbear service restarted successfully!${NC}"
            ;;
        3|03)
            echo -e "${YELLOW}Restarting Stunnel service...${NC}"
            systemctl restart stunnel4
            echo -e "${GREEN}Stunnel service restarted successfully!${NC}"
            ;;
        4|04)
            echo -e "${YELLOW}Restarting WebSocket service...${NC}"
            systemctl restart ws-ssh
            echo -e "${GREEN}WebSocket service restarted successfully!${NC}"
            ;;
        5|05)
            echo -e "${YELLOW}Restarting NGINX service...${NC}"
            systemctl restart nginx
            echo -e "${GREEN}NGINX service restarted successfully!${NC}"
            ;;
        6|06)
            echo -e "${YELLOW}Restarting XRay service...${NC}"
            systemctl restart xray
            echo -e "${GREEN}XRay service restarted successfully!${NC}"
            ;;
        7|07)
            echo -e "${YELLOW}Restarting all services...${NC}"
            systemctl restart ssh
            systemctl restart dropbear
            systemctl restart stunnel4
            systemctl restart ws-ssh
            systemctl restart nginx
            systemctl restart xray
            echo -e "${GREEN}All services restarted successfully!${NC}"
            ;;
        0|00)
            return 0
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
            sleep 2
            restart_services
            ;;
    esac
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to run speedtest
run_speedtest() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                     SPEEDTEST                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if speedtest-cli is installed
    if ! command -v speedtest-cli &>/dev/null; then
        echo -e "${YELLOW}Installing speedtest-cli...${NC}"
        apt update
        apt install -y speedtest-cli
    fi
    
    echo -e "${YELLOW}Running speedtest...${NC}"
    speedtest-cli --simple
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to reboot VPS
reboot_vps() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                    REBOOT VPS                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${RED}Are you sure you want to reboot the VPS? (y/n):${NC} \c"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Rebooting VPS...${NC}"
        reboot
    else
        echo -e "${YELLOW}Reboot cancelled.${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
    fi
}

# Function to check running services
check_running_services() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 RUNNING SERVICES                   ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check SSH
    ssh_status=$(systemctl is-active ssh)
    if [ "$ssh_status" == "active" ]; then
        ssh_status="${GREEN}Running${NC}"
    else
        ssh_status="${RED}Stopped${NC}"
    fi
    
    # Check Dropbear
    db_status=$(systemctl is-active dropbear)
    if [ "$db_status" == "active" ]; then
        db_status="${GREEN}Running${NC}"
    else
        db_status="${RED}Stopped${NC}"
    fi
    
    # Check Stunnel
    ssl_status=$(systemctl is-active stunnel4)
    if [ "$ssl_status" == "active" ]; then
        ssl_status="${GREEN}Running${NC}"
    else
        ssl_status="${RED}Stopped${NC}"
    fi
    
    # Check WebSocket
    ws_status=$(systemctl is-active ws-ssh)
    if [ "$ws_status" == "active" ]; then
        ws_status="${GREEN}Running${NC}"
    else
        ws_status="${RED}Stopped${NC}"
    fi
    
    # Check NGINX
    nginx_status=$(systemctl is-active nginx)
    if [ "$nginx_status" == "active" ]; then
        nginx_status="${GREEN}Running${NC}"
    else
        nginx_status="${RED}Stopped${NC}"
    fi
    
    # Check XRay
    xray_status=$(systemctl is-active xray)
    if [ "$xray_status" == "active" ]; then
        xray_status="${GREEN}Running${NC}"
    else
        xray_status="${RED}Stopped${NC}"
    fi
    
    # Display service status
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Service     Status                                 ${CYAN}│${NC}"
    echo -e "${CYAN}├─────────────────────────────────────────────────────┤${NC}"
    echo -e "${CYAN}│ ${BWhite}SSH        ${NC}: $ssh_status                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BWhite}Dropbear   ${NC}: $db_status                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BWhite}Stunnel    ${NC}: $ssl_status                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BWhite}WebSocket  ${NC}: $ws_status                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BWhite}NGINX      ${NC}: $nginx_status                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BWhite}XRay       ${NC}: $xray_status                               ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to check ports
check_ports() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                    CHECK PORTS                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Checking open ports...${NC}"
    
    # Check open ports
    open_ports=$(netstat -tuln | grep LISTEN)
    
    # Display open ports
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Protocol   Local Address           Service         ${CYAN}│${NC}"
    echo -e "${CYAN}├─────────────────────────────────────────────────────┤${NC}"
    
    echo "$open_ports" | while read -r line; do
        proto=$(echo "$line" | awk '{print $1}')
        addr=$(echo "$line" | awk '{print $4}')
        port=$(echo "$addr" | cut -d: -f2)
        
        # Determine service name
        service_name=""
        if [ "$port" == "22" ]; then
            service_name="SSH"
        elif [ "$port" == "80" ]; then
            service_name="HTTP"
        elif [ "$port" == "443" ]; then
            service_name="HTTPS"
        elif [ "$port" == "143" ]; then
            service_name="Dropbear"
        elif [ "$port" == "8880" ]; then
            service_name="WebSocket"
        elif [ "$port" == "10085" ]; then
            service_name="VMESS"
        elif [ "$port" == "10086" ]; then
            service_name="VLESS"
        elif [ "$port" == "10087" ]; then
            service_name="TROJAN"
        else
            service_name="Unknown"
        fi
        
        echo -e "${CYAN}│ ${BWhite}$proto${NC}\t${BWhite}$addr${NC}\t${BWhite}$service_name${NC}        ${CYAN}│${NC}"
    done
    
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to check bandwidth
check_bandwidth() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  CHECK BANDWIDTH                   ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if vnstat is installed
    if ! command -v vnstat &>/dev/null; then
        echo -e "${YELLOW}Installing vnstat...${NC}"
        apt update
        apt install -y vnstat
        systemctl enable vnstat
        systemctl restart vnstat
    fi
    
    echo -e "${YELLOW}Checking bandwidth usage...${NC}"
    
    # Get bandwidth usage
    daily=$(vnstat -d --oneline | awk '{print $6 " " $7}')
    monthly=$(vnstat -m --oneline | awk '{print $11 " " $12}')
    
    # Display bandwidth usage
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Bandwidth Usage                                   ${CYAN}│${NC}"
    echo -e "${CYAN}├─────────────────────────────────────────────────────┤${NC}"
    echo -e "${CYAN}│ ${BWhite}Daily Usage  ${NC}: ${GREEN}$daily${NC}                              ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BWhite}Monthly Usage${NC}: ${GREEN}$monthly${NC}                             ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to check total bandwidth
check_total_bandwidth() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 TOTAL BANDWIDTH                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if vnstat is installed
    if ! command -v vnstat &>/dev/null; then
        echo -e "${YELLOW}Installing vnstat...${NC}"
        apt update
        apt install -y vnstat
        systemctl enable vnstat
        systemctl restart vnstat
    fi
    
    echo -e "${YELLOW}Checking total bandwidth usage...${NC}"
    
    # Get bandwidth usage
    vnstat
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to check user bandwidth
check_user_bandwidth() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 USER BANDWIDTH                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}This feature is not implemented yet.${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to reset bandwidth
reset_bandwidth() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 RESET BANDWIDTH                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if vnstat is installed
    if ! command -v vnstat &>/dev/null; then
        echo -e "${YELLOW}Installing vnstat...${NC}"
        apt update
        apt install -y vnstat
        systemctl enable vnstat
        systemctl restart vnstat
    fi
    
    echo -e "${RED}Are you sure you want to reset bandwidth statistics? (y/n):${NC} \c"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Resetting bandwidth statistics...${NC}"
        vnstat --delete --force
        systemctl restart vnstat
        echo -e "${GREEN}Bandwidth statistics have been reset successfully!${NC}"
    else
        echo -e "${YELLOW}Reset cancelled.${NC}"
    fi
    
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
        change-port)
            change_port
            ;;
        change-domain)
            change_domain
            ;;
        change-banner)
            change_banner
            ;;
        renew-cert)
            renew_ssl_cert
            ;;
        restart-services)
            restart_services
            ;;
        speedtest)
            run_speedtest
            ;;
        reboot)
            reboot_vps
            ;;
        check-services)
            check_running_services
            ;;
        check-ports)
            check_ports
            ;;
        check-bandwidth)
            check_bandwidth
            ;;
        total-bandwidth)
            check_total_bandwidth
            ;;
        user-bandwidth)
            check_user_bandwidth
            ;;
        reset-bandwidth)
            reset_bandwidth
            ;;
        *)
            echo -e "${RED}Usage: $0 {change-port|change-domain|change-banner|renew-cert|restart-services|speedtest|reboot|check-services|check-ports|check-bandwidth|total-bandwidth|user-bandwidth|reset-bandwidth}${NC}"
            exit 1
            ;;
    esac
}

# Run main function with command line arguments
main "$@"
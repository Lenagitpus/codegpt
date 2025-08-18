#!/bin/bash
# WebSocket Port Management Script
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

# WebSocket service file
WS_SERVICE="/etc/systemd/system/ws-ssh.service"

# NGINX config file
NGINX_CONFIG="/etc/nginx/sites-available/default"

# Function to change WebSocket port
change_ws_port() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                CHANGE WS PORT                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get current WebSocket port
    current_port=$(grep -A 10 "location /ws/" "$NGINX_CONFIG" | grep -oP "proxy_pass http://127.0.0.1:\K[0-9]+")
    
    if [ -z "$current_port" ]; then
        current_port=$(grep "ExecStart=" "$WS_SERVICE" | grep -oP "http.server \K[0-9]+")
    fi
    
    if [ -z "$current_port" ]; then
        current_port="8880"
    fi
    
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
    
    # Confirm change
    echo -e "${RED}Are you sure you want to change the WebSocket port to $new_port? (y/n):${NC} \c"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Changing WebSocket port to $new_port...${NC}"
        
        # Update NGINX config
        if grep -q "location /ws/" "$NGINX_CONFIG"; then
            sed -i "s/proxy_pass http:\/\/127.0.0.1:$current_port/proxy_pass http:\/\/127.0.0.1:$new_port/" "$NGINX_CONFIG"
        fi
        
        # Update all NGINX site configs
        for site_config in /etc/nginx/sites-available/*; do
            if grep -q "location /ws/" "$site_config"; then
                sed -i "s/proxy_pass http:\/\/127.0.0.1:$current_port/proxy_pass http:\/\/127.0.0.1:$new_port/" "$site_config"
            fi
        done
        
        # Update WebSocket service
        if [ -f "$WS_SERVICE" ]; then
            sed -i "s/ExecStart=\/usr\/bin\/python3 -m http.server $current_port/ExecStart=\/usr\/bin\/python3 -m http.server $new_port/" "$WS_SERVICE"
        else
            # Create WebSocket service if it doesn't exist
            cat > "$WS_SERVICE" << EOF
[Unit]
Description=SSH WebSocket Service
After=network.target

[Service]
Type=simple
User=root
ExecStart=/usr/bin/python3 -m http.server $new_port
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF
        fi
        
        # Reload systemd and restart services
        systemctl daemon-reload
        systemctl restart ws-ssh
        systemctl restart nginx
        
        echo -e "${GREEN}WebSocket port has been changed to $new_port successfully!${NC}"
    else
        echo -e "${YELLOW}WebSocket port change cancelled.${NC}"
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to check WebSocket port
check_ws_port() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 CHECK WS PORT                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get current WebSocket port
    current_port=$(grep -A 10 "location /ws/" "$NGINX_CONFIG" | grep -oP "proxy_pass http://127.0.0.1:\K[0-9]+")
    
    if [ -z "$current_port" ]; then
        current_port=$(grep "ExecStart=" "$WS_SERVICE" | grep -oP "http.server \K[0-9]+")
    fi
    
    if [ -z "$current_port" ]; then
        current_port="8880"
    fi
    
    # Check if WebSocket service is running
    ws_status=$(systemctl is-active ws-ssh)
    if [ "$ws_status" == "active" ]; then
        ws_status="${GREEN}Running${NC}"
    else
        ws_status="${RED}Stopped${NC}"
    fi
    
    # Check if port is open
    if netstat -tuln | grep -q ":$current_port "; then
        port_status="${GREEN}Open${NC}"
    else
        port_status="${RED}Closed${NC}"
    fi
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}WebSocket Port${NC}: ${GREEN}$current_port${NC}                              ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Service Status${NC}: $ws_status                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Port Status   ${NC}: $port_status                                ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to restart WebSocket service
restart_ws() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  RESTART WS                       ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Restarting WebSocket service...${NC}"
    
    # Check if WebSocket service exists
    if [ ! -f "$WS_SERVICE" ]; then
        # Get current WebSocket port
        current_port=$(grep -A 10 "location /ws/" "$NGINX_CONFIG" | grep -oP "proxy_pass http://127.0.0.1:\K[0-9]+")
        
        if [ -z "$current_port" ]; then
            current_port="8880"
        fi
        
        # Create WebSocket service
        cat > "$WS_SERVICE" << EOF
[Unit]
Description=SSH WebSocket Service
After=network.target

[Service]
Type=simple
User=root
ExecStart=/usr/bin/python3 -m http.server $current_port
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF
        
        # Enable WebSocket service
        systemctl daemon-reload
        systemctl enable ws-ssh
    fi
    
    # Restart WebSocket service
    systemctl restart ws-ssh
    
    # Check if restart was successful
    ws_status=$(systemctl is-active ws-ssh)
    if [ "$ws_status" == "active" ]; then
        echo -e "${GREEN}WebSocket service restarted successfully!${NC}"
    else
        echo -e "${RED}Failed to restart WebSocket service!${NC}"
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to configure WebSocket for OpenVPN
configure_ws_ovpn() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}              CONFIGURE WS FOR OVPN                 ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if OpenVPN is installed
    if ! command -v openvpn &>/dev/null; then
        echo -e "${RED}OpenVPN is not installed!${NC}"
        echo -e "${YELLOW}Would you like to install OpenVPN? (y/n):${NC} \c"
        read install_ovpn
        
        if [[ "$install_ovpn" =~ ^[Yy]$ ]]; then
            echo -e "${YELLOW}Installing OpenVPN...${NC}"
            apt update
            apt install -y openvpn easy-rsa
            echo -e "${GREEN}OpenVPN installed successfully!${NC}"
        else
            echo -e "${YELLOW}OpenVPN installation cancelled.${NC}"
            echo -e "${YELLOW}Press any key to continue...${NC}"
            read -n 1
            return 1
        fi
    fi
    
    # Get current WebSocket port
    current_port=$(grep -A 10 "location /ws/" "$NGINX_CONFIG" | grep -oP "proxy_pass http://127.0.0.1:\K[0-9]+")
    
    if [ -z "$current_port" ]; then
        current_port=$(grep "ExecStart=" "$WS_SERVICE" | grep -oP "http.server \K[0-9]+")
    fi
    
    if [ -z "$current_port" ]; then
        current_port="8880"
    fi
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Current WebSocket Port${NC}: ${GREEN}$current_port${NC}                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get OpenVPN port
    echo -e "${YELLOW}Enter OpenVPN port (default: 1194):${NC} \c"
    read ovpn_port
    
    # Set default port if not provided
    if [ -z "$ovpn_port" ]; then
        ovpn_port=1194
    fi
    
    # Validate port number
    if ! [[ "$ovpn_port" =~ ^[0-9]+$ ]] || [ "$ovpn_port" -lt 1 ] || [ "$ovpn_port" -gt 65535 ]; then
        echo -e "${RED}Error: Invalid port number. Port must be between 1 and 65535.${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        configure_ws_ovpn
        return 1
    fi
    
    # Confirm configuration
    echo -e "${RED}Are you sure you want to configure WebSocket for OpenVPN on port $ovpn_port? (y/n):${NC} \c"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Configuring WebSocket for OpenVPN...${NC}"
        
        # Create OpenVPN WebSocket configuration
        mkdir -p /etc/openvpn/ws
        
        # Create OpenVPN server configuration
        cat > /etc/openvpn/ws/server.conf << EOF
port $ovpn_port
proto tcp
dev tun
ca ca.crt
cert server.crt
key server.key
dh dh2048.pem
server 10.8.0.0 255.255.255.0
ifconfig-pool-persist ipp.txt
push "redirect-gateway def1 bypass-dhcp"
push "dhcp-option DNS 8.8.8.8"
push "dhcp-option DNS 8.8.4.4"
keepalive 10 120
cipher AES-256-CBC
user nobody
group nogroup
persist-key
persist-tun
status openvpn-status.log
verb 3
EOF
        
        # Create OpenVPN client configuration
        cat > /etc/openvpn/ws/client.ovpn << EOF
client
dev tun
proto tcp
remote [SERVER_IP] $ovpn_port
resolv-retry infinite
nobind
persist-key
persist-tun
remote-cert-tls server
cipher AES-256-CBC
verb 3
EOF
        
        # Update NGINX configuration for WebSocket OpenVPN
        if grep -q "location /ovpn/" "$NGINX_CONFIG"; then
            sed -i "s/proxy_pass http:\/\/127.0.0.1:[0-9]\+;/proxy_pass http:\/\/127.0.0.1:$ovpn_port;/" "$NGINX_CONFIG"
        else
            # Add OpenVPN WebSocket location to NGINX config
            sed -i "/location \/ws\//a \\\n    location \/ovpn\/ {\n        proxy_redirect off;\n        proxy_pass http:\/\/127.0.0.1:$ovpn_port;\n        proxy_http_version 1.1;\n        proxy_set_header Upgrade \$http_upgrade;\n        proxy_set_header Connection &quot;upgrade&quot;;\n        proxy_set_header Host \$http_host;\n    }" "$NGINX_CONFIG"
        fi
        
        # Restart NGINX
        systemctl restart nginx
        
        echo -e "${GREEN}WebSocket for OpenVPN configured successfully!${NC}"
        echo -e "${GREEN}OpenVPN server configuration: /etc/openvpn/ws/server.conf${NC}"
        echo -e "${GREEN}OpenVPN client configuration: /etc/openvpn/ws/client.ovpn${NC}"
        echo -e "${YELLOW}Note: You need to generate OpenVPN certificates and keys to use this configuration.${NC}"
    else
        echo -e "${YELLOW}WebSocket OpenVPN configuration cancelled.${NC}"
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
        change)
            change_ws_port
            ;;
        check)
            check_ws_port
            ;;
        restart)
            restart_ws
            ;;
        ovpn)
            configure_ws_ovpn
            ;;
        *)
            echo -e "${RED}Usage: $0 {change|check|restart|ovpn}${NC}"
            exit 1
            ;;
    esac
}

# Run main function with command line arguments
main "$@"
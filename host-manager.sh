#!/bin/bash
# Host Management Script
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
    
    # Confirm change
    echo -e "${RED}Are you sure you want to change the domain to $new_domain? (y/n):${NC} \c"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Changing domain to $new_domain...${NC}"
        
        # Update hostname
        hostnamectl set-hostname "$new_domain"
        
        # Update hosts file
        echo "127.0.0.1 $new_domain" >> /etc/hosts
        
        # Update NGINX config
        sed -i "s/server_name _;/server_name $new_domain;/" /etc/nginx/sites-available/default
        
        # Update XRay config if it exists
        if [ -f "/usr/local/etc/xray/config.json" ]; then
            # Create a temporary file
            tmp_file=$(mktemp)
            
            # Update domain in XRay config
            jq --arg domain "$new_domain" '(.inbounds[] | select(.streamSettings.wsSettings) | .streamSettings.wsSettings.headers.Host) = $domain' "/usr/local/etc/xray/config.json" > "$tmp_file"
            
            # Replace the original config with the updated one
            mv "$tmp_file" "/usr/local/etc/xray/config.json"
        fi
        
        # Restart services
        systemctl restart nginx
        systemctl restart xray
        
        # Create domain-specific configurations
        create_domain_configs "$new_domain"
        
        echo -e "${GREEN}Domain has been changed to $new_domain successfully!${NC}"
    else
        echo -e "${YELLOW}Domain change cancelled.${NC}"
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to add domain
add_domain() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                    ADD DOMAIN                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get current domain
    current_domain=$(hostname -f)
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Current Domain${NC}: ${GREEN}$current_domain${NC}                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get new domain
    echo -e "${YELLOW}Enter additional domain:${NC} \c"
    read new_domain
    
    # Validate domain
    if [ -z "$new_domain" ]; then
        echo -e "${RED}Error: Domain cannot be empty.${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        add_domain
        return 1
    fi
    
    # Confirm addition
    echo -e "${RED}Are you sure you want to add the domain $new_domain? (y/n):${NC} \c"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Adding domain $new_domain...${NC}"
        
        # Update hosts file
        echo "127.0.0.1 $new_domain" >> /etc/hosts
        
        # Update NGINX config
        # Create a new server block for the additional domain
        cat > "/etc/nginx/sites-available/$new_domain" << EOF
server {
    listen 80;
    listen [::]:80;
    
    server_name $new_domain;
    
    root /var/www/html;
    index index.html index.htm index.nginx-debian.html;
    
    location / {
        try_files \$uri \$uri/ =404;
    }
    
    location /ws/ {
        proxy_redirect off;
        proxy_pass http://127.0.0.1:8880;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$http_host;
    }
    
    location /vmess {
        proxy_redirect off;
        proxy_pass http://127.0.0.1:10085;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$http_host;
    }
    
    location /vless {
        proxy_redirect off;
        proxy_pass http://127.0.0.1:10086;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$http_host;
    }
    
    location /trojan {
        proxy_redirect off;
        proxy_pass http://127.0.0.1:10087;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$http_host;
    }
}
EOF
        
        # Create a symbolic link to enable the site
        ln -sf "/etc/nginx/sites-available/$new_domain" "/etc/nginx/sites-enabled/"
        
        # Restart NGINX
        systemctl restart nginx
        
        # Create domain-specific configurations
        create_domain_configs "$new_domain"
        
        echo -e "${GREEN}Domain $new_domain has been added successfully!${NC}"
    else
        echo -e "${YELLOW}Domain addition cancelled.${NC}"
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to create domain-specific configurations
create_domain_configs() {
    local domain=$1
    local hostname=$(echo "$domain" | cut -d. -f1)
    local domain_suffix=$(echo "$domain" | cut -d. -f2-)
    
    # Create domain variants
    local ws_domain="ws-$hostname.$domain_suffix"
    local flare_domain="flare-$hostname.$domain_suffix"
    local ns_domain="ns-$hostname.$domain_suffix"
    
    # Add domain variants to hosts file
    echo "127.0.0.1 $ws_domain" >> /etc/hosts
    echo "127.0.0.1 $flare_domain" >> /etc/hosts
    echo "127.0.0.1 $ns_domain" >> /etc/hosts
    
    # Create NGINX configurations for domain variants
    # WebSocket domain
    cat > "/etc/nginx/sites-available/$ws_domain" << EOF
server {
    listen 80;
    listen [::]:80;
    
    server_name $ws_domain;
    
    root /var/www/html;
    index index.html index.htm index.nginx-debian.html;
    
    location / {
        try_files \$uri \$uri/ =404;
    }
    
    location /ws/ {
        proxy_redirect off;
        proxy_pass http://127.0.0.1:8880;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$http_host;
    }
}
EOF
    
    # Cloudflare domain
    cat > "/etc/nginx/sites-available/$flare_domain" << EOF
server {
    listen 80;
    listen [::]:80;
    
    server_name $flare_domain;
    
    root /var/www/html;
    index index.html index.htm index.nginx-debian.html;
    
    location / {
        try_files \$uri \$uri/ =404;
    }
    
    location /vmess {
        proxy_redirect off;
        proxy_pass http://127.0.0.1:10085;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$http_host;
    }
    
    location /vless {
        proxy_redirect off;
        proxy_pass http://127.0.0.1:10086;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$http_host;
    }
    
    location /trojan {
        proxy_redirect off;
        proxy_pass http://127.0.0.1:10087;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$http_host;
    }
}
EOF
    
    # Nameserver domain
    cat > "/etc/nginx/sites-available/$ns_domain" << EOF
server {
    listen 80;
    listen [::]:80;
    
    server_name $ns_domain;
    
    root /var/www/html;
    index index.html index.htm index.nginx-debian.html;
    
    location / {
        try_files \$uri \$uri/ =404;
    }
}
EOF
    
    # Create symbolic links to enable the sites
    ln -sf "/etc/nginx/sites-available/$ws_domain" "/etc/nginx/sites-enabled/"
    ln -sf "/etc/nginx/sites-available/$flare_domain" "/etc/nginx/sites-enabled/"
    ln -sf "/etc/nginx/sites-available/$ns_domain" "/etc/nginx/sites-enabled/"
    
    # Restart NGINX
    systemctl restart nginx
}

# Function to renew SSL certificate
renew_ssl_cert() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                  RENEW SSL CERT                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if certbot is installed
    if ! command -v certbot &>/dev/null; then
        echo -e "${YELLOW}Installing certbot...${NC}"
        apt update
        apt install -y certbot python3-certbot-nginx
    fi
    
    # Get list of domains
    echo -e "${YELLOW}Getting list of domains...${NC}"
    domains=$(ls -1 /etc/nginx/sites-enabled/ | grep -v "default")
    
    if [ -z "$domains" ]; then
        echo -e "${RED}No domains found!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Available Domains:${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}├─────────────────────────────────────────────────────┤${NC}"
    
    # Display available domains
    i=1
    for domain in $domains; do
        echo -e "${CYAN}│ ${BWhite}[$i]${NC} ${GREEN}$domain${NC}                                ${CYAN}│${NC}"
        i=$((i+1))
    done
    
    echo -e "${CYAN}│ ${BWhite}[$i]${NC} ${GREEN}All Domains${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BWhite}[0]${NC} ${GREEN}Cancel${NC}                                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Ask user to select a domain
    echo -e "${YELLOW}Enter the number of the domain to renew SSL certificate:${NC} \c"
    read domain_number
    
    # Check if user wants to cancel
    if [ "$domain_number" == "0" ]; then
        echo -e "${YELLOW}SSL certificate renewal cancelled.${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 0
    fi
    
    # Validate domain number
    if ! [[ "$domain_number" =~ ^[0-9]+$ ]] || [ "$domain_number" -lt 1 ] || [ "$domain_number" -gt $i ]; then
        echo -e "${RED}Error: Invalid domain number!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        renew_ssl_cert
        return 1
    fi
    
    # Check if user selected "All Domains"
    if [ "$domain_number" == "$i" ]; then
        echo -e "${YELLOW}Renewing SSL certificates for all domains...${NC}"
        certbot renew --nginx
    else
        # Get selected domain
        selected_domain=$(ls -1 /etc/nginx/sites-enabled/ | grep -v "default" | sed -n "${domain_number}p")
        
        echo -e "${YELLOW}Renewing SSL certificate for $selected_domain...${NC}"
        certbot --nginx -d "$selected_domain"
    fi
    
    echo -e "${GREEN}SSL certificate renewal completed!${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to list domains
list_domains() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                   LIST DOMAINS                     ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get list of domains
    echo -e "${YELLOW}Getting list of domains...${NC}"
    domains=$(ls -1 /etc/nginx/sites-enabled/)
    
    if [ -z "$domains" ]; then
        echo -e "${RED}No domains found!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Configured Domains:${NC}                              ${CYAN}│${NC}"
    echo -e "${CYAN}├─────────────────────────────────────────────────────┤${NC}"
    
    # Display domains
    for domain in $domains; do
        echo -e "${CYAN}│ ${GREEN}$domain${NC}                                ${CYAN}│${NC}"
    done
    
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to delete domain
delete_domain() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                   DELETE DOMAIN                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Get list of domains
    echo -e "${YELLOW}Getting list of domains...${NC}"
    domains=$(ls -1 /etc/nginx/sites-enabled/ | grep -v "default")
    
    if [ -z "$domains" ]; then
        echo -e "${RED}No domains found!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Available Domains:${NC}                               ${CYAN}│${NC}"
    echo -e "${CYAN}├─────────────────────────────────────────────────────┤${NC}"
    
    # Display available domains
    i=1
    for domain in $domains; do
        echo -e "${CYAN}│ ${BWhite}[$i]${NC} ${GREEN}$domain${NC}                                ${CYAN}│${NC}"
        i=$((i+1))
    done
    
    echo -e "${CYAN}│ ${BWhite}[0]${NC} ${GREEN}Cancel${NC}                                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Ask user to select a domain
    echo -e "${YELLOW}Enter the number of the domain to delete:${NC} \c"
    read domain_number
    
    # Check if user wants to cancel
    if [ "$domain_number" == "0" ]; then
        echo -e "${YELLOW}Domain deletion cancelled.${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 0
    fi
    
    # Validate domain number
    if ! [[ "$domain_number" =~ ^[0-9]+$ ]] || [ "$domain_number" -lt 1 ] || [ "$domain_number" -gt $((i-1)) ]; then
        echo -e "${RED}Error: Invalid domain number!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        delete_domain
        return 1
    fi
    
    # Get selected domain
    selected_domain=$(ls -1 /etc/nginx/sites-enabled/ | grep -v "default" | sed -n "${domain_number}p")
    
    # Confirm deletion
    echo -e "${RED}Are you sure you want to delete the domain $selected_domain? (y/n):${NC} \c"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Deleting domain $selected_domain...${NC}"
        
        # Remove NGINX configurations
        rm -f "/etc/nginx/sites-enabled/$selected_domain"
        rm -f "/etc/nginx/sites-available/$selected_domain"
        
        # Remove from hosts file
        sed -i "/127.0.0.1 $selected_domain/d" /etc/hosts
        
        # Restart NGINX
        systemctl restart nginx
        
        echo -e "${GREEN}Domain $selected_domain has been deleted successfully!${NC}"
    else
        echo -e "${YELLOW}Domain deletion cancelled.${NC}"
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
    
    # Check if jq is installed
    if ! command -v jq &>/dev/null; then
        echo -e "${YELLOW}Installing jq...${NC}"
        apt update
        apt install -y jq
    fi
    
    # Process command line arguments
    case "$1" in
        change-domain)
            change_domain
            ;;
        add-domain)
            add_domain
            ;;
        renew-cert)
            renew_ssl_cert
            ;;
        list-domains)
            list_domains
            ;;
        delete-domain)
            delete_domain
            ;;
        *)
            echo -e "${RED}Usage: $0 {change-domain|add-domain|renew-cert|list-domains|delete-domain}${NC}"
            exit 1
            ;;
    esac
}

# Run main function with command line arguments
main "$@"
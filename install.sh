#!/bin/bash
# VPS Management Script Installation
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
    echo -e "${CYAN}│${BPurple}              VPS MANAGEMENT INSTALLATION            ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
}

# Check if script is run as root
check_root() {
    if [ "$(id -u)" != "0" ]; then
        echo -e "${RED}Error: This script must be run as root!${NC}"
        exit 1
    fi
}

# Function to update system
update_system() {
    echo -e "${YELLOW}Updating system packages...${NC}"
    apt update -y
    apt upgrade -y
    apt dist-upgrade -y
    apt autoremove -y
    apt clean
    echo -e "${GREEN}System updated successfully!${NC}"
}

# Function to install required packages
install_packages() {
    echo -e "${YELLOW}Installing required packages...${NC}"
    apt install -y curl wget net-tools unzip socat git cron bash-completion ntpdate chrony jq openvpn easy-rsa python3-certbot-nginx
    apt install -y nginx nginx-extras
    apt install -y dropbear stunnel4
    echo -e "${GREEN}Required packages installed successfully!${NC}"
}

# Function to setup timezone
setup_timezone() {
    echo -e "${YELLOW}Setting up timezone...${NC}"
    ln -sf /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
    chronyc sourcestats -v
    chronyc tracking -v
    echo -e "${GREEN}Timezone set to Asia/Jakarta!${NC}"
}

# Function to disable IPv6
disable_ipv6() {
    echo -e "${YELLOW}Disabling IPv6...${NC}"
    sysctl -w net.ipv6.conf.all.disable_ipv6=1
    sysctl -w net.ipv6.conf.default.disable_ipv6=1
    echo "net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1" > /etc/sysctl.d/99-disable-ipv6.conf
    sysctl -p
    echo -e "${GREEN}IPv6 disabled successfully!${NC}"
}

# Function to setup SSH
setup_ssh() {
    echo -e "${YELLOW}Setting up SSH...${NC}"
    # Backup original SSH config
    cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
    
    # Configure SSH to allow password authentication and root login
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/g' /etc/ssh/sshd_config
    sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/g' /etc/ssh/sshd_config
    sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/g' /etc/ssh/sshd_config
    
    # Configure SSH to listen on ports 22, 80, 143, and 443
    echo "Port 22
Port 80
Port 143
Port 443" > /etc/ssh/sshd_config.d/custom-ports.conf
    
    # Restart SSH service
    systemctl restart ssh
    echo -e "${GREEN}SSH setup completed successfully!${NC}"
}

# Function to setup Dropbear
setup_dropbear() {
    echo -e "${YELLOW}Setting up Dropbear...${NC}"
    # Backup original Dropbear config
    if [ -f /etc/default/dropbear ]; then
        cp /etc/default/dropbear /etc/default/dropbear.bak
    fi
    
    # Configure Dropbear
    cat > /etc/default/dropbear << EOF
# Dropbear configuration
NO_START=0
DROPBEAR_PORT=143
DROPBEAR_EXTRA_ARGS="-p 80 -p 443"
DROPBEAR_BANNER="/etc/issue.net"
DROPBEAR_RECEIVE_WINDOW=65536
EOF
    
    # Create banner
    echo "Welcome to SuperNinja VPS" > /etc/issue.net
    
    # Restart Dropbear service
    systemctl restart dropbear
    echo -e "${GREEN}Dropbear setup completed successfully!${NC}"
}

# Function to setup Stunnel
setup_stunnel() {
    echo -e "${YELLOW}Setting up Stunnel...${NC}"
    # Create Stunnel certificate
    mkdir -p /etc/stunnel
    openssl req -new -newkey rsa:2048 -days 3650 -nodes -x509 \
        -subj "/C=ID/ST=Jakarta/L=Jakarta/O=SuperNinja/OU=VPS/CN=superninja.com" \
        -keyout /etc/stunnel/stunnel.key -out /etc/stunnel/stunnel.crt
    
    # Combine key and certificate
    cat /etc/stunnel/stunnel.key /etc/stunnel/stunnel.crt > /etc/stunnel/stunnel.pem
    
    # Configure Stunnel
    cat > /etc/stunnel/stunnel.conf << EOF
cert = /etc/stunnel/stunnel.pem
client = no
socket = l:TCP_NODELAY=1
socket = r:TCP_NODELAY=1

[dropbear]
accept = 443
connect = 127.0.0.1:143

[openssh]
accept = 777
connect = 127.0.0.1:22

[openvpn]
accept = 442
connect = 127.0.0.1:1194
EOF
    
    # Enable Stunnel service
    sed -i 's/ENABLED=0/ENABLED=1/g' /etc/default/stunnel4
    
    # Restart Stunnel service
    systemctl restart stunnel4
    echo -e "${GREEN}Stunnel setup completed successfully!${NC}"
}

# Function to setup NGINX
setup_nginx() {
    echo -e "${YELLOW}Setting up NGINX...${NC}"
    # Backup original NGINX config
    if [ -f /etc/nginx/nginx.conf ]; then
        cp /etc/nginx/nginx.conf /etc/nginx/nginx.conf.bak
    fi
    
    # Configure NGINX
    cat > /etc/nginx/nginx.conf << EOF
user www-data;
worker_processes auto;
pid /run/nginx.pid;
include /etc/nginx/modules-enabled/*.conf;

events {
    worker_connections 768;
    multi_accept on;
}

http {
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;
    types_hash_max_size 2048;
    server_tokens off;

    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers on;

    access_log /var/log/nginx/access.log;
    error_log /var/log/nginx/error.log;

    gzip on;

    include /etc/nginx/conf.d/*.conf;
    include /etc/nginx/sites-enabled/*;
}
EOF
    
    # Create default server block
    cat > /etc/nginx/sites-available/default << EOF
server {
    listen 80;
    listen [::]:80;
    
    root /var/www/html;
    index index.html index.htm index.nginx-debian.html;
    
    server_name _;
    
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
    
    # Create HTML welcome page
    cat > /var/www/html/index.html << EOF
<!DOCTYPE html>
<html>
<head>
    <title>Welcome to SuperNinja VPS</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f0f0f0;
            color: #333;
            text-align: center;
            padding: 50px;
        }
        .container {
            max-width: 800px;
            margin: 0 auto;
            background-color: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 0 10px rgba(0,0,0,0.1);
        }
        h1 {
            color: #0088cc;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>Welcome to SuperNinja VPS</h1>
        <p>Your server is running successfully!</p>
        <p>Powered by SuperNinja VPS Management Script</p>
    </div>
</body>
</html>
EOF
    
    # Enable and restart NGINX
    systemctl enable nginx
    systemctl restart nginx
    echo -e "${GREEN}NGINX setup completed successfully!${NC}"
}

# Function to setup SSH WebSocket
setup_ssh_websocket() {
    echo -e "${YELLOW}Setting up SSH WebSocket...${NC}"
    # Create SSH WebSocket service
    cat > /etc/systemd/system/ws-ssh.service << EOF
[Unit]
Description=SSH WebSocket Service
After=network.target

[Service]
Type=simple
User=root
ExecStart=/usr/bin/python3 -m http.server 8880
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF
    
    # Enable and start SSH WebSocket service
    systemctl enable ws-ssh
    systemctl start ws-ssh
    echo -e "${GREEN}SSH WebSocket setup completed successfully!${NC}"
}

# Function to setup XRay
setup_xray() {
    echo -e "${YELLOW}Setting up XRay...${NC}"
    # Download and install XRay
    bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
    
    # Configure XRay
    cat > /usr/local/etc/xray/config.json << EOF
{
  "log": {
    "loglevel": "warning"
  },
  "inbounds": [
    {
      "port": 10085,
      "protocol": "vmess",
      "settings": {
        "clients": []
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": {
          "path": "/vmess"
        }
      }
    },
    {
      "port": 10086,
      "protocol": "vless",
      "settings": {
        "clients": [],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": {
          "path": "/vless"
        }
      }
    },
    {
      "port": 10087,
      "protocol": "trojan",
      "settings": {
        "clients": []
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": {
          "path": "/trojan"
        }
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom"
    }
  ]
}
EOF
    
    # Update NGINX configuration for XRay
    cat > /etc/nginx/conf.d/xray.conf << EOF
server {
    listen 80;
    listen [::]:80;
    
    server_name ws-*.* flare-*.* ns-*.*;
    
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
    
    # Restart NGINX and XRay
    systemctl restart nginx
    systemctl restart xray
    echo -e "${GREEN}XRay setup completed successfully!${NC}"
}

# Function to setup Cloudflare support
setup_cloudflare() {
    echo -e "${YELLOW}Setting up Cloudflare support...${NC}"
    # Create Cloudflare configuration for NGINX
    cat > /etc/nginx/conf.d/cloudflare.conf << EOF
# Cloudflare IP ranges
# IPv4
set_real_ip_from 173.245.48.0/20;
set_real_ip_from 103.21.244.0/22;
set_real_ip_from 103.22.200.0/22;
set_real_ip_from 103.31.4.0/22;
set_real_ip_from 141.101.64.0/18;
set_real_ip_from 108.162.192.0/18;
set_real_ip_from 190.93.240.0/20;
set_real_ip_from 188.114.96.0/20;
set_real_ip_from 197.234.240.0/22;
set_real_ip_from 198.41.128.0/17;
set_real_ip_from 162.158.0.0/15;
set_real_ip_from 104.16.0.0/13;
set_real_ip_from 104.24.0.0/14;
set_real_ip_from 172.64.0.0/13;
set_real_ip_from 131.0.72.0/22;

# IPv6
set_real_ip_from 2400:cb00::/32;
set_real_ip_from 2606:4700::/32;
set_real_ip_from 2803:f800::/32;
set_real_ip_from 2405:b500::/32;
set_real_ip_from 2405:8100::/32;
set_real_ip_from 2a06:98c0::/29;
set_real_ip_from 2c0f:f248::/32;

real_ip_header CF-Connecting-IP;
EOF
    
    # Restart NGINX
    systemctl restart nginx
    echo -e "${GREEN}Cloudflare support setup completed successfully!${NC}"
}

# Function to setup automatic reboot
setup_autoreboot() {
    echo -e "${YELLOW}Setting up automatic reboot...${NC}"
    # Configure cron to reboot at 2 AM
    echo "0 2 * * * root /sbin/reboot" > /etc/cron.d/autoreboot
    chmod +x /etc/cron.d/autoreboot
    echo -e "${GREEN}Automatic reboot setup completed successfully!${NC}"
}

# Function to setup bandwidth monitoring
setup_bandwidth_monitoring() {
    echo -e "${YELLOW}Setting up bandwidth monitoring...${NC}"
    # Install vnstat
    apt install -y vnstat
    
    # Configure vnstat
    systemctl enable vnstat
    systemctl restart vnstat
    echo -e "${GREEN}Bandwidth monitoring setup completed successfully!${NC}"
}

# Function to finalize installation
finalize_installation() {
    echo -e "${YELLOW}Finalizing installation...${NC}"
    # Make setup.sh executable
    chmod +x /usr/local/bin/vps
    
    # Create symbolic link
    ln -sf /usr/local/bin/vps /usr/bin/vps
    
    # Create version file
    echo "1.0.0" > /usr/local/bin/version
    
    # Create installation complete marker
    touch /usr/local/bin/.installed
    
    echo -e "${GREEN}Installation completed successfully!${NC}"
}

# Main installation function
install_script() {
    display_banner
    check_root
    
    echo -e "${YELLOW}Starting installation...${NC}"
    sleep 2
    
    update_system
    install_packages
    setup_timezone
    disable_ipv6
    setup_ssh
    setup_dropbear
    setup_stunnel
    setup_nginx
    setup_ssh_websocket
    setup_xray
    setup_cloudflare
    setup_autoreboot
    setup_bandwidth_monitoring
    
    # Copy setup.sh to /usr/local/bin/vps
    cp setup.sh /usr/local/bin/vps
    
    finalize_installation
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}          INSTALLATION COMPLETED SUCCESSFULLY         ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    echo -e "${YELLOW}You can now run the script by typing:${NC} ${GREEN}vps${NC}"
    echo -e "${YELLOW}or by running:${NC} ${GREEN}bash /usr/local/bin/vps${NC}"
    
    # Ask if user wants to reboot
    echo -e "${YELLOW}Do you want to reboot now? (y/n):${NC} \c"
    read reboot_option
    
    if [[ "$reboot_option" =~ ^[Yy]$ ]]; then
        echo -e "${GREEN}Rebooting...${NC}"
        reboot
    else
        echo -e "${GREEN}Installation completed. Please reboot manually later.${NC}"
    fi
}

# Run installation
install_script
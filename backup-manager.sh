#!/bin/bash
# Backup Management Script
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

# Backup directory
BACKUP_DIR="/root/backup"

# Date format for backup files
DATE=$(date +"%Y-%m-%d")

# Function to backup VPS
backup_vps() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                    BACKUP VPS                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Create backup directory if it doesn't exist
    mkdir -p "$BACKUP_DIR"
    
    # Create temporary directory for backup files
    tmp_dir=$(mktemp -d)
    
    echo -e "${YELLOW}Creating backup...${NC}"
    
    # Backup SSH users
    echo -e "${YELLOW}Backing up SSH users...${NC}"
    awk -F: '$3 >= 1000 && $3 != 65534 {print $1}' /etc/passwd | grep -v "nobody" > "$tmp_dir/ssh_users.txt"
    
    # Backup SSH user details
    for user in $(cat "$tmp_dir/ssh_users.txt"); do
        expiry=$(chage -l "$user" | grep "Account expires" | awk -F: '{print $2}' | sed 's/^ *//')
        echo "$user:$expiry" >> "$tmp_dir/ssh_user_details.txt"
    done
    
    # Backup XRay configuration
    echo -e "${YELLOW}Backing up XRay configuration...${NC}"
    if [ -f "/usr/local/etc/xray/config.json" ]; then
        cp "/usr/local/etc/xray/config.json" "$tmp_dir/xray_config.json"
    fi
    
    # Backup VMESS users
    echo -e "${YELLOW}Backing up VMESS users...${NC}"
    if [ -d "/etc/xray/vmess" ]; then
        cp -r "/etc/xray/vmess" "$tmp_dir/"
    fi
    
    # Backup VLESS users
    echo -e "${YELLOW}Backing up VLESS users...${NC}"
    if [ -d "/etc/xray/vless" ]; then
        cp -r "/etc/xray/vless" "$tmp_dir/"
    fi
    
    # Backup TROJAN users
    echo -e "${YELLOW}Backing up TROJAN users...${NC}"
    if [ -d "/etc/xray/trojan" ]; then
        cp -r "/etc/xray/trojan" "$tmp_dir/"
    fi
    
    # Backup NGINX configuration
    echo -e "${YELLOW}Backing up NGINX configuration...${NC}"
    if [ -d "/etc/nginx" ]; then
        cp -r "/etc/nginx/sites-available" "$tmp_dir/"
        cp -r "/etc/nginx/sites-enabled" "$tmp_dir/"
        cp "/etc/nginx/nginx.conf" "$tmp_dir/nginx.conf"
    fi
    
    # Backup Stunnel configuration
    echo -e "${YELLOW}Backing up Stunnel configuration...${NC}"
    if [ -f "/etc/stunnel/stunnel.conf" ]; then
        cp "/etc/stunnel/stunnel.conf" "$tmp_dir/stunnel.conf"
    fi
    
    # Backup Dropbear configuration
    echo -e "${YELLOW}Backing up Dropbear configuration...${NC}"
    if [ -f "/etc/default/dropbear" ]; then
        cp "/etc/default/dropbear" "$tmp_dir/dropbear"
    fi
    
    # Backup SSH configuration
    echo -e "${YELLOW}Backing up SSH configuration...${NC}"
    if [ -f "/etc/ssh/sshd_config" ]; then
        cp "/etc/ssh/sshd_config" "$tmp_dir/sshd_config"
    fi
    
    # Backup WebSocket configuration
    echo -e "${YELLOW}Backing up WebSocket configuration...${NC}"
    if [ -f "/etc/systemd/system/ws-ssh.service" ]; then
        cp "/etc/systemd/system/ws-ssh.service" "$tmp_dir/ws-ssh.service"
    fi
    
    # Backup banner
    echo -e "${YELLOW}Backing up banner...${NC}"
    if [ -f "/etc/issue.net" ]; then
        cp "/etc/issue.net" "$tmp_dir/issue.net"
    fi
    
    # Create backup archive
    echo -e "${YELLOW}Creating backup archive...${NC}"
    backup_file="$BACKUP_DIR/backup-$DATE.tar.gz"
    tar -czf "$backup_file" -C "$tmp_dir" .
    
    # Clean up temporary directory
    rm -rf "$tmp_dir"
    
    # Display backup information
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Backup created successfully!${NC}                      ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Backup file${NC}: ${GREEN}$backup_file${NC}                ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Ask if user wants to download the backup
    echo -e "${YELLOW}Do you want to download the backup file? (y/n):${NC} \c"
    read download_option
    
    if [[ "$download_option" =~ ^[Yy]$ ]]; then
        # Create a temporary HTTP server to serve the backup file
        echo -e "${YELLOW}Starting temporary HTTP server...${NC}"
        echo -e "${YELLOW}Please download the backup file using the following link:${NC}"
        echo -e "${GREEN}http://$(curl -s ifconfig.me):8000/$(basename "$backup_file")${NC}"
        
        # Create a symbolic link to the backup file in /var/www/html
        ln -sf "$backup_file" "/var/www/html/$(basename "$backup_file")"
        
        # Start a temporary HTTP server
        python3 -m http.server 8000 --directory "/var/www/html" &
        http_server_pid=$!
        
        # Wait for user to download the file
        echo -e "${YELLOW}Press any key after downloading the file...${NC}"
        read -n 1
        
        # Kill the HTTP server
        kill $http_server_pid
        
        # Remove the symbolic link
        rm -f "/var/www/html/$(basename "$backup_file")"
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to restore VPS
restore_vps() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                   RESTORE VPS                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if backup directory exists
    if [ ! -d "$BACKUP_DIR" ]; then
        echo -e "${RED}Error: Backup directory not found!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # List available backups
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Available Backups:${NC}                                ${CYAN}│${NC}"
    echo -e "${CYAN}├─────────────────────────────────────────────────────┤${NC}"
    
    # Check if there are any backup files
    backup_files=$(ls -1 "$BACKUP_DIR"/backup-*.tar.gz 2>/dev/null)
    if [ -z "$backup_files" ]; then
        echo -e "${CYAN}│ ${RED}No backup files found!${NC}                             ${CYAN}│${NC}"
        echo -e "${CYAN}└─────────────────────────────────────────────────┘${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Display available backups
    i=1
    for file in $backup_files; do
        filename=$(basename "$file")
        echo -e "${CYAN}│ ${BWhite}[$i]${NC} ${GREEN}$filename${NC}                          ${CYAN}│${NC}"
        i=$((i+1))
    done
    
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Ask user to select a backup file
    echo -e "${YELLOW}Enter the number of the backup to restore (or 0 to cancel):${NC} \c"
    read backup_number
    
    # Check if user wants to cancel
    if [ "$backup_number" == "0" ]; then
        echo -e "${YELLOW}Restore cancelled.${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 0
    fi
    
    # Validate backup number
    if ! [[ "$backup_number" =~ ^[0-9]+$ ]] || [ "$backup_number" -lt 1 ] || [ "$backup_number" -gt $((i-1)) ]; then
        echo -e "${RED}Error: Invalid backup number!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        restore_vps
        return 1
    fi
    
    # Get selected backup file
    selected_file=$(ls -1 "$BACKUP_DIR"/backup-*.tar.gz 2>/dev/null | sed -n "${backup_number}p")
    
    # Confirm restore
    echo -e "${RED}Warning: Restoring a backup will overwrite your current configuration!${NC}"
    echo -e "${RED}Are you sure you want to restore from $(basename "$selected_file")? (y/n):${NC} \c"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        # Create temporary directory for extraction
        tmp_dir=$(mktemp -d)
        
        echo -e "${YELLOW}Extracting backup...${NC}"
        tar -xzf "$selected_file" -C "$tmp_dir"
        
        echo -e "${YELLOW}Restoring configuration...${NC}"
        
        # Restore SSH users
        echo -e "${YELLOW}Restoring SSH users...${NC}"
        if [ -f "$tmp_dir/ssh_user_details.txt" ]; then
            while IFS=: read -r user expiry; do
                # Check if user exists
                if id "$user" &>/dev/null; then
                    echo -e "${YELLOW}User $user already exists, updating expiry...${NC}"
                    chage -E "$expiry" "$user"
                else
                    echo -e "${YELLOW}Creating user $user...${NC}"
                    useradd -e "$expiry" -s /bin/false -M "$user"
                    # Generate random password
                    password=$(tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 12)
                    echo "$user:$password" | chpasswd
                    echo -e "${GREEN}User $user created with password: $password${NC}"
                fi
            done < "$tmp_dir/ssh_user_details.txt"
        fi
        
        # Restore XRay configuration
        echo -e "${YELLOW}Restoring XRay configuration...${NC}"
        if [ -f "$tmp_dir/xray_config.json" ]; then
            cp "$tmp_dir/xray_config.json" "/usr/local/etc/xray/config.json"
        fi
        
        # Restore VMESS users
        echo -e "${YELLOW}Restoring VMESS users...${NC}"
        if [ -d "$tmp_dir/vmess" ]; then
            mkdir -p "/etc/xray/vmess"
            cp -r "$tmp_dir/vmess/"* "/etc/xray/vmess/"
        fi
        
        # Restore VLESS users
        echo -e "${YELLOW}Restoring VLESS users...${NC}"
        if [ -d "$tmp_dir/vless" ]; then
            mkdir -p "/etc/xray/vless"
            cp -r "$tmp_dir/vless/"* "/etc/xray/vless/"
        fi
        
        # Restore TROJAN users
        echo -e "${YELLOW}Restoring TROJAN users...${NC}"
        if [ -d "$tmp_dir/trojan" ]; then
            mkdir -p "/etc/xray/trojan"
            cp -r "$tmp_dir/trojan/"* "/etc/xray/trojan/"
        fi
        
        # Restore NGINX configuration
        echo -e "${YELLOW}Restoring NGINX configuration...${NC}"
        if [ -d "$tmp_dir/sites-available" ]; then
            cp -r "$tmp_dir/sites-available/"* "/etc/nginx/sites-available/"
        fi
        if [ -d "$tmp_dir/sites-enabled" ]; then
            cp -r "$tmp_dir/sites-enabled/"* "/etc/nginx/sites-enabled/"
        fi
        if [ -f "$tmp_dir/nginx.conf" ]; then
            cp "$tmp_dir/nginx.conf" "/etc/nginx/nginx.conf"
        fi
        
        # Restore Stunnel configuration
        echo -e "${YELLOW}Restoring Stunnel configuration...${NC}"
        if [ -f "$tmp_dir/stunnel.conf" ]; then
            cp "$tmp_dir/stunnel.conf" "/etc/stunnel/stunnel.conf"
        fi
        
        # Restore Dropbear configuration
        echo -e "${YELLOW}Restoring Dropbear configuration...${NC}"
        if [ -f "$tmp_dir/dropbear" ]; then
            cp "$tmp_dir/dropbear" "/etc/default/dropbear"
        fi
        
        # Restore SSH configuration
        echo -e "${YELLOW}Restoring SSH configuration...${NC}"
        if [ -f "$tmp_dir/sshd_config" ]; then
            cp "$tmp_dir/sshd_config" "/etc/ssh/sshd_config"
        fi
        
        # Restore WebSocket configuration
        echo -e "${YELLOW}Restoring WebSocket configuration...${NC}"
        if [ -f "$tmp_dir/ws-ssh.service" ]; then
            cp "$tmp_dir/ws-ssh.service" "/etc/systemd/system/ws-ssh.service"
        fi
        
        # Restore banner
        echo -e "${YELLOW}Restoring banner...${NC}"
        if [ -f "$tmp_dir/issue.net" ]; then
            cp "$tmp_dir/issue.net" "/etc/issue.net"
        fi
        
        # Clean up temporary directory
        rm -rf "$tmp_dir"
        
        # Restart services
        echo -e "${YELLOW}Restarting services...${NC}"
        systemctl daemon-reload
        systemctl restart ssh
        systemctl restart dropbear
        systemctl restart stunnel4
        systemctl restart ws-ssh
        systemctl restart nginx
        systemctl restart xray
        
        echo -e "${GREEN}Restore completed successfully!${NC}"
    else
        echo -e "${YELLOW}Restore cancelled.${NC}"
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to backup bot
backup_bot() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                    BACKUP BOT                      ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}This feature is not implemented yet.${NC}"
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to upload backup
upload_backup() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                   UPLOAD BACKUP                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if backup directory exists
    if [ ! -d "$BACKUP_DIR" ]; then
        echo -e "${RED}Error: Backup directory not found!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # List available backups
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Available Backups:${NC}                                ${CYAN}│${NC}"
    echo -e "${CYAN}├─────────────────────────────────────────────────────┤${NC}"
    
    # Check if there are any backup files
    backup_files=$(ls -1 "$BACKUP_DIR"/backup-*.tar.gz 2>/dev/null)
    if [ -z "$backup_files" ]; then
        echo -e "${CYAN}│ ${RED}No backup files found!${NC}                             ${CYAN}│${NC}"
        echo -e "${CYAN}└─────────────────────────────────────────────────┘${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Display available backups
    i=1
    for file in $backup_files; do
        filename=$(basename "$file")
        echo -e "${CYAN}│ ${BWhite}[$i]${NC} ${GREEN}$filename${NC}                          ${CYAN}│${NC}"
        i=$((i+1))
    done
    
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Ask user to select a backup file
    echo -e "${YELLOW}Enter the number of the backup to upload (or 0 to cancel):${NC} \c"
    read backup_number
    
    # Check if user wants to cancel
    if [ "$backup_number" == "0" ]; then
        echo -e "${YELLOW}Upload cancelled.${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 0
    fi
    
    # Validate backup number
    if ! [[ "$backup_number" =~ ^[0-9]+$ ]] || [ "$backup_number" -lt 1 ] || [ "$backup_number" -gt $((i-1)) ]; then
        echo -e "${RED}Error: Invalid backup number!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        upload_backup
        return 1
    fi
    
    # Get selected backup file
    selected_file=$(ls -1 "$BACKUP_DIR"/backup-*.tar.gz 2>/dev/null | sed -n "${backup_number}p")
    
    # Upload options
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Upload Options:${NC}                                   ${CYAN}│${NC}"
    echo -e "${CYAN}├─────────────────────────────────────────────────────┤${NC}"
    echo -e "${CYAN}│ ${BWhite}[1]${NC} ${GREEN}Upload to Temporary HTTP Server${NC}               ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BWhite}[2]${NC} ${GREEN}Upload to Telegram (Not Implemented)${NC}          ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BWhite}[3]${NC} ${GREEN}Upload to Google Drive (Not Implemented)${NC}      ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BWhite}[0]${NC} ${GREEN}Cancel${NC}                                        ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${YELLOW}Enter your choice:${NC} \c"
    read upload_option
    
    case $upload_option in
        1)
            # Create a temporary HTTP server to serve the backup file
            echo -e "${YELLOW}Starting temporary HTTP server...${NC}"
            echo -e "${YELLOW}Please download the backup file using the following link:${NC}"
            echo -e "${GREEN}http://$(curl -s ifconfig.me):8000/$(basename "$selected_file")${NC}"
            
            # Create a symbolic link to the backup file in /var/www/html
            ln -sf "$selected_file" "/var/www/html/$(basename "$selected_file")"
            
            # Start a temporary HTTP server
            python3 -m http.server 8000 --directory "/var/www/html" &
            http_server_pid=$!
            
            # Wait for user to download the file
            echo -e "${YELLOW}Press any key after downloading the file...${NC}"
            read -n 1
            
            # Kill the HTTP server
            kill $http_server_pid
            
            # Remove the symbolic link
            rm -f "/var/www/html/$(basename "$selected_file")"
            ;;
        2)
            echo -e "${YELLOW}Telegram upload is not implemented yet.${NC}"
            ;;
        3)
            echo -e "${YELLOW}Google Drive upload is not implemented yet.${NC}"
            ;;
        0)
            echo -e "${YELLOW}Upload cancelled.${NC}"
            ;;
        *)
            echo -e "${RED}Invalid option. Upload cancelled.${NC}"
            ;;
    esac
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to download backup
download_backup() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 DOWNLOAD BACKUP                    ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Create backup directory if it doesn't exist
    mkdir -p "$BACKUP_DIR"
    
    # Ask for backup URL
    echo -e "${YELLOW}Enter the URL of the backup file to download:${NC} \c"
    read backup_url
    
    # Validate URL
    if [ -z "$backup_url" ]; then
        echo -e "${RED}Error: URL cannot be empty!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        download_backup
        return 1
    fi
    
    # Download backup file
    echo -e "${YELLOW}Downloading backup file...${NC}"
    wget -q --show-progress -O "$BACKUP_DIR/backup-downloaded.tar.gz" "$backup_url"
    
    # Check if download was successful
    if [ $? -ne 0 ]; then
        echo -e "${RED}Error: Failed to download backup file!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    echo -e "${GREEN}Backup file downloaded successfully!${NC}"
    echo -e "${YELLOW}Do you want to restore from this backup? (y/n):${NC} \c"
    read restore_option
    
    if [[ "$restore_option" =~ ^[Yy]$ ]]; then
        # Create temporary directory for extraction
        tmp_dir=$(mktemp -d)
        
        echo -e "${YELLOW}Extracting backup...${NC}"
        tar -xzf "$BACKUP_DIR/backup-downloaded.tar.gz" -C "$tmp_dir"
        
        echo -e "${YELLOW}Restoring configuration...${NC}"
        
        # Restore SSH users
        echo -e "${YELLOW}Restoring SSH users...${NC}"
        if [ -f "$tmp_dir/ssh_user_details.txt" ]; then
            while IFS=: read -r user expiry; do
                # Check if user exists
                if id "$user" &>/dev/null; then
                    echo -e "${YELLOW}User $user already exists, updating expiry...${NC}"
                    chage -E "$expiry" "$user"
                else
                    echo -e "${YELLOW}Creating user $user...${NC}"
                    useradd -e "$expiry" -s /bin/false -M "$user"
                    # Generate random password
                    password=$(tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 12)
                    echo "$user:$password" | chpasswd
                    echo -e "${GREEN}User $user created with password: $password${NC}"
                fi
            done < "$tmp_dir/ssh_user_details.txt"
        fi
        
        # Restore XRay configuration
        echo -e "${YELLOW}Restoring XRay configuration...${NC}"
        if [ -f "$tmp_dir/xray_config.json" ]; then
            cp "$tmp_dir/xray_config.json" "/usr/local/etc/xray/config.json"
        fi
        
        # Restore VMESS users
        echo -e "${YELLOW}Restoring VMESS users...${NC}"
        if [ -d "$tmp_dir/vmess" ]; then
            mkdir -p "/etc/xray/vmess"
            cp -r "$tmp_dir/vmess/"* "/etc/xray/vmess/"
        fi
        
        # Restore VLESS users
        echo -e "${YELLOW}Restoring VLESS users...${NC}"
        if [ -d "$tmp_dir/vless" ]; then
            mkdir -p "/etc/xray/vless"
            cp -r "$tmp_dir/vless/"* "/etc/xray/vless/"
        fi
        
        # Restore TROJAN users
        echo -e "${YELLOW}Restoring TROJAN users...${NC}"
        if [ -d "$tmp_dir/trojan" ]; then
            mkdir -p "/etc/xray/trojan"
            cp -r "$tmp_dir/trojan/"* "/etc/xray/trojan/"
        fi
        
        # Restore NGINX configuration
        echo -e "${YELLOW}Restoring NGINX configuration...${NC}"
        if [ -d "$tmp_dir/sites-available" ]; then
            cp -r "$tmp_dir/sites-available/"* "/etc/nginx/sites-available/"
        fi
        if [ -d "$tmp_dir/sites-enabled" ]; then
            cp -r "$tmp_dir/sites-enabled/"* "/etc/nginx/sites-enabled/"
        fi
        if [ -f "$tmp_dir/nginx.conf" ]; then
            cp "$tmp_dir/nginx.conf" "/etc/nginx/nginx.conf"
        fi
        
        # Restore Stunnel configuration
        echo -e "${YELLOW}Restoring Stunnel configuration...${NC}"
        if [ -f "$tmp_dir/stunnel.conf" ]; then
            cp "$tmp_dir/stunnel.conf" "/etc/stunnel/stunnel.conf"
        fi
        
        # Restore Dropbear configuration
        echo -e "${YELLOW}Restoring Dropbear configuration...${NC}"
        if [ -f "$tmp_dir/dropbear" ]; then
            cp "$tmp_dir/dropbear" "/etc/default/dropbear"
        fi
        
        # Restore SSH configuration
        echo -e "${YELLOW}Restoring SSH configuration...${NC}"
        if [ -f "$tmp_dir/sshd_config" ]; then
            cp "$tmp_dir/sshd_config" "/etc/ssh/sshd_config"
        fi
        
        # Restore WebSocket configuration
        echo -e "${YELLOW}Restoring WebSocket configuration...${NC}"
        if [ -f "$tmp_dir/ws-ssh.service" ]; then
            cp "$tmp_dir/ws-ssh.service" "/etc/systemd/system/ws-ssh.service"
        fi
        
        # Restore banner
        echo -e "${YELLOW}Restoring banner...${NC}"
        if [ -f "$tmp_dir/issue.net" ]; then
            cp "$tmp_dir/issue.net" "/etc/issue.net"
        fi
        
        # Clean up temporary directory
        rm -rf "$tmp_dir"
        
        # Restart services
        echo -e "${YELLOW}Restarting services...${NC}"
        systemctl daemon-reload
        systemctl restart ssh
        systemctl restart dropbear
        systemctl restart stunnel4
        systemctl restart ws-ssh
        systemctl restart nginx
        systemctl restart xray
        
        echo -e "${GREEN}Restore completed successfully!${NC}"
    else
        echo -e "${YELLOW}Restore cancelled. Backup file saved to $BACKUP_DIR/backup-downloaded.tar.gz${NC}"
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
        backup)
            backup_vps
            ;;
        restore)
            restore_vps
            ;;
        backup-bot)
            backup_bot
            ;;
        upload)
            upload_backup
            ;;
        download)
            download_backup
            ;;
        *)
            echo -e "${RED}Usage: $0 {backup|restore|backup-bot|upload|download}${NC}"
            exit 1
            ;;
    esac
}

# Run main function with command line arguments
main "$@"
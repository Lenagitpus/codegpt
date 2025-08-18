#!/bin/bash
# Bot Management Script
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

# Bot directory
BOT_DIR="/usr/local/bin/vpsbot"

# Bot service file
BOT_SERVICE="/etc/systemd/system/vpsbot.service"

# Function to add Telegram bot
add_telegram_bot() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                 ADD TELEGRAM BOT                   ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if bot is already installed
    if [ -d "$BOT_DIR" ] && [ -f "$BOT_SERVICE" ]; then
        echo -e "${RED}Telegram bot is already installed!${NC}"
        echo -e "${YELLOW}Would you like to reinstall it? (y/n):${NC} \c"
        read reinstall
        
        if [[ ! "$reinstall" =~ ^[Yy]$ ]]; then
            echo -e "${YELLOW}Bot installation cancelled.${NC}"
            echo -e "${YELLOW}Press any key to continue...${NC}"
            read -n 1
            return 0
        fi
        
        # Stop and disable existing bot service
        systemctl stop vpsbot
        systemctl disable vpsbot
        
        # Remove existing bot files
        rm -rf "$BOT_DIR"
        rm -f "$BOT_SERVICE"
    fi
    
    # Get Telegram bot token
    echo -e "${YELLOW}Enter your Telegram bot token (get it from @BotFather):${NC} \c"
    read bot_token
    
    # Validate bot token
    if [ -z "$bot_token" ]; then
        echo -e "${RED}Error: Bot token cannot be empty!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        add_telegram_bot
        return 1
    fi
    
    # Get admin user ID
    echo -e "${YELLOW}Enter your Telegram user ID (get it from @userinfobot):${NC} \c"
    read admin_id
    
    # Validate admin ID
    if [ -z "$admin_id" ]; then
        echo -e "${RED}Error: Admin ID cannot be empty!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        add_telegram_bot
        return 1
    fi
    
    # Create bot directory
    mkdir -p "$BOT_DIR"
    
    # Install required packages
    echo -e "${YELLOW}Installing required packages...${NC}"
    apt update
    apt install -y python3 python3-pip
    
    # Install required Python packages
    echo -e "${YELLOW}Installing required Python packages...${NC}"
    pip3 install python-telegram-bot psutil
    
    # Create bot configuration file
    cat > "$BOT_DIR/config.py" << EOF
# Bot Configuration
BOT_TOKEN = "$bot_token"
ADMIN_ID = $admin_id
EOF
    
    # Create bot script
    cat > "$BOT_DIR/bot.py" << EOF
#!/usr/bin/env python3
# VPS Management Telegram Bot
# Version: 1.0.0
# Developer: SuperNinja

import os
import time
import psutil
import subprocess
import logging
from telegram import Update, InlineKeyboardButton, InlineKeyboardMarkup
from telegram.ext import Updater, CommandHandler, CallbackQueryHandler, CallbackContext

# Import configuration
from config import BOT_TOKEN, ADMIN_ID

# Set up logging
logging.basicConfig(
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    level=logging.INFO
)
logger = logging.getLogger(__name__)

# Command handlers
def start(update: Update, context: CallbackContext) -> None:
    """Send a message when the command /start is issued."""
    user_id = update.effective_user.id
    if user_id != ADMIN_ID:
        update.message.reply_text('You are not authorized to use this bot.')
        return
    
    update.message.reply_text(
        f'Welcome to VPS Management Bot!\n\n'
        f'Use /menu to see available commands.'
    )

def menu(update: Update, context: CallbackContext) -> None:
    """Show the main menu."""
    user_id = update.effective_user.id
    if user_id != ADMIN_ID:
        update.message.reply_text('You are not authorized to use this bot.')
        return
    
    keyboard = [
        [
            InlineKeyboardButton("System Info", callback_data='system_info'),
            InlineKeyboardButton("User Management", callback_data='user_management')
        ],
        [
            InlineKeyboardButton("Service Status", callback_data='service_status'),
            InlineKeyboardButton("Bandwidth Usage", callback_data='bandwidth_usage')
        ],
        [
            InlineKeyboardButton("Reboot VPS", callback_data='reboot_vps'),
            InlineKeyboardButton("Backup VPS", callback_data='backup_vps')
        ]
    ]
    
    reply_markup = InlineKeyboardMarkup(keyboard)
    update.message.reply_text('Please choose an option:', reply_markup=reply_markup)

def button_callback(update: Update, context: CallbackContext) -> None:
    """Handle button callbacks."""
    query = update.callback_query
    user_id = query.from_user.id
    
    if user_id != ADMIN_ID:
        query.answer("You are not authorized to use this bot.")
        return
    
    query.answer()
    
    if query.data == 'system_info':
        show_system_info(query, context)
    elif query.data == 'user_management':
        show_user_management(query, context)
    elif query.data == 'service_status':
        show_service_status(query, context)
    elif query.data == 'bandwidth_usage':
        show_bandwidth_usage(query, context)
    elif query.data == 'reboot_vps':
        confirm_reboot_vps(query, context)
    elif query.data == 'backup_vps':
        start_backup_vps(query, context)
    elif query.data == 'confirm_reboot':
        reboot_vps(query, context)
    elif query.data == 'cancel_reboot':
        query.edit_message_text(text="Reboot cancelled.")
    elif query.data == 'back_to_menu':
        show_menu(query, context)
    elif query.data.startswith('user_list_'):
        protocol = query.data.split('_')[2]
        show_user_list(query, context, protocol)

def show_menu(query, context):
    """Show the main menu."""
    keyboard = [
        [
            InlineKeyboardButton("System Info", callback_data='system_info'),
            InlineKeyboardButton("User Management", callback_data='user_management')
        ],
        [
            InlineKeyboardButton("Service Status", callback_data='service_status'),
            InlineKeyboardButton("Bandwidth Usage", callback_data='bandwidth_usage')
        ],
        [
            InlineKeyboardButton("Reboot VPS", callback_data='reboot_vps'),
            InlineKeyboardButton("Backup VPS", callback_data='backup_vps')
        ]
    ]
    
    reply_markup = InlineKeyboardMarkup(keyboard)
    query.edit_message_text(text='Please choose an option:', reply_markup=reply_markup)

def show_system_info(query, context):
    """Show system information."""
    # Get CPU usage
    cpu_usage = psutil.cpu_percent(interval=1)
    
    # Get memory usage
    memory = psutil.virtual_memory()
    memory_usage = memory.percent
    memory_total = memory.total / (1024 * 1024 * 1024)  # Convert to GB
    memory_used = memory.used / (1024 * 1024 * 1024)    # Convert to GB
    
    # Get disk usage
    disk = psutil.disk_usage('/')
    disk_usage = disk.percent
    disk_total = disk.total / (1024 * 1024 * 1024)      # Convert to GB
    disk_used = disk.used / (1024 * 1024 * 1024)        # Convert to GB
    
    # Get uptime
    uptime = time.time() - psutil.boot_time()
    uptime_days = int(uptime // (24 * 3600))
    uptime_hours = int((uptime % (24 * 3600)) // 3600)
    uptime_minutes = int((uptime % 3600) // 60)
    
    # Get load average
    load_avg = os.getloadavg()
    
    # Format system info message
    system_info = (
        f"*System Information*\n\n"
        f"*CPU Usage:* {cpu_usage}%\n\n"
        f"*Memory Usage:* {memory_usage}%\n"
        f"*Memory:* {memory_used:.2f} GB / {memory_total:.2f} GB\n\n"
        f"*Disk Usage:* {disk_usage}%\n"
        f"*Disk:* {disk_used:.2f} GB / {disk_total:.2f} GB\n\n"
        f"*Load Average:* {load_avg[0]:.2f}, {load_avg[1]:.2f}, {load_avg[2]:.2f}\n\n"
        f"*Uptime:* {uptime_days} days, {uptime_hours} hours, {uptime_minutes} minutes"
    )
    
    keyboard = [[InlineKeyboardButton("Back to Menu", callback_data='back_to_menu')]]
    reply_markup = InlineKeyboardMarkup(keyboard)
    
    query.edit_message_text(
        text=system_info,
        reply_markup=reply_markup,
        parse_mode='Markdown'
    )

def show_user_management(query, context):
    """Show user management options."""
    keyboard = [
        [
            InlineKeyboardButton("SSH Users", callback_data='user_list_ssh'),
            InlineKeyboardButton("VMESS Users", callback_data='user_list_vmess')
        ],
        [
            InlineKeyboardButton("VLESS Users", callback_data='user_list_vless'),
            InlineKeyboardButton("TROJAN Users", callback_data='user_list_trojan')
        ],
        [
            InlineKeyboardButton("Back to Menu", callback_data='back_to_menu')
        ]
    ]
    
    reply_markup = InlineKeyboardMarkup(keyboard)
    query.edit_message_text(text='Select user type to manage:', reply_markup=reply_markup)

def show_user_list(query, context, protocol):
    """Show user list for the specified protocol."""
    if protocol == 'ssh':
        # Get SSH users
        try:
            result = subprocess.run(
                ["bash", "/usr/local/bin/ssh-manager.sh", "list"],
                capture_output=True,
                text=True
            )
            user_list = result.stdout
            # Extract user information from the output
            users = []
            for line in user_list.split('\\n'):
                if 'Username' in line and 'Expiry Date' in line:
                    continue
                if line.strip() and not line.startswith('│'):
                    users.append(line.strip())
            
            if users:
                message = f"*SSH Users:*\n\n"
                for user in users:
                    message += f"• {user}\n"
            else:
                message = "No SSH users found."
        except Exception as e:
            message = f"Error getting SSH users: {str(e)}"
    
    elif protocol == 'vmess':
        # Get VMESS users
        try:
            result = subprocess.run(
                ["bash", "/usr/local/bin/vmess-manager.sh", "list"],
                capture_output=True,
                text=True
            )
            user_list = result.stdout
            # Extract user information from the output
            users = []
            for line in user_list.split('\\n'):
                if 'Username' in line and 'UUID' in line:
                    continue
                if line.strip() and not line.startswith('│'):
                    users.append(line.strip())
            
            if users:
                message = f"*VMESS Users:*\n\n"
                for user in users:
                    message += f"• {user}\n"
            else:
                message = "No VMESS users found."
        except Exception as e:
            message = f"Error getting VMESS users: {str(e)}"
    
    elif protocol == 'vless':
        # Get VLESS users
        try:
            result = subprocess.run(
                ["bash", "/usr/local/bin/vless-manager.sh", "list"],
                capture_output=True,
                text=True
            )
            user_list = result.stdout
            # Extract user information from the output
            users = []
            for line in user_list.split('\\n'):
                if 'Username' in line and 'UUID' in line:
                    continue
                if line.strip() and not line.startswith('│'):
                    users.append(line.strip())
            
            if users:
                message = f"*VLESS Users:*\n\n"
                for user in users:
                    message += f"• {user}\n"
            else:
                message = "No VLESS users found."
        except Exception as e:
            message = f"Error getting VLESS users: {str(e)}"
    
    elif protocol == 'trojan':
        # Get TROJAN users
        try:
            result = subprocess.run(
                ["bash", "/usr/local/bin/trojan-manager.sh", "list"],
                capture_output=True,
                text=True
            )
            user_list = result.stdout
            # Extract user information from the output
            users = []
            for line in user_list.split('\\n'):
                if 'Username' in line and 'Password' in line:
                    continue
                if line.strip() and not line.startswith('│'):
                    users.append(line.strip())
            
            if users:
                message = f"*TROJAN Users:*\n\n"
                for user in users:
                    message += f"• {user}\n"
            else:
                message = "No TROJAN users found."
        except Exception as e:
            message = f"Error getting TROJAN users: {str(e)}"
    
    else:
        message = "Invalid protocol specified."
    
    keyboard = [[InlineKeyboardButton("Back to User Management", callback_data='user_management')]]
    reply_markup = InlineKeyboardMarkup(keyboard)
    
    query.edit_message_text(
        text=message,
        reply_markup=reply_markup,
        parse_mode='Markdown'
    )

def show_service_status(query, context):
    """Show service status."""
    try:
        # Get service status
        services = ['ssh', 'dropbear', 'stunnel4', 'nginx', 'xray', 'ws-ssh']
        service_status = {}
        
        for service in services:
            result = subprocess.run(
                ["systemctl", "is-active", service],
                capture_output=True,
                text=True
            )
            status = result.stdout.strip()
            service_status[service] = "✅ Running" if status == "active" else "❌ Stopped"
        
        # Format service status message
        message = (
            f"*Service Status*\n\n"
            f"*SSH:* {service_status['ssh']}\n"
            f"*Dropbear:* {service_status['dropbear']}\n"
            f"*Stunnel:* {service_status['stunnel4']}\n"
            f"*NGINX:* {service_status['nginx']}\n"
            f"*XRay:* {service_status['xray']}\n"
            f"*WebSocket:* {service_status['ws-ssh']}"
        )
    except Exception as e:
        message = f"Error getting service status: {str(e)}"
    
    keyboard = [[InlineKeyboardButton("Back to Menu", callback_data='back_to_menu')]]
    reply_markup = InlineKeyboardMarkup(keyboard)
    
    query.edit_message_text(
        text=message,
        reply_markup=reply_markup,
        parse_mode='Markdown'
    )

def show_bandwidth_usage(query, context):
    """Show bandwidth usage."""
    try:
        # Check if vnstat is installed
        result = subprocess.run(
            ["which", "vnstat"],
            capture_output=True,
            text=True
        )
        
        if not result.stdout:
            message = "vnstat is not installed. Please install it first."
        else:
            # Get daily bandwidth usage
            daily_result = subprocess.run(
                ["vnstat", "-d", "--oneline"],
                capture_output=True,
                text=True
            )
            daily_usage = daily_result.stdout.strip()
            
            # Get monthly bandwidth usage
            monthly_result = subprocess.run(
                ["vnstat", "-m", "--oneline"],
                capture_output=True,
                text=True
            )
            monthly_usage = monthly_result.stdout.strip()
            
            # Parse the output
            daily_parts = daily_usage.split(';')
            monthly_parts = monthly_usage.split(';')
            
            if len(daily_parts) > 6 and len(monthly_parts) > 11:
                daily_rx = daily_parts[5]
                daily_tx = daily_parts[6]
                monthly_rx = monthly_parts[10]
                monthly_tx = monthly_parts[11]
                
                message = (
                    f"*Bandwidth Usage*\n\n"
                    f"*Today:*\n"
                    f"Download: {daily_rx}\n"
                    f"Upload: {daily_tx}\n\n"
                    f"*This Month:*\n"
                    f"Download: {monthly_rx}\n"
                    f"Upload: {monthly_tx}"
                )
            else:
                message = "Error parsing bandwidth usage data."
    except Exception as e:
        message = f"Error getting bandwidth usage: {str(e)}"
    
    keyboard = [[InlineKeyboardButton("Back to Menu", callback_data='back_to_menu')]]
    reply_markup = InlineKeyboardMarkup(keyboard)
    
    query.edit_message_text(
        text=message,
        reply_markup=reply_markup,
        parse_mode='Markdown'
    )

def confirm_reboot_vps(query, context):
    """Confirm VPS reboot."""
    keyboard = [
        [
            InlineKeyboardButton("Yes, Reboot Now", callback_data='confirm_reboot'),
            InlineKeyboardButton("Cancel", callback_data='cancel_reboot')
        ]
    ]
    
    reply_markup = InlineKeyboardMarkup(keyboard)
    query.edit_message_text(
        text="Are you sure you want to reboot the VPS? This will disconnect all users.",
        reply_markup=reply_markup
    )

def reboot_vps(query, context):
    """Reboot the VPS."""
    query.edit_message_text(text="Rebooting VPS... The bot will be offline during the reboot.")
    
    # Schedule reboot after a short delay to allow the message to be sent
    context.job_queue.run_once(lambda _: os.system('reboot'), 3)

def start_backup_vps(query, context):
    """Start VPS backup."""
    query.edit_message_text(text="Starting VPS backup... This may take a while.")
    
    try:
        # Run backup script
        result = subprocess.run(
            ["bash", "/usr/local/bin/backup-manager.sh", "backup"],
            capture_output=True,
            text=True
        )
        
        if "Backup created successfully" in result.stdout:
            backup_file = result.stdout.split("Backup file: ")[1].split("\n")[0]
            message = f"Backup completed successfully!\nBackup file: {backup_file}"
        else:
            message = "Backup process completed, but could not verify success."
    except Exception as e:
        message = f"Error during backup: {str(e)}"
    
    keyboard = [[InlineKeyboardButton("Back to Menu", callback_data='back_to_menu')]]
    reply_markup = InlineKeyboardMarkup(keyboard)
    
    query.edit_message_text(
        text=message,
        reply_markup=reply_markup
    )

def main() -> None:
    """Start the bot."""
    # Create the Updater and pass it your bot's token
    updater = Updater(BOT_TOKEN)
    
    # Get the dispatcher to register handlers
    dispatcher = updater.dispatcher
    
    # Add command handlers
    dispatcher.add_handler(CommandHandler("start", start))
    dispatcher.add_handler(CommandHandler("menu", menu))
    
    # Add callback query handler
    dispatcher.add_handler(CallbackQueryHandler(button_callback))
    
    # Start the Bot
    updater.start_polling()
    
    # Run the bot until you press Ctrl-C
    updater.idle()

if __name__ == '__main__':
    main()
EOF
    
    # Make bot script executable
    chmod +x "$BOT_DIR/bot.py"
    
    # Create systemd service file
    cat > "$BOT_SERVICE" << EOF
[Unit]
Description=VPS Management Telegram Bot
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=$BOT_DIR
ExecStart=/usr/bin/python3 $BOT_DIR/bot.py
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
    
    # Enable and start bot service
    systemctl daemon-reload
    systemctl enable vpsbot
    systemctl start vpsbot
    
    # Check if bot service is running
    sleep 2
    bot_status=$(systemctl is-active vpsbot)
    
    if [ "$bot_status" == "active" ]; then
        echo -e "${GREEN}Telegram bot has been installed and started successfully!${NC}"
        echo -e "${GREEN}Bot token: $bot_token${NC}"
        echo -e "${GREEN}Admin ID: $admin_id${NC}"
        echo -e "${YELLOW}You can now use your bot on Telegram.${NC}"
    else
        echo -e "${RED}Failed to start Telegram bot service!${NC}"
        echo -e "${YELLOW}Please check the logs using 'journalctl -u vpsbot'.${NC}"
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to remove Telegram bot
remove_telegram_bot() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                REMOVE TELEGRAM BOT                 ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if bot is installed
    if [ ! -d "$BOT_DIR" ] || [ ! -f "$BOT_SERVICE" ]; then
        echo -e "${RED}Telegram bot is not installed!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Confirm removal
    echo -e "${RED}Are you sure you want to remove the Telegram bot? (y/n):${NC} \c"
    read confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Removing Telegram bot...${NC}"
        
        # Stop and disable bot service
        systemctl stop vpsbot
        systemctl disable vpsbot
        
        # Remove bot files
        rm -rf "$BOT_DIR"
        rm -f "$BOT_SERVICE"
        
        # Reload systemd
        systemctl daemon-reload
        
        echo -e "${GREEN}Telegram bot has been removed successfully!${NC}"
    else
        echo -e "${YELLOW}Bot removal cancelled.${NC}"
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to restart Telegram bot
restart_telegram_bot() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}               RESTART TELEGRAM BOT                 ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if bot is installed
    if [ ! -d "$BOT_DIR" ] || [ ! -f "$BOT_SERVICE" ]; then
        echo -e "${RED}Telegram bot is not installed!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    echo -e "${YELLOW}Restarting Telegram bot...${NC}"
    
    # Restart bot service
    systemctl restart vpsbot
    
    # Check if bot service is running
    sleep 2
    bot_status=$(systemctl is-active vpsbot)
    
    if [ "$bot_status" == "active" ]; then
        echo -e "${GREEN}Telegram bot has been restarted successfully!${NC}"
    else
        echo -e "${RED}Failed to restart Telegram bot service!${NC}"
        echo -e "${YELLOW}Please check the logs using 'journalctl -u vpsbot'.${NC}"
    fi
    
    echo -e "${YELLOW}Press any key to continue...${NC}"
    read -n 1
}

# Function to check Telegram bot status
check_telegram_bot() {
    clear
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${BPurple}                CHECK TELEGRAM BOT                  ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"
    
    # Check if bot is installed
    if [ ! -d "$BOT_DIR" ] || [ ! -f "$BOT_SERVICE" ]; then
        echo -e "${RED}Telegram bot is not installed!${NC}"
        echo -e "${YELLOW}Press any key to continue...${NC}"
        read -n 1
        return 1
    fi
    
    # Get bot token and admin ID
    bot_token=$(grep "BOT_TOKEN" "$BOT_DIR/config.py" | cut -d '"' -f 2)
    admin_id=$(grep "ADMIN_ID" "$BOT_DIR/config.py" | cut -d '=' -f 2 | tr -d ' ')
    
    # Check if bot service is running
    bot_status=$(systemctl is-active vpsbot)
    if [ "$bot_status" == "active" ]; then
        bot_status="${GREEN}Running${NC}"
    else
        bot_status="${RED}Stopped${NC}"
    fi
    
    echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│ ${BYellow}Bot Token   ${NC}: ${GREEN}$bot_token${NC}                ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Admin ID    ${NC}: ${GREEN}$admin_id${NC}                                ${CYAN}│${NC}"
    echo -e "${CYAN}│ ${BYellow}Bot Status  ${NC}: $bot_status                               ${CYAN}│${NC}"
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
        add)
            add_telegram_bot
            ;;
        remove)
            remove_telegram_bot
            ;;
        restart)
            restart_telegram_bot
            ;;
        status)
            check_telegram_bot
            ;;
        *)
            echo -e "${RED}Usage: $0 {add|remove|restart|status}${NC}"
            exit 1
            ;;
    esac
}

# Run main function with command line arguments
main "$@"

#!/bin/bash

#============================#
#   VITASHELL - Linux Health Monitor
#   Author: Yash & Team
#   Description: System Health & Admin Dashboard

#============================#

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# File to store logs
LOGFILE="$HOME/vitashell/logs.txt"
mkdir -p "$HOME/vitashell"

# Intro Banner
dialog --title "VITASHELL" --msgbox "Welcome to VITASHELL - Your Linux Health Monitoring Dashboard!" 10 50

# Function to log actions
log_action() {
    echo "[$(date)] - $1" >> "$LOGFILE"
}

# Function: System Summary
system_summary() {
    INFO=$(echo -e "Hostname: $(hostname)\nKernel: $(uname -r)\nUptime: $(uptime -p)\nOS: $(lsb_release -d | cut -f2)")
    dialog --title "System Summary" --msgbox "$INFO" 12 50
    log_action "Viewed System Summary"
}

# Function: CPU and Memory Usage
cpu_memory() {
    CPU=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4 "% CPU used"}')
    MEM=$(free -h | awk '/Mem:/ {print $3 " used of " $2}')
    dialog --title "CPU and Memory Usage" --msgbox "CPU: $CPU\nMemory: $MEM" 10 50
    log_action "Viewed CPU and Memory Usage"
}

# Function: Disk Analysis
disk_analysis() {
    TEMP="/tmp/disk.txt"
    df -h > "$TEMP"
    dialog --title "Disk Space Analysis" --textbox "$TEMP" 20 70
    log_action "Checked Disk Space"
}

# Function: Process Management
process_mgmt() {
    TEMP="/tmp/procs.txt"
    ps aux --sort=-%mem | head -n 10 > "$TEMP"
    dialog --title "Top 10 Processes" --textbox "$TEMP" 20 70
    log_action "Viewed Top Processes"
}

# Function: Network Stats
network_stats() {
    IP=$(hostname -I)
    PING=$(ping -c 2 google.com | tail -2)
    dialog --title "Network Stats" --msgbox "IP Address: $IP\n\nPing Result:\n$PING" 12 60
    log_action "Checked Network Stats"
}

# Function: Active Users
active_users() {
    USERS=$(who)
    dialog --title "Active Users" --msgbox "$USERS" 15 60
    log_action "Viewed Active Users"
}

# Function: Email Report
email_report() {
    REPORT="$HOME/vitashell/report.txt"
    {
        echo "===== VITASHELL SYSTEM REPORT ====="
        echo "Generated on: $(date)"
        echo ""
        echo ">> Hostname: $(hostname)"
        echo ">> OS: $(lsb_release -d | cut -f2)"
        echo ">> Kernel: $(uname -r)"
        echo ">> Uptime: $(uptime -p)"
        echo ""
        echo ">> CPU Usage:"
        top -bn1 | grep "Cpu(s)"
        echo ""
        echo ">> Memory Status:"
        free -h
        echo ""
        echo ">> Disk Usage:"
        df -h
        echo ""
        echo ">> Network Info:"
        echo "IP Address: $(hostname -I)"
        echo "Ping Google:"
        ping -c 2 google.com
        echo ""
        echo ">> Active Users:"
        who
        echo ""
        echo ">> Top 5 Processes:"
        ps aux --sort=-%mem | head -n 6
    } > "$REPORT"

    dialog --title "Email Report" --msgbox "System Report generated at:\n$REPORT\n\nUse 'mail' command to email it manually." 12 60
    log_action "Generated System Report"
}

# Function: Goodbye
goodbye() {
    dialog --title "Exit" --msgbox "Thank you for using Vitashell. Logs saved to $LOGFILE" 10 50
    log_action "Exited the dashboard"
    clear
    exit
}

# Main Menu
main_menu() {
    while true; do
        CHOICE=$(dialog --clear --backtitle "Vitashell Dashboard"         --title "Main Menu"         --menu "Choose an option:" 20 60 10         1 "System Summary"         2 "CPU and Memory Usage"         3 "Disk Space Analysis"         4 "Process Management"         5 "Network Stats"         6 "Active Users"         7 "Email Report"         8 "Exit"         3>&1 1>&2 2>&3)

        case $CHOICE in
            1) system_summary ;;
            2) cpu_memory ;;
            3) disk_analysis ;;
            4) process_mgmt ;;
            5) network_stats ;;
            6) active_users ;;
            7) email_report ;;
            8) goodbye ;;
        esac
    done
}

# Launch main menu
main_menu


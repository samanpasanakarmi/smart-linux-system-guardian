#!/bin/bash

# Smart Linux System Guardian

source config.conf

LOG_FILE="logs/guardian.log"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

# Logging function
log_event() {
    echo "$(date) - $1" >> $LOG_FILE
}

# CPU check
check_cpu() {

    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')
    CPU_INT=${CPU_USAGE%.*}

    echo "CPU Usage: $CPU_INT%"

    if [ "$CPU_INT" -gt "$CPU_THRESHOLD" ]; then
        echo -e "${RED}High CPU Usage Detected${NC}"
        log_event "High CPU Usage: $CPU_INT%"
    else
        echo -e "${GREEN}CPU Usage Normal${NC}"
    fi
}

# Memory check
check_memory() {

    MEM_USAGE=$(free | awk '/Mem/ {printf("%.0f"), $3/$2 * 100}')

    echo "Memory Usage: $MEM_USAGE%"

    if [ "$MEM_USAGE" -gt "$MEM_THRESHOLD" ]; then
        echo -e "${RED}High Memory Usage Detected${NC}"
        log_event "High Memory Usage: $MEM_USAGE%"
    else
        echo -e "${GREEN}Memory Usage Normal${NC}"
    fi
}

# Disk check
check_disk() {

    DISK_USAGE=$(df / | awk 'END{print $5}' | sed 's/%//')

    echo "Disk Usage: $DISK_USAGE%"

    if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
        echo -e "${RED}Disk Almost Full${NC}"
        log_event "High Disk Usage: $DISK_USAGE%"
    else
        echo -e "${GREEN}Disk Usage Normal${NC}"
    fi
}

# Service monitoring
check_service() {

    systemctl is-active --quiet $SERVICE_NAME

    if [ $? -ne 0 ]; then
        echo -e "${RED}$SERVICE_NAME service stopped${NC}"
        log_event "$SERVICE_NAME stopped. Restarting..."

        sudo systemctl restart $SERVICE_NAME

        echo -e "${GREEN}$SERVICE_NAME restarted${NC}"
        log_event "$SERVICE_NAME restarted"
    else
        echo -e "${GREEN}$SERVICE_NAME running normally${NC}"
    fi
}

# Security check
check_security() {

    FAILED_LOGINS=$(grep "Failed password" /var/log/auth.log 2>/dev/null | wc -l)

    echo "Failed login attempts: $FAILED_LOGINS"

    if [ "$FAILED_LOGINS" -gt "$FAILED_LOGIN_THRESHOLD" ]; then
        echo -e "${RED}Possible security threat detected${NC}"
        log_event "Multiple failed login attempts detected"
    else
        echo -e "${GREEN}Login attempts normal${NC}"
    fi
}

# Run all checks
run_checks() {

    echo "Running System Checks..."
    echo ""

    check_cpu
    echo ""

    check_memory
    echo ""

    check_disk
    echo ""

    check_service
    echo ""

    check_security
    echo ""

    log_event "System check completed"
}

# Report generator
generate_report() {

    REPORT_FILE="reports/report_$(date +%Y%m%d_%H%M%S).txt"

    echo "Generating system report..."

    {
        echo "System Report"
        echo "Date: $(date)"
        echo ""
        echo "CPU Info:"
        top -bn1 | head -5
        echo ""
        echo "Memory:"
        free -h
        echo ""
        echo "Disk:"
        df -h
    } > $REPORT_FILE

    echo "Report saved to $REPORT_FILE"
}

# Continuous monitoring
monitor_mode() {

    echo "Starting monitoring mode..."
    echo "Press CTRL+C to stop"

    while true
    do
        run_checks
        sleep 60
    done
}

# Menu
while true
do

echo ""
echo "====== Smart Linux System Guardian ======"
echo "1. Run System Check"
echo "2. Continuous Monitoring"
echo "3. Generate Report"
echo "4. View Logs"
echo "5. Exit"

read -p "Choose option: " choice

case $choice in

1)
run_checks
;;

2)
monitor_mode
;;

3)
generate_report
;;

4)
cat $LOG_FILE
;;

5)
exit
;;

*)
echo "Invalid option"
;;

esac

done

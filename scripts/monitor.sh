
#!/bin/bash
# DevOps Project Monitoring Script

# Locate the project directory automatically
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Load environment configuration
ENV_FILE="$PROJECT_DIR/config/app.env"

if [ -f "$ENV_FILE" ]; then
    set -a
    source "$ENV_FILE"
    set +a
else
    echo "ERROR: Configuration file not found: $ENV_FILE"
    exit 1
fi

LOG_DIR="$PROJECT_DIR/logs"
LOG_FILE="$LOG_DIR/monitor.log"

# Configuration values with fallback defaults
HEALTH_URL="${HEALTH_URL:-http://127.0.0.1/health}"
DISK_THRESHOLD="${DISK_THRESHOLD:-80}"
MEMORY_THRESHOLD="${MEMORY_THRESHOLD:-80}"
CPU_THRESHOLD="${CPU_THRESHOLD:-80}"

# Create log directory if it does not exist
mkdir -p "$LOG_DIR"

# Log messages with timestamps
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log_message "========== Monitoring Check Started =========="

# 1. Disk usage
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

log_message "Disk Usage: ${DISK_USAGE}%"

if [ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]; then
    log_message "WARNING: Disk usage is above ${DISK_THRESHOLD}%"
fi

# 2. Memory usage
MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2)*100}')

log_message "Memory Usage: ${MEMORY_USAGE}%"

if [ "$MEMORY_USAGE" -ge "$MEMORY_THRESHOLD" ]; then
    log_message "WARNING: Memory usage is above ${MEMORY_THRESHOLD}%"
fi

# 3. CPU usage
read -r cpu user nice system idle iowait irq softirq steal _ < /proc/stat
IDLE_BEFORE=$((idle + iowait))
TOTAL_BEFORE=$((user + nice + system + idle + iowait + irq + softirq + steal))

sleep 1

read -r cpu user nice system idle iowait irq softirq steal _ < /proc/stat
IDLE_AFTER=$((idle + iowait))
TOTAL_AFTER=$((user + nice + system + idle + iowait + irq + softirq + steal))

TOTAL_DIFF=$((TOTAL_AFTER - TOTAL_BEFORE))
IDLE_DIFF=$((IDLE_AFTER - IDLE_BEFORE))

if [ "$TOTAL_DIFF" -gt 0 ]; then
    CPU_USAGE=$(( (100 * (TOTAL_DIFF - IDLE_DIFF)) / TOTAL_DIFF ))
else
    CPU_USAGE=0
fi

log_message "CPU Usage: ${CPU_USAGE}%"

if [ "$CPU_USAGE" -ge "$CPU_THRESHOLD" ]; then
    log_message "WARNING: CPU usage is above ${CPU_THRESHOLD}%"
fi

# 4. Application health check
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$HEALTH_URL")

if [ "$HTTP_STATUS" = "200" ]; then
    log_message "Application Health: HEALTHY (HTTP $HTTP_STATUS)"
else
    log_message "WARNING: Application Health: UNHEALTHY (HTTP $HTTP_STATUS)"
fi

log_message "========== Monitoring Check Completed =========="
log_message ""

#!/bin/bash

# Battery Monitor Script for macOS
# Monitors battery percentage and sends notifications based on thresholds
# Created: 2026-01-14
# Version: 1.0

# ==================== CONFIGURATION ====================
# You can easily modify these values to customize behavior

# Battery thresholds
LOW_BATTERY_THRESHOLD=30
FULL_BATTERY_THRESHOLD=98

# Notification settings
NOTIFICATION_SOUND="Glass"  # macOS notification sound
CHECK_INTERVAL=600          # Check every 10 minutes

# Notification flags (to prevent repeated notifications)
LOW_BATTERY_NOTIFIED=false
FULL_BATTERY_NOTIFIED=false

# ==================== FUNCTIONS ====================

# Function to get current battery percentage
get_battery_percentage() {
    local battery_info=$(pmset -g batt | grep -Eo "[0-9]+%" | head -1)
    echo "${battery_info%?}"  # Remove the % sign
}

# Function to check if charging
is_charging() {
    pmset -g batt | grep -q "AC Power"
    return $?
}

# Function to send notification
send_notification() {
    local title="$1"
    local message="$2"
    local sound="$3"
    
    osascript -e "display notification \"$message\" with title \"$title\" sound name \"$sound\""
}

# Function to log message
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

# Function to check battery and notify
check_battery() {
    local current_percentage=$(get_battery_percentage)
    
    log_message "Current battery: ${current_percentage}%"
    
    # Check if battery is fully charged
    if [ "$current_percentage" -ge "$FULL_BATTERY_THRESHOLD" ]; then
        if is_charging && [ "$FULL_BATTERY_NOTIFIED" = false ]; then
            send_notification "Battery Fully Charged" "Your Mac is at ${current_percentage}%. You can unplug the charger." "$NOTIFICATION_SOUND"
            log_message "Sent full battery notification"
            FULL_BATTERY_NOTIFIED=true
        fi
    else
        # Reset full battery notification flag when below 100%
        FULL_BATTERY_NOTIFIED=false
    fi
    
    # Check if battery is low
    if [ "$current_percentage" -le "$LOW_BATTERY_THRESHOLD" ]; then
        if ! is_charging && [ "$LOW_BATTERY_NOTIFIED" = false ]; then
            send_notification "Low Battery Warning" "Battery is at ${current_percentage}%. Please charge your Mac soon." "$NOTIFICATION_SOUND"
            log_message "Sent low battery notification"
            LOW_BATTERY_NOTIFIED=true
        fi
    else
        # Reset low battery notification flag when above threshold
        LOW_BATTERY_NOTIFIED=false
    fi
}

# ==================== MAIN LOOP ====================

main() {
    log_message "Battery Monitor started"
    log_message "Low battery threshold: ${LOW_BATTERY_THRESHOLD}%"
    log_message "Full battery threshold: ${FULL_BATTERY_THRESHOLD}%"
    log_message "Check interval: ${CHECK_INTERVAL} seconds"
    echo ""
    
    while true; do
        check_battery
        sleep "$CHECK_INTERVAL"
    done
}

# ==================== EXTENSION POINTS ====================
# Add custom functions here for future extensions
# Examples:
# - add_custom_threshold() - for additional battery levels
# - log_to_file() - for persistent logging
# - send_email_alert() - for email notifications
# - integrate_with_api() - for cloud monitoring

# ==================== SCRIPT EXECUTION ====================

# Handle script termination gracefully
trap 'log_message "Battery Monitor stopped"; exit 0' INT TERM

# Start the monitor
main

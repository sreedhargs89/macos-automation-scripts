# Battery Monitor Script - User Guide

## Overview
This script monitors your Mac's battery level and sends notifications when:
- Battery reaches 100% (fully charged)
- Battery drops below 30% (needs charging)

## Quick Start

### Run the script:
```bash
./battery_monitor.sh
```

The script will run continuously and check your battery every 60 seconds.

### Stop the script:
Press `Ctrl+C` in the terminal

## Configuration

You can easily customize the script by editing these variables at the top:

```bash
LOW_BATTERY_THRESHOLD=30      # Alert when battery drops below this
FULL_BATTERY_THRESHOLD=100    # Alert when battery reaches this
CHECK_INTERVAL=60             # How often to check (in seconds)
NOTIFICATION_SOUND="Glass"    # macOS notification sound name
```

## Extension Ideas

The script is designed to be easily extended. Here are some ideas:

### 1. Add More Thresholds
Add a medium battery warning at 50%:

```bash
# In CONFIGURATION section, add:
MEDIUM_BATTERY_THRESHOLD=50
MEDIUM_BATTERY_NOTIFIED=false

# In check_battery() function, add:
if [ "$current_percentage" -le "$MEDIUM_BATTERY_THRESHOLD" ]; then
    if ! is_charging && [ "$MEDIUM_BATTERY_NOTIFIED" = false ]; then
        send_notification "Medium Battery" "Battery at ${current_percentage}%." "$NOTIFICATION_SOUND"
        MEDIUM_BATTERY_NOTIFIED=true
    fi
fi
```

### 2. Log to File
Add persistent logging:

```bash
# In CONFIGURATION section:
LOG_FILE="$HOME/battery_monitor.log"

# Modify log_message function:
log_message() {
    local msg="[$(date '+%Y-%m-%d %H:%M:%S')] $1"
    echo "$msg"
    echo "$msg" >> "$LOG_FILE"
}
```

### 3. Different Sounds for Different Alerts
```bash
# In CONFIGURATION section:
LOW_BATTERY_SOUND="Basso"
FULL_BATTERY_SOUND="Glass"

# Update send_notification calls to use appropriate sound
```

### 4. Email Notifications
Add email alerts for critical battery levels:

```bash
send_email_alert() {
    local subject="$1"
    local body="$2"
    echo "$body" | mail -s "$subject" your-email@example.com
}
```

### 5. Run at Startup (Launch Agent)
To run automatically when you log in, create a Launch Agent:

```bash
# Create file: ~/Library/LaunchAgents/com.battery.monitor.plist
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.battery.monitor</string>
    <key>ProgramArguments</key>
    <array>
        <string>/path/to/battery_monitor.sh</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
</dict>
</plist>
```

Then load it:
```bash
launchctl load ~/Library/LaunchAgents/com.battery.monitor.plist
```

## Available macOS Notification Sounds
- Basso
- Blow
- Bottle
- Frog
- Funk
- Glass
- Hero
- Morse
- Ping
- Pop
- Purr
- Sosumi
- Submarine
- Tink

## Troubleshooting

**Notifications not appearing?**
- Check System Preferences → Notifications → Script Editor (allow notifications)
- Verify the script is running (check terminal output)

**Script stops unexpectedly?**
- Run with: `nohup ./battery_monitor.sh &` to run in background
- Check Console app for error messages

## License
Free to use and modify for personal use.

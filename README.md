# macOS Automation Scripts

A collection of useful automation scripts for macOS.

## Scripts

### Battery Monitor (`battery_monitor.sh`)
Monitors battery percentage and sends notifications when:
- Battery drops below threshold (default: 30%)
- Battery is fully charged (default: 98%)

**Usage:**
```bash
bash battery_monitor.sh
```

### Downloads Cleaner (`downloads_cleaner.sh`)
Organizes and cleans up your Downloads folder:
- Sorts files into categories (Documents, Images, Videos, Audio, Archives, Installers, Code)
- Removes files older than 30 days (moves to Trash)
- Dry run mode for safe previewing

**Usage:**
```bash
bash downloads_cleaner.sh
```

## Configuration

Both scripts have configurable options at the top of each file. Edit the `CONFIGURATION` section to customize behavior.

## Requirements

- macOS
- Bash

## License

MIT

#!/bin/bash

# Downloads Folder Cleaner for macOS
# Organizes files by type and removes old files
# Created: 2026-01-14
# Version: 1.1 (macOS compatible)

# ==================== CONFIGURATION ====================

# Downloads folder path
DOWNLOADS_DIR="$HOME/Downloads"

# Age threshold for deletion (in days)
DELETE_AFTER_DAYS=30

# Enable/disable features
ORGANIZE_FILES=true
DELETE_OLD_FILES=true
USE_TRASH=true           # Move to Trash instead of permanent delete
DRY_RUN=false            # Set to true to preview without making changes

# Notification settings
NOTIFY_ON_CLEANUP=true
NOTIFICATION_SOUND="Glass"

# Files/patterns to never delete (whitelist)
WHITELIST="*.important keep_*"

# ==================== FUNCTIONS ====================

# Function to log message
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

# Function to send notification
send_notification() {
    local title="$1"
    local message="$2"

    if [ "$NOTIFY_ON_CLEANUP" = true ]; then
        osascript -e "display notification \"$message\" with title \"$title\" sound name \"$NOTIFICATION_SOUND\""
    fi
}

# Function to check if file matches whitelist
is_whitelisted() {
    local filename="$1"
    for pattern in $WHITELIST; do
        case "$filename" in
            $pattern) return 0 ;;
        esac
    done
    return 1
}

# Function to get file extension (lowercase)
get_extension() {
    local filename="$1"
    local ext="${filename##*.}"
    echo "$ext" | tr '[:upper:]' '[:lower:]'
}

# Function to get category for file based on extension
get_category() {
    local ext="$1"

    case "$ext" in
        jpg|jpeg|png|gif|bmp|svg|webp|heic|tiff|ico)
            echo "Images" ;;
        pdf|doc|docx|xls|xlsx|ppt|pptx|txt|rtf|odt|ods|odp|pages|numbers|keynote|epub)
            echo "Documents" ;;
        mp4|mov|avi|mkv|wmv|flv|webm|m4v)
            echo "Videos" ;;
        mp3|wav|aac|flac|m4a|ogg|wma|aiff)
            echo "Audio" ;;
        zip|tar|gz|rar|7z|bz2|xz)
            echo "Archives" ;;
        dmg|pkg|iso)
            echo "Installers" ;;
        py|js|ts|html|css|json|xml|yaml|yml|sh|sql|md)
            echo "Code" ;;
        *)
            echo "Other" ;;
    esac
}

# Function to move file to category folder
organize_file() {
    local file="$1"
    local filename=$(basename "$file")
    local ext=$(get_extension "$filename")
    local category=$(get_category "$ext")
    local target_dir="$DOWNLOADS_DIR/$category"

    # Skip if already in a category folder
    if [[ "$(dirname "$file")" != "$DOWNLOADS_DIR" ]]; then
        return
    fi

    # Skip directories
    if [ -d "$file" ]; then
        return
    fi

    # Skip hidden files
    if [[ "$filename" == .* ]]; then
        return
    fi

    if [ "$DRY_RUN" = true ]; then
        log_message "[DRY RUN] Would move: $filename -> $category/"
    else
        mkdir -p "$target_dir"
        mv "$file" "$target_dir/"
        log_message "Organized: $filename -> $category/"
    fi
}

# Function to move file to trash
move_to_trash() {
    local file="$1"
    osascript -e "tell application \"Finder\" to delete POSIX file \"$file\"" > /dev/null 2>&1
}

# Function to delete old files
delete_old_file() {
    local file="$1"
    local filename=$(basename "$file")

    # Skip whitelisted files
    if is_whitelisted "$filename"; then
        log_message "Skipped (whitelisted): $filename"
        return
    fi

    # Skip directories
    if [ -d "$file" ]; then
        return
    fi

    # Skip hidden system files
    if [[ "$filename" == ".localized" ]] || [[ "$filename" == ".DS_Store" ]]; then
        return
    fi

    if [ "$DRY_RUN" = true ]; then
        log_message "[DRY RUN] Would delete: $filename"
    else
        if [ "$USE_TRASH" = true ]; then
            move_to_trash "$file"
            log_message "Trashed: $filename"
        else
            rm "$file"
            log_message "Deleted: $filename"
        fi
    fi
}

# Function to get folder size in MB
get_folder_size() {
    du -sm "$DOWNLOADS_DIR" 2>/dev/null | cut -f1
}

# Function to count files
count_files() {
    find "$DOWNLOADS_DIR" -maxdepth 1 -type f 2>/dev/null | wc -l | tr -d ' '
}

# ==================== MAIN FUNCTIONS ====================

# Organize files by type
organize_downloads() {
    log_message "Starting file organization..."

    local count=0
    for file in "$DOWNLOADS_DIR"/*; do
        if [ -f "$file" ]; then
            organize_file "$file"
            ((count++))
        fi
    done

    log_message "Organization complete. Processed $count files."
}

# Delete files older than threshold
cleanup_old_files() {
    log_message "Cleaning up files older than $DELETE_AFTER_DAYS days..."

    local count=0

    # Find and process old files (including in category subdirectories)
    while IFS= read -r -d '' file; do
        delete_old_file "$file"
        ((count++))
    done < <(find "$DOWNLOADS_DIR" -type f -mtime +$DELETE_AFTER_DAYS -print0 2>/dev/null)

    log_message "Cleanup complete. Processed $count old files."
}

# Main execution
main() {
    log_message "=========================================="
    log_message "Downloads Folder Cleaner started"
    log_message "Downloads folder: $DOWNLOADS_DIR"
    log_message "Delete files older than: $DELETE_AFTER_DAYS days"
    log_message "Dry run mode: $DRY_RUN"
    log_message "Use Trash: $USE_TRASH"
    log_message "=========================================="
    echo ""

    local initial_size=$(get_folder_size)
    local initial_count=$(count_files)

    log_message "Initial state: ${initial_count} files, ${initial_size}MB"
    echo ""

    # Step 1: Organize files
    if [ "$ORGANIZE_FILES" = true ]; then
        organize_downloads
        echo ""
    fi

    # Step 2: Delete old files
    if [ "$DELETE_OLD_FILES" = true ]; then
        cleanup_old_files
        echo ""
    fi

    local final_size=$(get_folder_size)
    local final_count=$(count_files)
    local freed_space=$((initial_size - final_size))

    log_message "=========================================="
    log_message "Cleanup Summary:"
    log_message "  Files in root: $initial_count -> $final_count"
    log_message "  Folder size: ${initial_size}MB -> ${final_size}MB"
    log_message "  Space freed: ${freed_space}MB"
    log_message "=========================================="

    # Send notification
    if [ "$freed_space" -gt 0 ] || [ "$initial_count" -ne "$final_count" ]; then
        send_notification "Downloads Cleaned" "Organized files and freed ${freed_space}MB of space"
    else
        send_notification "Downloads Cleaner" "No changes needed. Downloads folder is tidy!"
    fi

    log_message "Downloads Folder Cleaner finished"
}

# ==================== SCRIPT EXECUTION ====================

# Check if Downloads folder exists
if [ ! -d "$DOWNLOADS_DIR" ]; then
    log_message "ERROR: Downloads folder not found: $DOWNLOADS_DIR"
    exit 1
fi

# Run main
main

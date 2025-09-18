#!/bin/bash

# i3 Screenshot Script
# Place this in ~/.config/i3/scripts/screenshot.sh
# Make executable with: chmod +x ~/.config/i3/scripts/screenshot.sh

# Screenshot directory
SCREENSHOT_DIR="$HOME/Pictures/Screenshots"
mkdir -p "$SCREENSHOT_DIR"

# Filename with timestamp
FILENAME="screenshot_$(date +'%Y-%m-%d_%H-%M-%S').png"
FILEPATH="$SCREENSHOT_DIR/$FILENAME"

# Sound file (optional - requires a sound file)
SOUND_FILE="/usr/share/sounds/freedesktop/stereo/camera-shutter.oga"

# Function to play sound (if available)
play_sound() {
    if command -v paplay &> /dev/null && [ -f "$SOUND_FILE" ]; then
        paplay "$SOUND_FILE" &
    fi
}

# Function to send notification
notify_screenshot() {
    local message="$1"
    local filepath="$2"
    
    if command -v notify-send &> /dev/null; then
        if [ -f "$filepath" ]; then
            notify-send -i "$filepath" "Screenshot" "$message" -t 3000
        else
            notify-send "Screenshot" "$message" -t 3000
        fi
    fi
}

# Function to copy to clipboard
copy_to_clipboard() {
    local filepath="$1"
    if command -v xclip &> /dev/null; then
        xclip -selection clipboard -t image/png -i "$filepath"
    fi
}

case "$1" in
    "full")
        # Full screen screenshot
        maim "$FILEPATH"
        if [ $? -eq 0 ]; then
            play_sound
            notify_screenshot "Full screen captured: $FILENAME" "$FILEPATH"
        else
            notify_screenshot "Screenshot failed!"
        fi
        ;;
    
    "window")
        # Active window screenshot
        maim --window $(xdotool getactivewindow) "$FILEPATH"
        if [ $? -eq 0 ]; then
            play_sound
            notify_screenshot "Window captured: $FILENAME" "$FILEPATH"
        else
            notify_screenshot "Screenshot failed!"
        fi
        ;;
    
    "select")
        # Region selection screenshot
        maim --select "$FILEPATH"
        if [ $? -eq 0 ]; then
            play_sound
            notify_screenshot "Region captured: $FILENAME" "$FILEPATH"
        else
            notify_screenshot "Screenshot cancelled or failed!"
        fi
        ;;
    
    "full-clip")
        # Full screen to clipboard
        maim | xclip -selection clipboard -t image/png
        if [ $? -eq 0 ]; then
            play_sound
            notify_screenshot "Full screen copied to clipboard"
        else
            notify_screenshot "Screenshot failed!"
        fi
        ;;
    
    "window-clip")
        # Active window to clipboard
        maim --window $(xdotool getactivewindow) | xclip -selection clipboard -t image/png
        if [ $? -eq 0 ]; then
            play_sound
            notify_screenshot "Window copied to clipboard"
        else
            notify_screenshot "Screenshot failed!"
        fi
        ;;
    
    "select-clip")
        # Region selection to clipboard
        maim --select | xclip -selection clipboard -t image/png
        if [ $? -eq 0 ]; then
            play_sound
            notify_screenshot "Region copied to clipboard"
        else
            notify_screenshot "Screenshot cancelled or failed!"
        fi
        ;;
    
    "full-both")
        # Full screen - save and copy to clipboard
        maim "$FILEPATH"
        if [ $? -eq 0 ]; then
            copy_to_clipboard "$FILEPATH"
            play_sound
            notify_screenshot "Full screen saved and copied: $FILENAME" "$FILEPATH"
        else
            notify_screenshot "Screenshot failed!"
        fi
        ;;
    
    *)
        echo "Usage: $0 {full|window|select|full-clip|window-clip|select-clip|full-both}"
        echo ""
        echo "Options:"
        echo "  full        - Capture full screen to file"
        echo "  window      - Capture active window to file"
        echo "  select      - Capture selected region to file"
        echo "  full-clip   - Capture full screen to clipboard"
        echo "  window-clip - Capture active window to clipboard"
        echo "  select-clip - Capture selected region to clipboard"
        echo "  full-both   - Capture full screen to file and clipboard"
        exit 1
        ;;
esac
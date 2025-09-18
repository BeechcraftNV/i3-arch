#!/bin/bash

# Screenshot Troubleshooting Script for Arch Linux
# Run this to diagnose issues: bash troubleshoot_screenshots.sh

echo "=== i3 Screenshot Troubleshooting ==="
echo

# Check if script exists and is executable
SCRIPT_PATH="$HOME/.config/i3/scripts/screenshot.sh"
echo "1. Checking script file..."
if [ -f "$SCRIPT_PATH" ]; then
    echo "✓ Script exists at: $SCRIPT_PATH"
    if [ -x "$SCRIPT_PATH" ]; then
        echo "✓ Script is executable"
    else
        echo "✗ Script is NOT executable"
        echo "  Fix: chmod +x $SCRIPT_PATH"
    fi
else
    echo "✗ Script not found at: $SCRIPT_PATH"
    echo "  Fix: Create the script file"
fi
echo

# Check dependencies
echo "2. Checking dependencies..."
dependencies=("maim" "xdotool" "xclip" "notify-send" "paplay")
missing_deps=()

for dep in "${dependencies[@]}"; do
    if command -v "$dep" &> /dev/null; then
        echo "✓ $dep is installed"
    else
        echo "✗ $dep is missing"
        missing_deps+=("$dep")
    fi
done

if [ ${#missing_deps[@]} -gt 0 ]; then
    echo
    echo "Missing dependencies detected. Install with:"
    
    # Map to Arch packages
    packages=""
    for dep in "${missing_deps[@]}"; do
        case "$dep" in
            "maim") packages="$packages maim" ;;
            "xdotool") packages="$packages xdotool" ;;
            "xclip") packages="$packages xclip" ;;
            "notify-send") packages="$packages libnotify" ;;
            "paplay") packages="$packages pulseaudio-utils" ;;
        esac
    done
    
    echo "  sudo pacman -S$packages"
fi
echo

# Check screenshot directory
SCREENSHOT_DIR="$HOME/Pictures/Screenshots"
echo "3. Checking screenshot directory..."
if [ -d "$SCREENSHOT_DIR" ]; then
    echo "✓ Directory exists: $SCREENSHOT_DIR"
    if [ -w "$SCREENSHOT_DIR" ]; then
        echo "✓ Directory is writable"
    else
        echo "✗ Directory is not writable"
        echo "  Fix: chmod 755 $SCREENSHOT_DIR"
    fi
else
    echo "- Directory doesn't exist (will be created automatically)"
fi
echo

# Test basic functionality
echo "4. Testing basic functionality..."
if command -v maim &> /dev/null; then
    echo "Testing maim (this should work)..."
    TEST_FILE="/tmp/test_screenshot.png"
    timeout 2s maim --select "$TEST_FILE" 2>/dev/null || true
    if [ -f "$TEST_FILE" ]; then
        echo "✓ maim test successful"
        rm "$TEST_FILE"
    else
        echo "- maim test skipped (requires user interaction)"
    fi
fi

if command -v xdotool &> /dev/null; then
    echo "Testing xdotool..."
    ACTIVE_WINDOW=$(xdotool getactivewindow 2>/dev/null)
    if [ $? -eq 0 ] && [ -n "$ACTIVE_WINDOW" ]; then
        echo "✓ xdotool can get active window: $ACTIVE_WINDOW"
    else
        echo "✗ xdotool failed to get active window"
    fi
fi

if command -v xclip &> /dev/null; then
    echo "Testing xclip..."
    echo "test" | xclip -selection clipboard 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "✓ xclip can access clipboard"
    else
        echo "✗ xclip failed to access clipboard"
    fi
fi
echo

# Check X11 environment
echo "5. Checking X11 environment..."
if [ -n "$DISPLAY" ]; then
    echo "✓ DISPLAY is set: $DISPLAY"
else
    echo "✗ DISPLAY is not set (X11 required)"
fi

if xset q &>/dev/null; then
    echo "✓ X11 server is accessible"
else
    echo "✗ Cannot connect to X11 server"
fi
echo

# Test the script directly
echo "6. Testing script execution..."
if [ -f "$SCRIPT_PATH" ] && [ -x "$SCRIPT_PATH" ]; then
    echo "Testing script help..."
    "$SCRIPT_PATH" 2>&1 | head -5
    echo
    echo "To test manually, try:"
    echo "  $SCRIPT_PATH full"
    echo "  $SCRIPT_PATH select"
else
    echo "Cannot test - script not found or not executable"
fi
echo

# Check i3 config
echo "7. Checking i3 configuration..."
I3_CONFIG="$HOME/.config/i3/config"
if [ -f "$I3_CONFIG" ]; then
    if grep -q "screenshot.sh" "$I3_CONFIG"; then
        echo "✓ Screenshot bindings found in i3 config"
    else
        echo "✗ No screenshot bindings found in i3 config"
    fi
else
    echo "✗ i3 config not found at $I3_CONFIG"
fi
echo

echo "=== Manual Testing Commands ==="
echo "Run these to test individual components:"
echo
echo "# Test full screen capture:"
echo "maim /tmp/test_full.png"
echo
echo "# Test window capture:"
echo "maim --window \$(xdotool getactivewindow) /tmp/test_window.png"
echo
echo "# Test region selection:"
echo "maim --select /tmp/test_select.png"
echo
echo "# Test clipboard copy:"
echo "maim | xclip -selection clipboard -t image/png"
echo
echo "# Test script directly:"
echo "$SCRIPT_PATH full"
echo
echo "=== Common Fixes ==="
echo "1. Install missing packages: sudo pacman -S maim xdotool xclip libnotify pulseaudio-utils"
echo "2. Make script executable: chmod +x ~/.config/i3/scripts/screenshot.sh"
echo "3. Reload i3 config: i3-msg reload"
echo "4. If using Wayland: switch to X11 session"
echo "5. Check i3 logs: journalctl --user -f (then test screenshots)"
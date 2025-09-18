#!/usr/bin/env bash
# Improved i3 session restore with better timing and workspace handling
# deps: i3-msg, jq

set -euo pipefail

# --- quick deps check ---
if ! command -v jq >/dev/null 2>&1; then
  notify-send "i3-session-restore" "jq not installed (pacman -S jq)"; exit 0
fi

# --- lock to prevent double-run ---
LOCKDIR="${XDG_CACHE_HOME:-$HOME/.cache}/i3-session-restore"
LOCKFILE="$LOCKDIR/lock"
mkdir -p "$LOCKDIR"
exec 9>"$LOCKFILE" || exit 0
if ! flock -n 9; then exit 0; fi

# --- helpers ---
wait_for_i3() {
  local tries=0
  echo "Waiting for i3 to be ready..."
  while ! i3-msg -t get_version >/dev/null 2>&1; do
    sleep 0.2; tries=$((tries+1)); [[ $tries -gt 100 ]] && break
  done
  tries=0
  while true; do
    local count
    count="$(i3-msg -t get_tree | jq '[..|objects|select(has("type"))|select(.type=="workspace")]|length' 2>/dev/null || echo 0)"
    [[ "${count:-0}" -ge 1 ]] && break
    sleep 0.2; tries=$((tries+1)); [[ $tries -gt 100 ]] && break
  done
  echo "i3 is ready"
}

window_exists() {
  local needle="$1"
  local workspace="$2"
  local profile_hint="$3"  # Optional profile hint for browsers
  
  if [[ "$needle" == "Brave-browser" ]]; then
    # For Brave, check if there's already a window in this specific workspace
    local count
    count=$(i3-msg -t get_tree | jq --arg ws "$workspace" '
      .. | objects
      | select(has("type") and .type == "workspace" and .name == $ws)
      | [.. | objects | select(has("window_properties")) | .window_properties | select(.class == "Brave-browser")]
      | length
    ' 2>/dev/null || echo 0)
    
    echo "Checking workspace '$workspace' for Brave: found $count windows"
    [[ "${count:-0}" -gt 0 ]]
  else
    # For other apps, check if window exists in the target workspace
    i3-msg -t get_tree | jq -e --arg n "$needle" --arg ws "$workspace" '
      .. | objects
      | select(has("type") and .type == "workspace" and .name == $ws)
      | .. | objects
      | select(has("window_properties"))
      | .window_properties
      | select((.class? == $n) or (.instance? == $n))
    ' >/dev/null 2>&1
  fi
}

# Debug function to see what windows exist
debug_windows() {
  echo "=== Current Windows ==="
  i3-msg -t get_tree | jq -r '
    .. | objects 
    | select(has("window_properties")) 
    | "\(.name // "unnamed workspace") -> \(.window_properties.class // "null") - \(.window_properties.instance // "null") - \(.window_properties.title // "null")"
  ' | sort
  echo "======================="
}

ws() { 
  echo "Switching to workspace: $1"
  i3-msg --quiet "workspace \"$1\"" >/dev/null 
  sleep 0.3  # Give time for workspace switch
}

spawn_once() {
  local target_ws="$1"; shift
  local match="$1"; shift
  local cmd="$*"
  
  echo "Processing: $target_ws -> $match -> $cmd"
  
  # Extract profile hint for browsers
  local profile_hint=""
  if [[ "$cmd" == *"--profile-directory="* ]]; then
    profile_hint=$(echo "$cmd" | grep -o 'profile-directory=[^[:space:]]*' | head -1)
  fi
  
  if window_exists "$match" "$target_ws" "$profile_hint"; then
    echo "Window $match already exists in workspace $target_ws, skipping"
    return
  fi
  
  # Switch to target workspace first
  ws "$target_ws"
  
  # Launch the application
  echo "Launching: $cmd"
  bash -lc "$cmd" & 
  local pid=$!
  
  # Wait a bit longer for the window to appear
  local tries=0
  while [[ $tries -lt 20 ]]; do  # Reduced timeout since it's working
    if window_exists "$match" "$target_ws" "$profile_hint"; then
      echo "Window $match appeared successfully in $target_ws"
      break
    fi
    sleep 0.5
    tries=$((tries+1))
  done
  
  if [[ $tries -eq 20 ]]; then
    echo "Warning: Window $match didn't appear within timeout in $target_ws"
  fi
  
  disown $pid 2>/dev/null || true
}

# --- your layout (workspace names must match your i3 config) ---
declare -a SETUP=(
  # "WORKSPACE NAME|WM_CLASS or instance|COMMAND"
  "1 terminal|dev.warp.WarpPreview|/usr/bin/warp-terminal"
  "2 Browser|Brave-browser|/usr/bin/brave --profile-directory=Default --new-window https://chat.openai.com https://news.ycombinator.com"
  "3 VSC|Code - Insiders|/usr/bin/code-insiders --new-window --disable-restore-session-state"
  "4 Files|org.gnome.Nautilus|/usr/bin/nautilus"
  "5 Media|Spotify|spotify"
  "10 AI|Brave-browser|/usr/bin/brave --profile-directory=Profile\\ 1 --new-window https://chat.openai.com"
)

# --- run ---
echo "Starting i3 session restore..."
wait_for_i3

# Debug: show current windows
debug_windows

# Start with workspace 1 to ensure we're in a known state
ws "1 terminal"

for entry in "${SETUP[@]}"; do
  IFS="|" read -r WS_NAME CLASS_OR_INSTANCE CMD <<<"$entry"
  spawn_once "$WS_NAME" "$CLASS_OR_INSTANCE" "$CMD"
  sleep 1  # Pause between launches to avoid overwhelming the system
done

echo "Session restore completed"

# Debug: show final window state
debug_windows
exit 0
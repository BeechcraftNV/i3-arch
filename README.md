# i3 Window Manager Configuration

A carefully crafted i3 configuration designed for **GNOME + i3 on Arch Linux**, providing a minimal yet powerful tiling window manager experience with seamless integration into the GNOME ecosystem.

## 🎯 Overview

This configuration transforms i3 into a productivity-focused environment with:
- **Vim-style navigation** (hjkl keys)
- **Logical workspace organization** with semantic naming
- **Dual monitor support** with workspace distribution
- **Comprehensive screenshot system**
- **Automatic session restoration**
- **GNOME integration** for system services and utilities

## 📁 Directory Structure

```
~/.config/i3/
├── config                           # Main i3 configuration file
├── Workspaces.txt                   # Workspace planning notes
├── scripts/
│   ├── i3-session-restore.sh        # Automatic session restoration
│   ├── screenshot.sh                # Screenshot functionality
│   └── troubleshoot_screenshots.sh  # Screenshot debugging tool
└── README.md                        # This documentation
```

## 🚀 Quick Start

### Prerequisites

Ensure you have the required packages installed:

```bash
# Core i3 packages
sudo pacman -S i3-wm i3status rofi

# Screenshot dependencies
sudo pacman -S maim xdotool xclip libnotify

# Terminal options (choose one or more)
sudo pacman -S wezterm kitty gnome-terminal

# Browsers (choose one or more)
sudo pacman -S brave-browser firefox chromium

# GNOME integration
sudo pacman -S gnome-keyring polkit-gnome
```

### Setup

1. **Copy configuration** (if not already in place):
   ```bash
   mkdir -p ~/.config/i3
   # Copy all files from this directory
   ```

2. **Make scripts executable**:
   ```bash
   chmod +x ~/.config/i3/scripts/*.sh
   ```

3. **Start i3** from your display manager or run:
   ```bash
   i3
   ```

## ⌨️ Key Bindings

### Core Navigation (Vim-style)
| Binding | Action |
|---------|--------|
| `Mod+h/j/k/l` | Focus window (left/down/up/right) |
| `Mod+Shift+h/j/k/l` | Move window (left/down/up/right) |
| `Mod+Ctrl+h/j/k/l` | Move container to output (monitor) |

### Workspace Management
| Binding | Action |
|---------|--------|
| `Mod+1-0` | Switch to workspace 1-10 |
| `Mod+Shift+1-0` | Move container to workspace 1-10 |
| `Mod+Ctrl+1-0` | Move container and follow to workspace |
| `Mod+Tab` / `Mod+Shift+Tab` | Next/Previous workspace |
| `Mod+b` | Back and forth workspace toggle |

### Window Layout
| Binding | Action |
|---------|--------|
| `Mod+v` | Horizontal split (vertical line) |
| `Mod+s` | Vertical split (horizontal line) |
| `Mod+w` | Tabbed layout |
| `Mod+t` | Stacking layout |
| `Mod+Shift+w` | Toggle split layout |
| `Mod+f` | Fullscreen toggle |
| `Mod+Shift+Space` | Toggle floating |
| `Mod+Space` | Toggle focus mode |

### Resize Mode
| Binding | Action |
|---------|--------|
| `Mod+r` | Enter resize mode |
| `h/j/k/l` or Arrow keys | Resize (in resize mode) |
| `Enter/Escape/Mod+r` | Exit resize mode |

### Screenshots
| Binding | Action |
|---------|--------|
| `Print` | Full screen → file |
| `Mod+Print` | Active window → file |
| `Shift+Print` | Select region → file |
| `Ctrl+Print` | Full screen → clipboard |
| `Ctrl+Mod+Print` | Active window → clipboard |
| `Ctrl+Shift+Print` | Select region → clipboard |
| `Mod+p` | Screenshot mode (advanced options) |

### Application Launchers
| Binding | Action |
|---------|--------|
| `Mod+d` | Application launcher (rofi) |
| `Mod+Return` | Terminal (wezterm/kitty/gnome-terminal) |
| `Mod+e` | File manager (nautilus) |

### System Controls
| Binding | Action |
|---------|--------|
| `Mod+Ctrl+n` | Network manager |
| `Mod+Ctrl+a` | Audio controls (pavucontrol) |
| `Mod+Ctrl+b` | Bluetooth manager |
| `Mod+Ctrl+s` | System monitor |
| `Mod+comma` | GNOME Control Center |

### Session Management
| Binding | Action |
|---------|--------|
| `Mod+Shift+q` | Kill focused window |
| `Mod+Shift+c` | Reload configuration |
| `Mod+Shift+r` | Restart i3 |
| `Mod+Shift+e` | Exit/logout/shutdown menu |
| `Mod+Ctrl+Alt+l` | Lock screen |

## 🖥️ Workspace Layout

The configuration uses **semantic workspace naming** for better organization:

| Workspace | Name | Purpose | Monitor | Applications |
|-----------|------|---------|---------|-------------|
| 1 | terminal | Development/CLI work | Left (HDMI-1) | wezterm, terminals |
| 2 | Browser | Web browsing | Right (HDMI-2) | Brave, Firefox, Chrome |
| 3 | VSC | Code editing | Left (HDMI-1) | VS Code Insiders |
| 4 | Files | File management | Right (HDMI-2) | Nautilus, Archive Manager |
| 5 | Media | Entertainment | Left (HDMI-1) | Spotify, Videos, Images |
| 6-8 | (Generic) | Flexible workspaces | Alternating | Various |
| 9 | MSC | Miscellaneous | Left (HDMI-1) | General purpose |
| 10 | AI | AI/Chat tools | Right (HDMI-2) | ChatGPT, Claude, etc. |

### Monitor Distribution
- **Left Monitor (HDMI-1)**: Workspaces 1, 3, 5, 7, 9 (odd numbers)
- **Right Monitor (HDMI-2)**: Workspaces 2, 4, 6, 8, 10 (even numbers)

## 🔧 Scripts & Automation

### Session Restore (`i3-session-restore.sh`)

Automatically launches applications in their designated workspaces on i3 startup:

- **Terminal**: Warp Terminal in workspace 1
- **Browser**: Brave with specific profiles in workspaces 2 and 10
- **Editor**: VS Code Insiders in workspace 3
- **Files**: Nautilus in workspace 4
- **Media**: Spotify in workspace 5

**Dependencies**: `jq`, `i3-msg`

### Screenshot System (`screenshot.sh`)

Comprehensive screenshot solution with multiple capture modes:

**Features**:
- Save to `~/Pictures/Screenshots/` with timestamps
- Copy to clipboard functionality
- Visual notifications with thumbnails
- Sound feedback (if audio files available)
- Multiple capture methods (full/window/region)

**Dependencies**: `maim`, `xdotool`, `xclip`, `libnotify`, `pulseaudio-utils`

### Troubleshooting (`troubleshoot_screenshots.sh`)

Diagnostic tool for screenshot functionality:
- Checks dependencies
- Verifies file permissions
- Tests X11 environment
- Provides manual testing commands

## 🎨 Customization

### Window Appearance
- **Font**: DejaVu Sans Mono 12pt
- **Borders**: 2px pixel borders
- **Smart borders**: Enabled (no borders with single window)
- **Smart gaps**: Enabled

### Floating Windows
The following applications automatically float:
- System control panels (PulseAudio, Network Manager, Bluetooth)
- GNOME utilities (System Monitor, Disks, Archive Manager)
- Screenshot tools

### Application Assignments
Applications are automatically assigned to workspaces based on their window class:
- **Terminals** → Workspace 1
- **Browsers** → Workspace 2
- **File managers** → Workspace 4
- **AI chat tools** (by title) → Workspace 10

## 🔧 Configuration Files

### Main Config (`config`)
The primary i3 configuration file containing:
- Key bindings and shortcuts
- Workspace definitions and assignments
- Application rules and floating windows
- System integration settings
- Autostart applications

### Workspace Notes (`Workspaces.txt`)
Planning document for workspace organization and application assignments.

## 🛠️ Maintenance

### Regular Tasks

1. **Update configuration**:
   ```bash
   # Edit main config
   $EDITOR ~/.config/i3/config
   
   # Reload configuration
   i3-msg reload
   ```

2. **Test screenshot functionality**:
   ```bash
   ~/.config/i3/scripts/troubleshoot_screenshots.sh
   ```

3. **Update session restore**:
   ```bash
   # Edit application list
   $EDITOR ~/.config/i3/scripts/i3-session-restore.sh
   ```

### Troubleshooting

#### Screenshots Not Working
1. Run the diagnostic script:
   ```bash
   ~/.config/i3/scripts/troubleshoot_screenshots.sh
   ```

2. Install missing dependencies:
   ```bash
   sudo pacman -S maim xdotool xclip libnotify pulseaudio-utils
   ```

3. Check script permissions:
   ```bash
   chmod +x ~/.config/i3/scripts/screenshot.sh
   ```

#### Session Restore Issues
1. Check script output:
   ```bash
   ~/.config/i3/scripts/i3-session-restore.sh
   ```

2. Verify `jq` is installed:
   ```bash
   sudo pacman -S jq
   ```

3. Check i3 logs:
   ```bash
   journalctl --user -f
   ```

#### Key Bindings Not Working
1. Check for conflicts:
   ```bash
   i3-msg reload
   ```

2. Verify modifier key (should be Mod4/Super):
   ```bash
   xmodmap | grep mod4
   ```

### Backup and Migration

To backup your configuration:
```bash
# Create backup
tar -czf ~/i3-config-backup-$(date +%Y%m%d).tar.gz ~/.config/i3/

# Restore from backup
cd ~ && tar -xzf i3-config-backup-*.tar.gz
```

## 📚 Additional Resources

- [i3 User Guide](https://i3wm.org/docs/userguide.html)
- [i3 Reference Card](https://i3wm.org/docs/refcard.html)
- [GNOME Integration Tips](https://wiki.archlinux.org/title/I3#GNOME)
- [Arch Linux i3 Wiki](https://wiki.archlinux.org/title/I3)

## 🎯 Tips & Tricks

1. **Quick workspace navigation**: Use `Mod+Tab` for next workspace, `Mod+b` for back-and-forth
2. **Multi-monitor workflow**: Use `Mod+Ctrl+hjkl` to move windows between monitors
3. **Scratchpad usage**: `Mod+Shift+-` to hide windows, `Mod+-` to show them
4. **Layout efficiency**: Use `Mod+w` (tabbed) and `Mod+t` (stacking) for better space usage
5. **Screenshot modes**: `Mod+p` enters screenshot mode for quick access to all options

## 🐛 Known Issues

- Session restore may occasionally fail if GNOME services aren't fully loaded
- Screenshot notifications might not show thumbnails on some systems
- Application assignments depend on window class names which may change with updates

---

**Note**: This configuration is optimized for **Arch Linux with GNOME + i3**. Adjustments may be needed for other distributions or desktop environments.

*Last updated: $(date +%Y-%m-%d)*
#!/usr/bin/env bash
# Read-only health check for Mint Setup. Run as your normal desktop user.
# Continue through all checks even if a package, command or setting is missing.

echo "=== SYSTEM ==="
cat /etc/os-release
cinnamon --version
echo "Session: ${XDG_SESSION_TYPE:-unknown}"

echo "=== APT APPLICATIONS ==="
dpkg-query -W -f='${Package}: ${Status}\n' \
  copyq flameshot nextcloud-desktop micro \
  filezilla vlc brave-origin sublime-text

echo "=== FLATPAK APPLICATIONS ==="
flatpak list --app --columns=application,version

echo "=== COPYQ ==="
pgrep -a -x copyq
cat ~/.config/autostart/copyq.desktop

echo "=== CINNAMON SETTINGS ==="
gsettings get org.cinnamon alttab-switcher-style
gsettings get org.cinnamon.muffin dynamic-workspaces
gsettings get org.cinnamon.desktop.wm.preferences num-workspaces

echo "=== KEYBOARD SHORTCUTS ==="
gsettings list-recursively org.cinnamon.desktop.keybindings.wm
gsettings list-recursively org.cinnamon.desktop.keybindings.media-keys

echo "=== CUSTOM SHORTCUTS ==="
gsettings get org.cinnamon.desktop.keybindings custom-list
dconf dump /org/cinnamon/desktop/keybindings/custom-keybindings/

echo "=== GROUPED WINDOW LIST ==="
grep -A 8 '"super-num-hotkeys"' \
  ~/.config/cinnamon/spices/grouped-window-list@cinnamon.org/*.json

echo "=== POWER MENU ==="
grep -H '^Exec=' ~/.local/share/applications/desktop-{shutdown,reboot,logout}.desktop

echo "=== SYSTEM HEALTH ==="
systemctl --failed --no-pager
dpkg --audit

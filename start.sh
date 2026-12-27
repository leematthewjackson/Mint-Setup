#!/usr/bin/env bash
# Personal Linux Mint Cinnamon setup. Supports Linux Mint 27 and LMDE 7. Keep the native desktop intact.
# Run as your normal user from a terminal in Cinnamon, not with sudo.
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
    echo 'Run ./start.sh as your normal desktop user, not with sudo.' >&2
    exit 1
fi

# Start from a fully updated vanilla Linux Mint installation.
echo 'IMPORTANT: Only run this script after installing all available Linux Mint updates'
echo 'and rebooting into the updated system following your vanilla installation.'
read -r -p 'Have you updated Linux Mint and rebooted? [y/N] ' ready
case "$ready" in
    [yY]|[yY][eE][sS]) ;;
    *) echo 'Please update Linux Mint and reboot before running this script.'; exit 1 ;;
esac

# 1. Applications (Linux Mint system repositories and existing Flathub remote).
echo '==> Install APT applications'
sudo apt update
sudo apt install -y copyq flameshot nextcloud-desktop micro filezilla vlc

echo '==> Install Brave Origin from the official Brave APT repository'
sudo apt install -y curl
sudo curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg
sudo curl -fsSLo /etc/apt/sources.list.d/brave-browser-release.sources https://brave-browser-apt-release.s3.brave.com/brave-browser.sources
sudo apt update
sudo apt install -y brave-origin

# Prefer the existing system repositories. Add the vendor repository only if
# APT has no installable Sublime Text candidate (e.g. on LMDE).
if candidate=$(LC_ALL=C apt-cache policy sublime-text | awk '$1 == "Candidate:" {print $2}') &&
    [[ -n "$candidate" && "$candidate" != '(none)' ]]; then
    echo '==> Install Sublime Text from existing APT repositories'
else
    echo '==> Add the official Sublime Text stable APT repository (fallback)'
    sudo install -d -m 0755 /etc/apt/keyrings
    curl -fsSL https://download.sublimetext.com/sublimehq-pub.gpg | sudo tee /etc/apt/keyrings/sublimehq-pub.asc > /dev/null
    sudo tee /etc/apt/sources.list.d/sublime-text.sources > /dev/null <<'APT'
Types: deb
URIs: https://download.sublimetext.com/
Suites: apt/stable/
Signed-By: /etc/apt/keyrings/sublimehq-pub.asc
APT
    sudo apt update
fi
sudo apt install -y sublime-text

echo '==> Install Flatpak applications'
flatpak install -y flathub \
    com.tomjwatson.Emote \
    org.localsend.localsend_app \
    it.mijorus.gearlever

# 2. Back up settings before changing them.
backup=$(mktemp -d "$HOME/mint-setup-backup.XXXXXXXX")
dconf dump /org/cinnamon/desktop/keybindings/ > "$backup/keybindings.dconf"
dconf dump /org/cinnamon/muffin/ > "$backup/muffin.dconf"
dconf dump /org/cinnamon/desktop/wm/preferences/ > "$backup/wm-preferences.dconf"
echo "==> Settings backed up to $backup"

# 3. CopyQ autostart.
echo '==> Enable CopyQ at login'
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/copyq.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=CopyQ
Exec=copyq
Terminal=false
X-GNOME-Autostart-enabled=true
DESKTOP

# Add searchable power actions to the native Mint menu.
echo '==> Add searchable Shutdown, Reboot and Logout entries'
mkdir -p "$HOME/.local/share/applications"

cat > "$HOME/.local/share/applications/desktop-shutdown.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Shutdown
Keywords=Power Off;Turn Off;
Exec=cinnamon-session-quit --power-off
Icon=system-shutdown
Terminal=false
Categories=System;
DESKTOP

cat > "$HOME/.local/share/applications/desktop-reboot.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Reboot
Keywords=Restart;
Exec=cinnamon-session-quit --reboot
Icon=system-reboot
Terminal=false
Categories=System;
DESKTOP

cat > "$HOME/.local/share/applications/desktop-logout.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Logout
Keywords=Sign Out;Log Off;
Exec=cinnamon-session-quit --logout
Icon=system-log-out
Terminal=false
Categories=System;
DESKTOP

# Release Grouped Window List's Super+number application shortcuts.
# Cinnamon may retain the old grabs until the next login/reboot.
echo '==> Disable Grouped Window List number shortcuts'
/usr/bin/python3 - "$backup" <<'PY'
import json
import shutil
import sys
from pathlib import Path

folder = Path.home() / ".config/cinnamon/spices/grouped-window-list@cinnamon.org"
backup = Path(sys.argv[1]) / "grouped-window-list"
found = False

for path in folder.glob("*.json"):
    data = json.loads(path.read_text())
    if "super-num-hotkeys" not in data:
        continue
    found = True
    if data["super-num-hotkeys"]["value"] is not False:
        backup.mkdir(parents=True, exist_ok=True)
        shutil.copy2(path, backup / path.name)
        data["super-num-hotkeys"]["value"] = False
        path.write_text(json.dumps(data, indent=4) + "\n")
        print("Disabled application shortcuts:", path)

if not found:
    print("Note: Grouped Window List setting not found. If Super+number conflicts",
          "remain after reboot, disable its Super+number hotkeys in Applet Preferences.")
PY

# 4. Native Cinnamon shortcuts. Reuse entries created in earlier runs.
echo '==> Configure keyboard shortcuts'
/usr/bin/python3 - <<'PY'
import gi
gi.require_version('Gtk', '3.0')
from gi.repository import Gio, Gtk

base = 'org.cinnamon.desktop.keybindings'
settings = Gio.Settings.new(base)
ids = list(settings.get_strv('custom-list'))
shortcuts = [
    ('CopyQ', 'copyq toggle', ['<Super><Ctrl>v']),
    ('Emote', 'flatpak run com.tomjwatson.Emote', ['<Super>e']),
    ('Flameshot', 'flameshot gui', ['Print', '<Super><Ctrl><Alt>c']),
]


def custom(key):
    path = f'/org/cinnamon/desktop/keybindings/custom-keybindings/{key}/'
    return Gio.Settings.new_with_path(base + '.custom-keybinding', path)


def canonical(binding):
    key, mods = Gtk.accelerator_parse(binding)
    return Gtk.accelerator_name(key, mods) if key else binding.casefold()


native_shortcuts = {
    (base + '.wm', 'close'): ['<Alt>F4', '<Super>w'],
    (base + '.wm', 'switch-windows'): ['<Alt>Tab', '<Super>Tab'],
    (base + '.wm', 'switch-windows-backward'): ['<Shift><Alt>Tab', '<Shift><Super>Tab'],
    (base + '.media-keys', 'home'): ['<Super><Shift>f'],
    (base + '.media-keys', 'terminal'): ['<Super>Return'],
}

# Numbered workspaces: 1-9 and 0 for workspace 10.
for i in range(1, 11):
    digit = i % 10
    native_shortcuts[(base + '.wm', f'switch-to-workspace-{i}')] = [f'<Super>{digit}']
    native_shortcuts[(base + '.wm', f'move-to-workspace-{i}')] = [f'<Super><Shift>{digit}']

targets = {canonical(b) for _, _, bindings in shortcuts for b in bindings}
# Standard Alt-based bindings are retained, not reclaimed globally.
standard_bindings = {'<Alt>F4', '<Alt>Tab', '<Shift><Alt>Tab'}
targets.update(canonical(b) for bindings in native_shortcuts.values()
               for b in bindings if b not in standard_bindings)
managed = {(name, command) for name, command, _ in shortcuts}
# Do not silently steal shortcuts from unrelated custom commands.
for key in ids:
    entry = custom(key)
    if (entry.get_string('name'), entry.get_string('command')) not in managed:
        if any(canonical(b) in targets for b in entry.get_strv('binding')):
            raise SystemExit('Conflicting custom shortcut: ' + entry.get_string('name')
                             + '. Resolve it in Cinnamon keyboard settings and rerun.')

# Remove only the exact conflicting native key combinations.
for schema in [base, base + '.wm', base + '.media-keys']:
    native = Gio.Settings.new(schema)
    for key in native.props.settings_schema.list_keys():
        if key == 'custom-list' or native.get_value(key).get_type_string() != 'as':
            continue
        old = native.get_strv(key)
        requested = native_shortcuts.get((schema, key), [])
        keep = {canonical(b) for b in requested}
        new = [b for b in old if canonical(b) not in targets or canonical(b) in keep]
        for binding in requested:
            if canonical(binding) not in {canonical(b) for b in new}:
                new.append(binding)
        if old != new and not native.set_strv(key, new):
            raise SystemExit('Could not update native shortcut: ' + key)

for name, command, bindings in shortcuts:
    key = next((k for k in ids if custom(k).get_string('name') == name
                and custom(k).get_string('command') == command), None)
    if key is None:
        i = 0
        while f'custom{i}' in ids:
            i += 1
        key = f'custom{i}'
        ids.append(key)
    entry = custom(key)
    if not all((entry.set_string('name', name), entry.set_string('command', command),
                entry.set_strv('binding', bindings))):
        raise SystemExit('Could not save shortcut: ' + name)

if not settings.set_strv('custom-list', ids):
    raise SystemExit('Could not save custom shortcut list')
Gio.Settings.sync()
PY

# Use Cinnamon's native Timeline (3D) window switcher.
echo '==> Configure Timeline (3D) window switcher'
gsettings set org.cinnamon alttab-switcher-style 'timeline'

# 5. Ten fixed Cinnamon workspaces.
echo '==> Configure ten workspaces'
gsettings set org.cinnamon.muffin dynamic-workspaces false
gsettings set org.cinnamon.desktop.wm.preferences num-workspaces 10

# 6. Start CopyQ now if it is not already running.
if ! pgrep -u "$UID" -x copyq >/dev/null; then
    nohup copyq >/dev/null 2>&1 &
fi

cat <<'DONE'

Setup complete.
  Super + Space          Native Mint menu (configure manually; see README)
  Super + Enter          Default terminal
  Super + Shift + F      Home folder (Nemo)
  Super + W              Close focused window (Alt + F4 also works)
  Super + Tab            Switch windows (Alt + Tab also works)
  Super + Shift + Tab    Switch windows backwards (Alt + Shift + Tab also works)
  Super + 1-9 / 0        Switch to workspace 1-9 / 10
  Super + Shift + 1-9 / 0 Move window to workspace 1-9 / 10
  Super + Ctrl + V       CopyQ
  Super + E              Emote
  Print                  Flameshot
  Super + Ctrl + Alt + C Flameshot
  Search Shutdown, Reboot or Logout in the native Mint menu for power actions.

Nextcloud: sign in, select sync folders and enable launch on startup
in the Nextcloud client if not already configured.
Save your work and reboot to apply all settings and release old applet shortcuts.
No automatic reboot. Cinnamon remains the native desktop.
DONE

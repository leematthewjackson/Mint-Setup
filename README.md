# Mint Setup

My personal setup for Linux Mint with Cinnamon on X11. Tested on Linux Mint 27 (Adrien, Ubuntu-based) and Linux Mint Debian Edition (LMDE) 7 (Gigi).

The aim is to keep Linux Mint as vanilla as possible while adding the applications and keyboard shortcuts I use every day. No replacement desktop environment, custom window manager or unnecessary system changes.

Feel free to explore, adapt or play with the script on your own machines. This is a personal project, provided as-is, and no support is offered. Review the script before running it and use it at your own risk.

## Installation

Start with a fresh Linux Mint 27 or LMDE 7 installation and log in to the Cinnamon X11 session. The script assumes the standard Mint desktop tools and Flathub are available.

**Before running the script:** install all available system updates using Mint's Update Manager, then reboot into the updated system. Only run the setup after that reboot. The script asks you to confirm this before proceeding.

### Pre-setup: NVIDIA graphics drivers

If your machine has a supported NVIDIA graphics card, install the appropriate drivers before running the setup script. Skip this step on machines without NVIDIA graphics.

**Linux Mint 27:** Open Driver Manager, select the recommended compatible NVIDIA driver, apply the changes and reboot.

**LMDE 7:** Install the Debian NVIDIA driver and kernel headers manually:

```bash
sudo apt update
sudo apt install linux-headers-amd64 nvidia-driver
sudo reboot
```

After rebooting, verify that the driver is working:

```bash
nvidia-smi
```

Secure Boot may require additional configuration, and older GPUs or newer kernels may require a different driver package. See the [Debian NVIDIA driver documentation](https://wiki.debian.org/NvidiaGraphicsDrivers) for compatibility details.

### Pre-setup: Mint menu shortcut

After updating and rebooting, set the native menu shortcut manually:

1. Right-click the Mint menu on the panel and select **Configure**.
2. Find the keyboard shortcut for opening and closing the menu.
3. Set it to **Super + Space** and test it.

This replaces the menu's standalone Super binding. The installer deliberately leaves the menu applet's configuration alone.

### Run the installer

Install Git if it isn't already available (it is not installed by default on LMDE 7):

```bash
sudo apt install git
```

Then clone the repository and run the setup:

```bash
git clone https://github.com/leematthewjackson/Mint-Setup.git
cd Mint-Setup
bash start.sh
```

Run as your normal desktop user, not with sudo. The script requests sudo where required for package installation. After you confirm that the system has been updated and rebooted, APT and Flatpak installation confirmations are accepted automatically. You may still be asked for your sudo password. It does not automatically reboot the machine.

**After the script completes:** save your work and reboot before testing the shortcuts. Cinnamon's Grouped Window List can retain its previous Super + number bindings until the session restarts.

## What it installs

| Application | Purpose | Source |
|---|---|---|
| CopyQ | Clipboard history | APT |
| Flameshot | Screenshots | APT |
| Nextcloud Desktop | File synchronisation | APT |
| Micro | Terminal text editor | APT |
| FileZilla | FTP/SFTP client | APT |
| VLC | Media player | APT |
| Sublime Text | Code editor | Existing APT repositories preferred; official Sublime Text stable APT repository as a fallback |
| Chromium | Web browser | APT (Linux Mint or Debian repositories) |
| Emote | Emoji picker | Flathub |
| LocalSend | Local network file transfers | Flathub |
| Gear Lever | AppImage management | Flathub |

The script checks whether Sublime Text has an installable APT candidate before adding its official repository. On fresh installations where Mint already supplies the package, no additional Sublime repository is added. If no candidate exists, the script adds the official stable repository and installs from APT. Existing repositories are left unchanged.

The script installs curl only if needed for the Sublime Text repository fallback. Chromium is installed from the existing APT repositories, without adding a browser repository. Firefox and the existing native Mint applications remain installed.

## What it configures

- Backs up Cinnamon keyboard, Muffin and window manager preference settings to a timestamp-independent, uniquely named `~/mint-setup-backup.XXXXXXXX` directory (the X characters are replaced with a random suffix).
- Enables CopyQ at login and starts it immediately if it is not already running.
- Adds the keyboard shortcuts below using Cinnamon's native settings.
- Removes matching conflicting native key combinations while preserving unrelated bindings.
- Stops if an unrelated custom shortcut already uses one of the requested combinations.
- Leaves the native Mint menu and power controls in place, adding searchable Shutdown, Reboot and Logout entries that use Cinnamon's own confirmation dialogs.
- Sets the native window switcher style to Timeline (3D) for both Alt + Tab and Super + Tab.
- Configures ten fixed workspaces and adds numbered switch/move shortcuts while preserving non-conflicting native workspace bindings.
- Disables the Grouped Window List's Super + number application shortcuts, backing up any changed applet settings in the same backup directory.

The shortcut configuration is designed to be repeatable without adding duplicate managed entries.

## Keyboard shortcuts

Super is the Windows key (or the Command key on a typical Apple keyboard under Linux, depending on keyboard mapping).

| Shortcut | Action |
|---|---|
| Super + Space | Native Mint menu (manual pre-setup) |
| Super + Enter | Default terminal |
| Super + Shift + F | Home folder (Nemo) |
| Super + W / Alt + F4 | Close focused window |
| Super + Tab / Alt + Tab | Switch windows |
| Super + Shift + Tab / Alt + Shift + Tab | Switch windows backwards |
| Super + 1–9 / 0 | Switch to workspace 1–9 / 10 |
| Super + Shift + 1–9 / 0 | Move focused window to workspace 1–9 / 10 |
| Super + Ctrl + V | Toggle CopyQ clipboard history |
| Super + E | Emote emoji picker |
| Print Screen | Flameshot screenshot |
| Super + Ctrl + Alt + C | Flameshot screenshot |

Press **Super + Space** and search for **Shutdown** (or Power Off), **Reboot** (or Restart), or **Logout** (or Sign Out) to access the native Cinnamon confirmation dialogs. The terminal and file manager shortcuts use native Cinnamon actions, preserving existing non-conflicting bindings such as Ctrl + Alt + T. The native arrow-based workspace shortcuts remain available. Numbered workspace shortcuts may clash until the final reboot. If conflicts persist, right-click a grouped application on the panel, open **Applet Preferences → Configure → General → Hot Keys**, disable the Super + number application shortcuts and reboot again.

## Health check

After installing and rebooting, run the included read-only health check from the repository directory:

```bash
bash healthcheck.sh
```

It reports the operating system and session, installed APT and Flatpak applications, CopyQ autostart, Cinnamon settings and shortcuts, Grouped Window List settings, power menu entries, failed system services and incomplete packages. It does not install anything, change settings or need sudo. Test the shortcuts manually as well.

## Useful commands

| Command | Purpose |
|---|---|
| `copyq toggle` | Open or hide clipboard history |
| `flameshot gui` | Capture a screenshot |
| `flatpak run com.tomjwatson.Emote` | Open the emoji picker |
| `cinnamon-settings keyboard` | View and edit keyboard shortcuts |
| `gsettings set org.cinnamon alttab-switcher-style 'timeline'` | Set the Timeline (3D) window switcher |
| `gsettings set org.cinnamon.muffin dynamic-workspaces false` | Use fixed workspaces |
| `gsettings set org.cinnamon.desktop.wm.preferences num-workspaces 10` | Set ten workspaces |
| `sudo apt update && sudo apt upgrade` | Update APT applications |
| `flatpak update` | Update Flatpak applications |

To retrieve the latest version of this setup:

```bash
cd ~/Mint-Setup
git pull --ff-only
bash start.sh
```

Adjust the directory if you cloned the repository elsewhere. Reboot after running the updated installer to apply all shortcut changes. The installer does not uninstall applications or remove old configuration from earlier versions. If you previously installed Brave Origin using this project, remove it and its APT repository separately if you no longer need them. If you previously installed Rofi using this project, remove it and its custom shortcut separately. The installer now creates native menu power launchers, replacing the previous entries of the same name.

## Manual setup

- Sign in to Nextcloud, choose the folders to synchronise and enable its own launch-on-startup setting.
- Review CopyQ history and sensitive clipboard handling preferences.
- Configure browser accounts and other personal application settings as required.

## Keeping it simple

Cinnamon, Nemo, the native terminal, panels, themes, notifications, networking, power management, drivers and update management remain the responsibility of Linux Mint.

MintyWM, other application shortcuts, custom themes and optional development software are intentionally not part of this script.

The installer has been used on fresh LMDE 7 and Linux Mint 27 installations with Cinnamon on X11. Package installation, workspace settings, keyboard shortcut configuration, CopyQ autostart and power menu entries have been verified. Test the shortcuts and application behaviour after reboot. Wayland has not been tested.

Personal setup by Lee Matthew Jackson.

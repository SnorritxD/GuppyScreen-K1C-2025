<div align="center">

# 🖥️ GuppyScreen-K1C-2025

<strong>A custom GuppyScreen build for the Creality K1C 2025/2026</strong>

<br>

This project brings GuppyScreen support to the newer K1C hardware platform using the X2600 / XBurst II MIPS32 little-endian architecture.

<br>

<img src="https://img.shields.io/badge/Printer-Creality%20K1C%202025%2F2026-blue?style=for-the-badge">
<img src="https://img.shields.io/badge/Architecture-X2600%20MIPS-orange?style=for-the-badge">
<img src="https://img.shields.io/badge/Display-/dev/fb1-green?style=for-the-badge">
<img src="https://img.shields.io/badge/Touch-goodix--ts-purple?style=for-the-badge">

</div>

---

## 📖 Overview

This project provides a custom GuppyScreen build specifically for the **Creality K1C 2025/2026** hardware platform.

The project brings GuppyScreen support to the newer Creality hardware using the:

- Ingenic X2600 / XBurst II MIPS32 little-endian architecture
- jzfb framebuffer driver
- goodix-ts touchscreen driver

This release is designed specifically for the K1C 2025/2026 and is not intended for older K1C versions or other Creality printers.

> [!IMPORTANT]
> This software modifies system components on your printer. Always understand what the installer changes before running it.

---

# ✨ Features

| Feature | Description |
|---|---|
| 🖥️ **Creality K1C 2025/2026 support** | Designed specifically for the newer K1C hardware platform. |
| ⚙️ **X2600 / XBurst II support** | Built for the MIPS32 little-endian architecture used by the K1C 2025/2026. |
| 🖼️ **Framebuffer support** | Uses `/dev/fb1` with a virtual framebuffer resolution of 800 × 960 (physical display: 800 × 480). |
| 👆 **Touchscreen support** | Uses `/dev/input/event1` with the goodix-ts driver. |
| 🚀 **Automatic startup** | Starts GuppyScreen automatically after reboot. |
| 🎨 **Bundled assets and themes** | Includes required icons, fonts, SVG resources and themes. |
| 🔒 **Safety backups** | Creates verified backups before modifying system components. |
| 🔄 **Restore support** | Restores the original Creality GUI during uninstall. |
| ♻️ **Safe reinstall** | Detects existing installations and avoids unnecessary changes. |

---

# ⚠️ Warning / Disclaimer

Use this software completely at your own risk.

This software modifies system components on your Creality K1C.

Although the installer and uninstall process include:

- Safety checks
- Backup creation
- Validation
- Restore functionality

unexpected problems can always occur.

Possible issues include:

- GUI not starting
- Firmware recovery being required
- Settings loss
- Compatibility issues after future Creality firmware updates
- Other unexpected printer behaviour

The author of this repository is not responsible for damage, malfunction, data loss, or unusable printers caused by using this software.

By installing this software, you acknowledge that you are doing so voluntarily and at your own risk.

---

# 🖨️ Supported Hardware

| Component | Value |
|---|---|
| Printer | Creality K1C 2025/2026 |
| SoC | Ingenic X2600 / XBurst II |
| Architecture | MIPS32 little endian |
| Display framebuffer | `/dev/fb1` |
| Physical display resolution | 800 × 480 |
| Virtual framebuffer resolution (`/dev/fb1`) | 800 × 960 |
| Display format | 32 bpp |
| Touch input | `/dev/input/event1` |
| Touch driver | goodix-ts |
| Framebuffer driver | jzfb |
| Original Creality GUI | CS60gui_service / vectorp |

> [!NOTE]
> This installer is specifically designed for the Creality K1C 2025/2026 hardware platform.

---

# 📂 Installation Layout

After installation the files are separated between the Git repository and the active application.

```
/usr/data/

├── GuppyScreen-K1C-2025/
│   └── Git repository
│
└── guppyscreen/
    ├── guppyscreen
    ├── assets/
    └── themes/
```

The active GuppyScreen application runs from:

```
/usr/data/guppyscreen/guppyscreen
```

The repository is stored separately for updates and maintenance.

---

# ⚙️ Changes Made To The Printer

## 1. 🖥️ Creality GUI

The original Creality GUI startup service is:

```
/usr/apps/etc/init.d/CS60gui_service
```

During installation it is disabled by renaming:

```
CS60gui_service
```

to:

```
disabled.CS60gui_service
```

The original service is not permanently deleted.

A safety backup is created before changes are made.

During uninstall the original service is restored:

```
disabled.CS60gui_service
```

back to:

```
CS60gui_service
```

---

## 2. 🚀 GuppyScreen Startup Service

A custom startup service is installed:

```
/usr/apps/etc/init.d/S57guppy_service
```

This service:

- Waits for Moonraker and Klipper readiness
- Starts GuppyScreen automatically
- Starts GuppyScreen after reboot

---

## 3. 📱 GuppyScreen Application

The following files are installed:

```
/usr/data/guppyscreen/
```

Including:

```
guppyscreen
assets/
themes/
```

Included resources:

- Material icons
- Fonts
- SVG resources
- GuppyScreen assets

Included themes:

- Blue
- Green
- Pink
- Purple
- Red
- Yellow

---

# 🛠️ Configuration

GuppyScreen automatically creates:

```
guppyconfig.json
```

when required.

The installer does not overwrite or modify an existing:

```
guppyconfig.json
```

Existing GuppyScreen settings are preserved during reinstall or updates.

## 🌙 Moonraker Update Manager

To let Moonraker track and update GuppyScreen, add the following configuration to your `moonraker.conf`:

```ini
[update_manager guppyscreen]
type: git_repo
channel: dev
path: /usr/data/GuppyScreen-K1C-2025
origin: https://github.com/SnorritxD/GuppyScreen-K1C-2025.git
primary_branch: main
```

After saving the file, restart Moonraker. Add this section yourself; the installer does not modify `moonraker.conf`.


## 🧩 G-code Update Macro

The installer adds a root update service. Install it once over SSH as root:

```sh
sh -c "$(wget -qO- https://raw.githubusercontent.com/SnorritxD/GuppyScreen-K1C-2025/main/install.sh)"
```

Add the sections below to `gcode-macro.cfg`. Keep each `command:`, `timeout:`, and `verbose:` under its matching `[gcode_shell_command ...]` header. If `UPDATE_GUPPYSCREEN` already exists, replace that macro.

```ini
[gcode_shell_command update_guppyscreen]
command: /usr/data/GuppyScreen-K1C-2025/request_guppyscreen_update.sh
timeout: 30.0
verbose: True

[gcode_macro UPDATE_GUPPYSCREEN]
description: Update GuppyScreen
gcode:
    RUN_SHELL_COMMAND CMD=update_guppyscreen
    SET_GCODE_VARIABLE MACRO=_GUPPYSCREEN_UPDATE_MONITOR VARIABLE=remaining VALUE=120
    UPDATE_DELAYED_GCODE ID=GUPPYSCREEN_UPDATE_MONITOR DURATION=2

[gcode_macro _GUPPYSCREEN_UPDATE_MONITOR]
variable_remaining: 0
gcode:
    {% set remaining = printer["gcode_macro _GUPPYSCREEN_UPDATE_MONITOR"].remaining|int %}
    {% if remaining > 0 %}
        RUN_SHELL_COMMAND CMD=guppyscreen_update_progress
        SET_GCODE_VARIABLE MACRO=_GUPPYSCREEN_UPDATE_MONITOR VARIABLE=remaining VALUE={remaining - 1}
        {% if remaining > 1 %}
            UPDATE_DELAYED_GCODE ID=GUPPYSCREEN_UPDATE_MONITOR DURATION=5
        {% endif %}
    {% endif %}

[delayed_gcode GUPPYSCREEN_UPDATE_MONITOR]
gcode:
    _GUPPYSCREEN_UPDATE_MONITOR

[gcode_shell_command guppyscreen_update_status]
command: sh /usr/data/GuppyScreen-K1C-2025/show_guppyscreen_update_status.sh
timeout: 5.0
verbose: True

[gcode_shell_command guppyscreen_update_progress]
command: sh /usr/data/GuppyScreen-K1C-2025/show_guppyscreen_update_status.sh --follow
timeout: 5.0
verbose: True

[gcode_macro UPDATE_GUPPYSCREEN_STATUS]
description: Check GuppyScreen update status
gcode:
    RUN_SHELL_COMMAND CMD=guppyscreen_update_status
```

Save the file and restart Klipper. If `gcode-macro.cfg` is not included from `printer.cfg`, add `[include gcode-macro.cfg]`. Run `UPDATE_GUPPYSCREEN` once; progress appears in the console automatically. The monitor runs for up to 10 minutes. Use `UPDATE_GUPPYSCREEN_STATUS` to check the status manually.

---

# 🚀 Installation

## 🧰 Requirements

Your printer must have:

- Creality K1C 2025/2026 hardware
- Root access
- SSH access
- Internet connection
- wget
- git

---

## ⚡ Automatic Installation

Run the following command on the printer:

```sh
sh -c "$(wget -qO- https://raw.githubusercontent.com/SnorritxD/GuppyScreen-K1C-2025/main/install.sh)"
```

The installer will:

1. Download or update the repository.
2. Run hardware and environment checks.
3. Detect existing GuppyScreen installations.
4. Create and verify backups.
5. Stop an existing GuppyScreen process if required.
6. Prepare the Creality GUI.
7. Install or update GuppyScreen files.
8. Install the startup service.
9. Validate the installation.
10. Start GuppyScreen.

If GuppyScreen is already installed, the installer detects existing components and updates only required parts.

---

# 🔄 Restore / Uninstall

The uninstall process restores the original Creality GUI service.

To remove GuppyScreen and restore the original Creality configuration:

SSH into the printer and go to the GuppyScreen installation directory:

```sh
cd /usr/data/GuppyScreen-K1C-2025
./uninstall
```

The uninstaller is designed to restore:

```
disabled.CS60gui_service
```

back to:

```
CS60gui_service
```

Original files are preserved whenever possible.

---

# 🧩 Troubleshooting

## 🖥️ GuppyScreen does not start

Check:

```
/usr/data/guppyscreen/
```

and verify that the executable exists.

Check the startup service:

```
/usr/apps/etc/init.d/S57guppy_service
```

---

## 👆 Touchscreen does not work

Verify:

```
/dev/input/event1
```

is available and matches the touchscreen device.

---

## 🖼️ Display problems

Verify:

```
/dev/fb1
```

is available and matches the expected framebuffer.

The supported configuration is:

```
Virtual framebuffer: 800x960
Physical display: 800x480
32 bpp
jzfb framebuffer driver
```

---

# 🤝 Contributing

Community testing, compatibility reports and improvements are welcome.

When reporting issues, include:

- Printer model
- Firmware version
- Hardware information
- Error messages
- Relevant logs

---

# ⚠️ Final Disclaimer

This project is provided **as-is**.

Installing third-party software on a rooted 3D printer always carries risks. Always keep backups and make sure you understand the changes before installing.

---

<p align="center">
  <strong>Made for the Creality K1C community</strong> 🧡
</p>

---

## 📂 Corresponding Source Code

The K1C 2025/2026 adaptation is developed and built from source in a separate repository:

- **Development and source repository:** https://github.com/SnorritxD/GuppyScreen-Creality-Development

That repository is where the GuppyScreen source is modified, maintained, and built for Creality hardware. This repository is the K1C 2025/2026 installation and distribution repository; it contains the installer and the GuppyScreen executable used by the installation.

The Development repository may also contain ongoing work that is not included in a published executable. The exact source snapshot and SHA-256 for the currently published executable are recorded in [BINARY_PROVENANCE.md](BINARY_PROVENANCE.md). Keep that record updated whenever the executable changes.

The Development repository is maintained separately; the same source changes do not need to be copied into this installation repository.

---

## 📜 Original Project, Credits & License

This project is based on **GuppyScreen**, originally created by **ballaswag**.

- Original project: https://github.com/ballaswag/guppyscreen
- Original author and upstream maintainer: [@ballaswag](https://github.com/ballaswag)
- This repository contains modifications and adaptations for the Creality K1C 2025/2026, including support for the Ingenic X2600 platform.
- Changes in this repository are maintained separately from the original project. They are not an official release of the upstream GuppyScreen project.

The original GuppyScreen project is licensed under the **GNU General Public License v3.0 (GPL-3.0)**. This repository includes the GPL-3.0 license in the `LICENSE` file. The applicable GPL terms govern distribution of the covered GuppyScreen-derived work and its modifications.

Separate license terms apply to bundled libraries, fonts, and icons. Their full notices are collected in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and [LICENSES/third-party/](LICENSES/third-party/). The root [LICENSE](LICENSE) applies to the covered GuppyScreen-derived work described above, not as a blanket license for every repository file.

Modifications for this K1C 2025/2026 adaptation are maintained in this repository from **30 November 2026** onward.


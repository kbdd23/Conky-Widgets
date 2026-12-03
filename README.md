# Conky-Widgets
A pack of useful productivity information widgets.

---

This is a compilation of different independently but inter-connected conky widgets that i made to myself. Helps tracking down a lot of productivity and machine information quickly.

## Apps

-**Clock**: Date & Time + UTC+0 state

-**Sys Monitor**: Temperature, CPU charge, RAM usage and SWAP state

-**Disk**: Storage and usage indicators

-**Uptime**: Uptime information

-**Network**: Ping and traffic information

-**pkg**: Packages that can be updated

-**Battery**: Capacity, remain battery, usage and alerts by percentage

-**Process**: Show the most consuming processes

-**Pending**: Deadline reminder 

-**Goals**: Time remaining reminder

-**Grades**: Academic save grade system 

-**Weather**: Climatic information

## How it looks

<img width="1354" height="705" alt="imagen" src="https://github.com/user-attachments/assets/694b28df-d923-4443-8bec-13001555d397" />

---

## Widgets in detail

- **Clock** (redraws every second): a 44px bold time with the date underneath. Left click toggles between local time and UTC+0. The toggle is handled by a background daemon that asks the X server which window is actually under the pointer, so a click on a window covering the clock does not switch it. Requires `xinput`, `xdotool` and `xwininfo`.
- **Sys Monitor** (every second): CPU package temperature, CPU load, RAM used over total and a swap indicator made of stars (`*` up to 20%, `**` up to 50%, `***` above that). Requires `lm-sensors`.
- **Disk** (every two seconds): used and total space in GiB for one mount point, plus combined read and write activity. The mount defaults to `$HOME` and can be overridden.
- **Uptime** (every second): system uptime as `HH:MM:SS`, read from `/proc/uptime`.
- **Network** (every second): download and upload speed of the interface detected at load time plus a ping measurement. Restart the widget after switching networks.
- **pkg** (every two minutes): number of upgradable packages through `apt-get --just-print`. On non-Debian systems it degrades to `--` instead of failing.
- **Battery** (every 30 seconds): energy delta since the previous read, charge percentage and energy over capacity in Wh. A `!` flags a critical level (20% or lower) or a full battery still charging, and a `*` marks normal charging. Requires `upower`.
- **Process** (every second): the heaviest processes above 5% CPU, up to five, with names truncated to twelve characters. When nothing is heavy it prints a calm face.
- **Pending** (every 30 seconds): countdown to deadlines, nearest first. Expired lines are deleted automatically.
- **Goals** (every second): countdown with days, hours, minutes and seconds. Expired goals are removed and the previous file is kept as a backup. A date that cannot be parsed is shown with `?` instead of being discarded.
- **Grades** (every 30 seconds): academic grades aligned on the right, padded with `*` until the expected number of evaluations is reached.
- **Weather** (every ten minutes): a Meteored page scraped for temperature and humidity, with a sun or moon drawn in ASCII depending on the hour.

**Important note:** The widgets were though to fit in a wallpaper in a 1366x768 resolution screen, Expect troubles in resolution, can be fixed by changing manually the dimensions on every widget.

## Data files

Three widgets read a plain text file named `data.txt` placed next to their script. One entry per line, fields separated by a pipe, lines starting with `#` ignored.

- `pending/data.txt` (format `Name|YYYY-MM-DDTHH:MM`): the countdown is computed against that timestamp and the line is deleted once it expires.
- `goals/data.txt` (format `Name|YYYY-MM-DD` or `Name|YYYY-MM-DDTHH:MM`): the same countdown with seconds, but only lines that actually expired are rewritten to disk.
- `grades/data.txt` (format `Subject|nNgrade1, grade2, ...`): the `nN` prefix declares how many evaluation slots exist (`4N6.0, 5.5` renders as `[6.0, 5.5, *, *]`), capped at five slots. Lines without the prefix are printed as raw text.
- An empty or missing file renders a single `--` instead of an error.

## Configuration

Everything has a default, and only one value is strictly required.

- `WEATHER_URL` (required by `weather`, a Meteored URL for your city; without it the widget prints `--`).
- `DISK_MOUNT` (optional, the mount point used by `disk`, defaults to `$HOME`).
- `CONKY_WIDGETS_DIR` (optional, the base directory where the confs look for their scripts, defaults to `$HOME/.config/conky`).
- `~/.config/conkyWidgets/config.env` (values saved by `init.py`, permissions `600`).

## Colors and layout

- `#00AA00` is the primary color, used by the clock, the system monitor, the network, disk, packages, battery, weather and process widgets. This can be change in any moment to the color that you most like.
- `#009900` is a darker green, used by the three data widgets (goals, pending, grades) to separate "your information" from "machine information".
- Background is fully transparent (ARGB value 0) over a black desktop, with borders drawn in the same green as the text.
- Typography is DejaVu Sans Mono throughout (size 8 for grades, 9 for most widgets, 10 for the clock header and weather, 44 bold for the time).
- The circuit-style separators under the panels are static ASCII, drawn by hand and not generated by any script.

## Language

The project is written in Spanish (variable names, comments inside the widgets and every string printed on screen). There is no translation layer: to translate a widget, edit the literal strings in its `.sh` file or in its `.conf` file. The README stays in English because it is planned to be a future trasnlation layer.

## Getting started

- `python3 init.py` (interactive menu that analyzes every widget, configures the missing ones, verifies dependencies and installs the pack).
- `python3 init.py --check` (prints how many widgets still need attention and exits with code 1 if there are any, useful for scripting).
- `python3 init.py --only weather` (limits the run to a single widget).
- `python3 init.py --instalar --yes` (copies the widgets to `~/.config/conky`, backs up what it overwrites, preserves existing `data.txt` files and writes the autostart entries).

---

## Base Wallpaper

**Made by myself, the color can be changed to any color you like if you re-color it**

<img width="1031" height="579" alt="circuitgreen_background" src="https://github.com/user-attachments/assets/4bc74f9a-c98b-47e8-948f-ffc81b2f9f3b" />


#!/usr/bin/env python3
"""Inicializador de conkyWidgets: detecta, configura, verifica e instala los widgets."""

import argparse
import os
import shutil
import sys
from datetime import datetime
from pathlib import Path

REPO_DIR = Path(__file__).resolve().parent
HOME_DIR = Path.home()
XDG_CONFIG = Path(os.environ.get("XDG_CONFIG_HOME", HOME_DIR / ".config"))
STATE_DIR = XDG_CONFIG / "conkyWidgets"
STATE_FILE = STATE_DIR / "config.env"
INSTALL_DIR = Path(os.environ.get("CONKY_WIDGETS_DIR", HOME_DIR / ".config" / "conky"))
AUTOSTART_DIR = XDG_CONFIG / "autostart"

WIDGETS = [
    {
        "name": "battery",
        "entry": "battery.conf",
        "commands": ["upower"],
        "required_config": [],
        "optional_config": [],
        "data_file": None,
        "data_template": None,
        "daemon": None,
    },
    {
        "name": "clock",
        "entry": "clock.conf",
        "commands": ["xinput", "xdotool", "xwininfo"],
        "required_config": [],
        "optional_config": [],
        "data_file": None,
        "data_template": None,
        "daemon": "clock-toggle.sh",
    },
    {
        "name": "disk",
        "entry": "disk.conf",
        "commands": ["df"],
        "required_config": [],
        "optional_config": ["DISK_MOUNT"],
        "data_file": None,
        "data_template": None,
        "daemon": None,
    },
    {
        "name": "goals",
        "entry": "goals.conf",
        "commands": [],
        "required_config": [],
        "optional_config": [],
        "data_file": "data.txt",
        "data_template": "Meta de ejemplo|2099-12-31T23:59",
        "daemon": None,
    },
    {
        "name": "grades",
        "entry": "grades.conf",
        "commands": [],
        "required_config": [],
        "optional_config": [],
        "data_file": "data.txt",
        "data_template": "Asignatura de ejemplo|4N6.0, 5.5",
        "daemon": None,
    },
    {
        "name": "network",
        "entry": "network.conf",
        "commands": ["ip", "ping"],
        "required_config": [],
        "optional_config": [],
        "data_file": None,
        "data_template": None,
        "daemon": None,
    },
    {
        "name": "pending",
        "entry": "pending.conf",
        "commands": [],
        "required_config": [],
        "optional_config": [],
        "data_file": "data.txt",
        "data_template": "Pendiente de ejemplo|2099-12-31T23:59",
        "daemon": None,
    },
    {
        "name": "pkg",
        "entry": "pkg.conf",
        "commands": [],
        "optional_commands": ["apt-get"],
        "required_config": [],
        "optional_config": [],
        "data_file": None,
        "data_template": None,
        "daemon": None,
    },
    {
        "name": "process",
        "entry": "process.conf",
        "commands": ["ps"],
        "required_config": [],
        "optional_config": [],
        "data_file": None,
        "data_template": None,
        "daemon": None,
    },
    {
        "name": "system",
        "entry": "system.conf",
        "commands": ["sensors", "free"],
        "required_config": [],
        "optional_config": [],
        "data_file": None,
        "data_template": None,
        "daemon": None,
    },
    {
        "name": "uptime",
        "entry": "uptime.conf",
        "commands": ["awk"],
        "required_config": [],
        "optional_config": [],
        "data_file": None,
        "data_template": None,
        "daemon": None,
    },
    {
        "name": "weather",
        "entry": "weather.conf",
        "commands": ["curl"],
        "required_config": ["WEATHER_URL"],
        "optional_config": [],
        "data_file": None,
        "data_template": None,
        "daemon": None,
    },
]

STATUS_LABEL = {"ok": "listo", "aviso": "aviso", "falta": "falta"}
MENU_TEXT = """
┌────────────────────────────────────────────────┐
│  1) Configurar todos                           │
│  2) Configurar manual                          │
│  3) Ver estado y configuraciones               │
│  4) Verificar dependencias                     │
│  5) Instalar / sincronizar en ~/.config/conky  │
│  6) Salir                                      │
└────────────────────────────────────────────────┘
"""


def load_state():
    values = {}
    if not STATE_FILE.exists():
        return values
    for line in STATE_FILE.read_text(encoding="utf-8").splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("#") or "=" not in stripped:
            continue
        key, _, value = stripped.partition("=")
        values[key.strip()] = value.strip()
    return values


def save_state(values):
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    content = "".join(f"{key}={value}\n" for key, value in sorted(values.items()))
    STATE_FILE.write_text(content, encoding="utf-8")
    STATE_FILE.chmod(0o600)


def command_exists(command):
    return shutil.which(command) is not None


def widget_issues(widget, state):
    issues = []
    severity = "ok"

    for command in widget["commands"]:
        if not command_exists(command):
            issues.append(command)
            severity = "falta"

    for key in widget["required_config"]:
        if not state.get(key):
            issues.append(key)
            severity = "falta"

    data_file = widget["data_file"]
    if data_file:
        data_path = REPO_DIR / widget["name"] / data_file
        if not data_path.exists() or data_path.stat().st_size == 0:
            issues.append(f"{data_file} sin contenido")
            severity = "falta"

    if severity == "ok":
        for command in widget.get("optional_commands", []):
            if not command_exists(command):
                issues.append(f"requiere {command}")
                severity = "aviso"

    return severity, issues


def analyze(state, only=None):
    results = []
    for widget in WIDGETS:
        if only and widget["name"] != only:
            continue
        severity, issues = widget_issues(widget, state)
        results.append((widget, severity, issues))
    return results


def describe_issues(issues):
    if not issues:
        return ""
    detail = issues[0]
    if len(issues) > 1:
        detail += f" (+{len(issues) - 1})"
    return detail


def print_analysis(results):
    print(f"\nAnalizando widgets...            [{len(results)} encontrados]\n")
    for widget, severity, issues in results:
        label = STATUS_LABEL[severity]
        print(f"  {widget['name']:<10} {label:<6} {describe_issues(issues)}".rstrip())
    pending = sum(1 for _, severity, _ in results if severity != "ok")
    ready = len(results) - pending
    print(f"\n  [{pending}] widgets por configurar · [{ready}] listos")


def ask_yes_no(question, default=True):
    hint = "S/n" if default else "s/N"
    try:
        answer = input(f"{question} [{hint}] ").strip().lower()
    except EOFError:
        return default
    if not answer:
        return default
    return answer in ("s", "si", "sí", "y", "yes")


def configure_widget(widget, state, auto):
    changed = False
    keys = widget["required_config"] + widget["optional_config"]

    for key in keys:
        current = state.get(key, "")
        is_required = key in widget["required_config"]
        if current and not auto:
            answer = input(f"  {widget['name']} · {key} [{current}]: ").strip()
            if answer:
                state[key] = answer
                changed = True
            continue
        if current:
            continue
        prompt = f"  {widget['name']} · {key}: "
        if not is_required:
            prompt = f"  {widget['name']} · {key} (opcional): "
        try:
            answer = input(prompt).strip()
        except EOFError:
            answer = ""
        if answer:
            state[key] = answer
            changed = True

    data_file = widget["data_file"]
    if data_file:
        data_path = REPO_DIR / widget["name"] / data_file
        if not data_path.exists() or data_path.stat().st_size == 0:
            create = True
            if not auto:
                create = ask_yes_no(f"  crear {data_file} con una línea de ejemplo?", default=True)
            if create:
                data_path.write_text(widget["data_template"] + "\n", encoding="utf-8")
                print(f"  {widget['name']} · {data_file} creado")
                changed = True

    return changed


def configure_all(state, auto):
    changed = False
    for widget, severity, issues in analyze(state):
        if severity == "ok":
            continue
        if not auto:
            print(f"\n  --- {widget['name']} ---")
        changed = configure_widget(widget, state, auto) or changed
    save_state(state)
    print("\n  configuración guardada en", STATE_FILE)
    return changed


def configure_interactive(state):
    for widget, severity, issues in analyze(state):
        if severity == "ok":
            continue
        print(f"\n  --- {widget['name']} ({describe_issues(issues)}) ---")
        configure_widget(widget, state, auto=False)
        save_state(state)
        try:
            input("  enter para continuar...")
        except EOFError:
            break


def show_status(state, results):
    print(f"\n  configuración: {STATE_FILE}")
    print(f"  destino:       {INSTALL_DIR}")
    print("")
    for widget, severity, issues in results:
        print(f"  {widget['name']:<10} {STATUS_LABEL[severity]:<6} {describe_issues(issues)}".rstrip())
    if state:
        print("\n  valores guardados:")
        for key, value in sorted(state.items()):
            print(f"    {key}={value}")
    else:
        print("\n  sin valores guardados")


def check_dependencies():
    required = {}
    for widget in WIDGETS:
        for command in widget["commands"]:
            required.setdefault(command, set()).add(widget["name"])
        for command in widget.get("optional_commands", []):
            required.setdefault(command, set()).add(widget["name"])

    print("\n  dependencias:\n")
    missing = []
    for command in sorted(required):
        users = ", ".join(sorted(required[command]))
        if command_exists(command):
            print(f"    ok      {command:<10} {users}")
        else:
            print(f"    FALTA   {command:<10} {users}")
            missing.append(command)

    if missing:
        print("\n  instalar en Debian/Mint:")
        print("    sudo apt install " + " ".join(missing))
    else:
        print("\n  todas las dependencias presentes")


def install_widgets(results, state, assume_yes):
    timestamp = datetime.now().strftime("%Y%m%d-%H%M%S")
    backup_dir = INSTALL_DIR.parent / f"conky.bak-{timestamp}"

    pending = [widget for widget, severity, _ in results if severity == "falta"]
    if pending and not assume_yes:
        names = ", ".join(widget["name"] for widget in pending)
        print(f"\n  pendientes: {names}")
        if not ask_yes_no("  instalar igualmente?", default=False):
            return False

    if not assume_yes and not ask_yes_no(f"  copiar {len(results)} widgets a {INSTALL_DIR}?", default=True):
        return False

    INSTALL_DIR.mkdir(parents=True, exist_ok=True)
    AUTOSTART_DIR.mkdir(parents=True, exist_ok=True)
    copied = 0
    preserved = 0

    for index, (widget, severity, issues) in enumerate(results):
        source_dir = REPO_DIR / widget["name"]
        target_dir = INSTALL_DIR / widget["name"]
        target_dir.mkdir(parents=True, exist_ok=True)

        for source in sorted(source_dir.iterdir()):
            if not source.is_file():
                continue
            target = target_dir / source.name
            if widget["data_file"] and source.name == widget["data_file"] and target.exists():
                preserved += 1
                continue
            if target.exists():
                backup_target = backup_dir / widget["name"] / source.name
                backup_target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(target, backup_target)
            shutil.copy2(source, target)
            if source.suffix == ".sh":
                target.chmod(0o755)
            copied += 1

        entry = widget["entry"]
        desktop_path = AUTOSTART_DIR / f"conky-{widget['name']}.desktop"
        desktop_path.write_text(
            "[Desktop Entry]\n"
            "Type=Application\n"
            f'Exec=sh -c "sleep {index}; conky -c $HOME/.config/conky/{widget["name"]}/{entry}"\n'
            "Hidden=false\n"
            "NoDisplay=false\n"
            "X-GNOME-Autostart-enabled=true\n"
            f"Name=Conky {widget['name']}\n"
            f"Comment=Widget {widget['name']} de conkyWidgets\n",
            encoding="utf-8",
        )

        daemon = widget.get("daemon")
        if daemon:
            daemon_desktop = AUTOSTART_DIR / f"conky-{widget['name']}-daemon.desktop"
            daemon_desktop.write_text(
                "[Desktop Entry]\n"
                "Type=Application\n"
                f'Exec=sh -c "sleep {index + 7}; $HOME/.config/conky/{widget["name"]}/{daemon}"\n'
                "Hidden=false\n"
                "NoDisplay=false\n"
                "X-GNOME-Autostart-enabled=true\n"
                f"Name=Conky {widget['name']} daemon\n"
                f"Comment=Daemon del widget {widget['name']}\n",
                encoding="utf-8",
            )

    print(f"\n  copiados: {copied} archivos")
    if preserved:
        print(f"  preservados: {preserved} archivos de datos existentes")
    if backup_dir.exists():
        print(f"  respaldo: {backup_dir}")
    print("\n  aplicar ahora con:")
    print('    pkill conky; for f in "$HOME"/.config/conky/*/*.conf; do nohup conky -c "$f" >/dev/null 2>&1 & done')
    return True


def show_menu():
    print(MENU_TEXT)
    try:
        return input("opción > ").strip()
    except EOFError:
        return "6"


def main():
    parser = argparse.ArgumentParser(description="Inicializador de conkyWidgets")
    parser.add_argument("--check", action="store_true", help="solo informa y sale con 1 si hay pendientes")
    parser.add_argument("--only", help="limita la operación a un widget")
    parser.add_argument("--configurar", action="store_true", help="configura todo sin menú")
    parser.add_argument("--instalar", action="store_true", help="instala sin menú")
    parser.add_argument("--yes", action="store_true", help="responde sí a todas las confirmaciones")
    arguments = parser.parse_args()

    state = load_state()
    results = analyze(state, arguments.only)

    if not results:
        print(f"widget desconocido: {arguments.only}")
        return 1

    print_analysis(results)

    if arguments.check:
        pending = sum(1 for _, severity, _ in results if severity != "ok")
        return 1 if pending else 0

    if arguments.configurar:
        configure_all(state, auto=True)
        results = analyze(state, arguments.only)
        print_analysis(results)
        return 0

    if arguments.instalar:
        install_widgets(results, state, arguments.yes)
        return 0

    while True:
        choice = show_menu()
        if choice == "1":
            configure_all(state, auto=True)
            results = analyze(state, arguments.only)
            print_analysis(results)
        elif choice == "2":
            configure_interactive(state)
            results = analyze(state, arguments.only)
            print_analysis(results)
        elif choice == "3":
            show_status(state, results)
        elif choice == "4":
            check_dependencies()
        elif choice == "5":
            install_widgets(results, state, arguments.yes)
        elif choice == "6":
            print("\n  hasta luego.\n")
            return 0
        else:
            print("  opción inválida")


if __name__ == "__main__":
    sys.exit(main())

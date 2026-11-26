#!/usr/bin/env python3
import json
import subprocess
import sys
import shutil

MOD_NAMES = [
    (64, "SUPER"),
    (8, "ALT"),
    (4, "CTRL"),
    (1, "SHIFT"),
]

KEY_REPLACEMENTS = {
    "RETURN": "Enter",
    "bracketleft": "[",
    "bracketright": "]",
    "comma": ",",
    "period": ".",
    "slash": "/",
    "semicolon": ";",
    "equal": "=",
    "minus": "-",
    "mouse:272": "Mouse Left Click",
    "mouse:273": "Mouse Right Click",
    "mouse_down": "Mouse Wheel Down",
    "mouse_up": "Mouse Wheel Up",
}

def format_chord(modmask, key):
    mods = []
    remaining = modmask
    for mask, name in MOD_NAMES:
        if remaining & mask == mask:
            mods.append(name)
            remaining -= mask
    
    clean_key = KEY_REPLACEMENTS.get(key, key)
    if mods:
        return " + ".join(mods) + " + " + clean_key
    return clean_key

def get_binds():
    try:
        raw = subprocess.check_output(["hyprctl", "binds", "-j"], text=True)
        return json.loads(raw)
    except Exception as e:
        print(f"Error fetching binds: {e}", file=sys.stderr)
        return []

def main():
    backend = "noctalia"
    if "--rofi" in sys.argv:
        backend = "rofi"
    elif "--noctalia" in sys.argv:
        backend = "noctalia"
    elif not shutil.which("noctalia") and shutil.which("rofi"):
        backend = "rofi"

    binds = get_binds()
    if not binds:
        sys.exit(1)

    # Collect entries with formatted chords
    entries = []
    seen = set()

    for b in binds:
        modmask = b.get("modmask", 0)
        key = b.get("key", "")
        desc = b.get("description", "").strip()

        # Ignore raw internal submap exits or unhelpful mouse bindings if no description
        if not desc and b.get("dispatcher") == "__lua":
            continue

        chord = format_chord(modmask, key)
        key_id = (chord, desc)
        if key_id in seen:
            continue
        seen.add(key_id)

        entries.append((chord, desc or "Custom action"))

    # Group / Sort entries logically
    def sort_key(item):
        chord, desc = item
        # Priority order for modifiers
        prio = 5
        if "SUPER" in chord and "SHIFT" not in chord and "ALT" not in chord:
            prio = 1
        elif "ALT" in chord and "SHIFT" not in chord:
            prio = 2
        elif "SHIFT" in chord:
            prio = 3
        elif "XF86" in chord:
            prio = 4
        return (prio, chord)

    entries.sort(key=sort_key)

    # Calculate padding for clean alignment
    max_len = max((len(c) for c, _ in entries), default=24)
    col_width = max(max_len + 4, 28)

    lines = []
    for chord, desc in entries:
        lines.append(f"{chord:<{col_width}} │  {desc}")

    content = "\n".join(lines)

    if "--print" in sys.argv:
        print(content)
        return

    if backend == "noctalia" and shutil.which("noctalia"):
        proc = subprocess.Popen(
            ["noctalia", "dmenu", "-p", "Keybindings"],
            stdin=subprocess.PIPE,
            text=True
        )
        proc.communicate(input=content)
    else:
        # Use rofi
        proc = subprocess.Popen(
            [
                "rofi",
                "-dmenu",
                "-i",
                "-p", "⌨ Keybindings",
                "-mesg", "Type to filter • Esc to close",
                "-theme-str", "window { width: 800px; border-radius: 12px; } listview { lines: 18; }",
            ],
            stdin=subprocess.PIPE,
            text=True
        )
        proc.communicate(input=content)

if __name__ == "__main__":
    main()

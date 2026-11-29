#!/usr/bin/env python3
import json
import os
import subprocess
import sys
import time
from pathlib import Path
from datetime import datetime

RESET = "\033[0m"


def fg(r, g, b):
    return f"\033[38;2;{r};{g};{b}m"


GREEN = fg(80, 200, 120)
YELLOW = fg(220, 190, 60)
RED = fg(225, 90, 80)
DIM = fg(95, 95, 95)
FIVE_H = fg(255, 176, 0)
SEVEN_D = fg(120, 90, 25)
CYAN = fg(110, 200, 220)

BAR_WIDTH = 16


def clamp_pct(v):
    try:
        v = float(v)
    except (TypeError, ValueError):
        return 0.0
    return max(0.0, min(100.0, v))


def cells(pct):
    return int(round(clamp_pct(pct) * BAR_WIDTH / 100.0))


def context_bar(pct):
    pct = clamp_pct(pct)
    filled = cells(pct)
    color = RED if pct >= 90 else YELLOW if pct >= 70 else GREEN
    bar = color + "▬" * filled + DIM + "▬" * (BAR_WIDTH - filled) + RESET
    return f"ctx ▕{bar}▏ {int(pct)}%"


def limit_bar(rate):
    five = rate.get("five_hour") or {}
    seven = rate.get("seven_day") or {}

    has_five = "used_percentage" in five
    has_seven = "used_percentage" in seven

    five_cells = cells(five.get("used_percentage")) if has_five else 0
    seven_cells = cells(seven.get("used_percentage")) if has_seven else 0

    out = []
    for i in range(BAR_WIDTH):
        if i < five_cells:
            out.append(FIVE_H + "▬")
        elif i < seven_cells:
            out.append(SEVEN_D + "▬")
        else:
            out.append(DIM + "▬")
    bar = "".join(out) + RESET

    five_txt = f"{int(round(clamp_pct(five['used_percentage'])))}%" if has_five else "--"
    seven_txt = f"{int(round(clamp_pct(seven['used_percentage'])))}%" if has_seven else "--"

    resets_at = five.get("resets_at")
    if isinstance(resets_at, (int, float)):
        reset_txt = datetime.fromtimestamp(resets_at).strftime("%H:%M")
    else:
        reset_txt = "--:--"

    return f"lim ▕{bar}▏ {five_txt}/{seven_txt} ({reset_txt})"


RATE_FILE = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "claude-code" / "rate_limits.json"


def save_rate(rate):
    try:
        RATE_FILE.parent.mkdir(parents=True, exist_ok=True)
        tmp = RATE_FILE.with_suffix(".tmp")
        tmp.write_text(json.dumps({**rate, "updated_at": int(time.time())}))
        tmp.replace(RATE_FILE)
    except OSError:
        pass


def record_to_claude_analysis(raw):
    try:
        proc = subprocess.Popen(
            ["claude-analysis", "record", "rate-limits"],
            stdin=subprocess.PIPE,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            start_new_session=True,
        )
        proc.stdin.write(raw)
        proc.stdin.close()
    except OSError:
        pass


def main():
    raw = sys.stdin.buffer.read()
    record_to_claude_analysis(raw)
    try:
        data = json.loads(raw)
    except ValueError:
        data = {}
    if not isinstance(data, dict):
        data = {}

    model = (data.get("model") or {}).get("display_name") or "?"
    cwd = (data.get("workspace") or {}).get("current_dir") or data.get("cwd") or ""
    dirname = cwd.rstrip("/").rsplit("/", 1)[-1] or cwd or "?"

    ctx = (data.get("context_window") or {}).get("used_percentage")

    print(f"{CYAN}{model}{RESET}  📁 {dirname}")

    line2 = context_bar(ctx)
    rate = data.get("rate_limits")
    if rate:
        save_rate(rate)
        line2 += "  " + limit_bar(rate)
    else:
        line2 += f"  lim {DIM}(待機中…){RESET}"
    print(line2)


if __name__ == "__main__":
    main()

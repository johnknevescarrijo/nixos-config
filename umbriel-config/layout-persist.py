#!/usr/bin/env python3
"""Persist and restore the last active Umbriel workspace layout across sessions."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import time

VALID_LAYOUTS = {"scrolling", "dwindle", "master", "stacking"}
STATE_DIR = Path(os.environ.get("XDG_STATE_HOME", Path.home() / ".local/state")) / "umbriel"
STATE_FILE = STATE_DIR / "last-layout"
UMBRIEL_BIN = shutil.which("umbriel") or "/run/current-system/sw/bin/umbriel"


def read_saved_layout() -> str | None:
    try:
        value = STATE_FILE.read_text(encoding="utf-8").strip()
    except OSError:
        return None
    return value if value in VALID_LAYOUTS else None


def save_layout(layout: str) -> None:
    if layout not in VALID_LAYOUTS:
        return
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    tmp_file = STATE_DIR / "last-layout.tmp"
    tmp_file.write_text(f"{layout}\n", encoding="utf-8")
    os.replace(tmp_file, STATE_FILE)


def restore_layout(layout: str) -> None:
    # Retry briefly in case the Umbriel IPC socket is still initializing.
    for _ in range(15):
        res = subprocess.run(
            [UMBRIEL_BIN, "config", "set", "layout.mode", f'"{layout}"'],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            check=False,
        )
        if res.returncode == 0:
            return
        time.sleep(0.3)


def watch_workspaces() -> None:
    last_ws_id: str | None = None
    last_layout: str | None = None

    proc = subprocess.Popen(
        [UMBRIEL_BIN, "subscribe", "workspaces"],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
    )
    assert proc.stdout is not None

    try:
        for raw_line in proc.stdout:
            line = raw_line.strip()
            if not line:
                continue
            try:
                payload = json.loads(line)
            except json.JSONDecodeError:
                continue

            if payload.get("event") != "workspaces":
                continue

            workspaces = payload.get("data")
            if not isinstance(workspaces, list):
                continue

            focused = next((ws for ws in workspaces if ws.get("focused")), None)
            if not focused:
                continue

            ws_id = focused.get("id")
            layout = focused.get("layout")
            if not isinstance(ws_id, str) or layout not in VALID_LAYOUTS:
                continue

            if last_ws_id is None:
                last_ws_id = ws_id
                last_layout = layout
                if not STATE_FILE.exists():
                    save_layout(layout)
            else:
                if ws_id == last_ws_id and layout != last_layout:
                    save_layout(layout)
                last_ws_id = ws_id
                last_layout = layout
    finally:
        proc.terminate()
        proc.wait()


def main() -> int:
    saved = read_saved_layout()
    if saved:
        restore_layout(saved)

    while True:
        try:
            watch_workspaces()
        except Exception as exc:
            print(f"umbriel-layout-persist error: {exc}", file=sys.stderr, flush=True)
        time.sleep(1.0)


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Temporary isolated-X capture helper for inspecting the Phase 2 scene."""
import os
import subprocess
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
display_server = subprocess.Popen(
    ["Xvfb", "-displayfd", "1", "-screen", "0", "1280x720x24"],
    stdout=subprocess.PIPE,
    stderr=subprocess.DEVNULL,
    text=True,
)
display = display_server.stdout.readline().strip()
env = os.environ.copy()
env["DISPLAY"] = f":{display}"
log = open("/tmp/hackerroot-godot-preview.log", "w", encoding="utf-8")
game = subprocess.Popen(["godot", "--path", str(ROOT / "godot")], cwd=ROOT, env=env, stdout=log, stderr=subprocess.STDOUT)
try:
    time.sleep(14)
    subprocess.run(["xdotool", "mousemove", "640", "394", "click", "1"], env=env, check=True)
    time.sleep(5)
    subprocess.run(["import", "-window", "root", "/tmp/hackerroot-character-creation.png"], env=env, check=True)
    print("Captured /tmp/hackerroot-character-creation.png")
finally:
    game.terminate()
    try:
        game.wait(timeout=3)
    except subprocess.TimeoutExpired:
        game.kill()
    display_server.terminate()
    display_server.wait(timeout=3)
    log.close()

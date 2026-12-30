#!/usr/bin/env python3
"""Fails if the project holds something private, or a change gives the app new powers.

GitHub runs this on every upload and pull request. To run it yourself: python3 safety_check.py
It is a tripwire, not a guarantee: still read any change before you accept or run it.
"""
import json, os, plistlib, re, subprocess, sys

SCRIPTS = {"install.sh", "backup.sh", "add-words.py", "safety_check.py"}
PRIVATE = {
    "a secret key": r"sk-ant-[A-Za-z0-9_-]{10}|gh[pousr]_[A-Za-z0-9]{30}|github_pat_[A-Za-z0-9_]{30}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY",
    "an email address": r"(?<![\w.+-])(?![\w.+-]*noreply)[\w.+-]+@(?!users\.noreply)[\w-]+(\.[\w-]+)*\.[A-Za-z]{2,}\b",
    "a path with your username": r"/Users/(?!Shared\b)[A-Za-z0-9._-]+",
}
# Things that would let a build run hidden commands, pull in outside code or reach the internet.
IN_PROJECT = r"PBXShellScriptBuildPhase|shellScript|PBXBuildRule|SwiftPackageReference|ScriptContent|ENABLE_(OUTGOING|INCOMING)_NETWORK"
IN_SWIFT = r"URLSession|NWConnection|import Network|NSAppleScript|\bProcess\(|dlopen"

problems = []
files = subprocess.run(["git", "ls-files", "-z"], capture_output=True, text=True, check=True).stdout.split("\0")[:-1]

for path in files:
    if os.path.islink(path):
        problems.append(f"{path}: is a shortcut to another file")
        continue
    with open(path, "rb") as f:
        data = f.read()
    if path.startswith("Audio/"):
        if not (path.endswith(".mp3") and len(data) < 200_000 and data[:2] in (b"ID", b"\xff\xfb", b"\xff\xf3")):
            problems.append(f"{path}: is not a small mp3 recording")
        continue
    if path.lower().endswith((".png", ".jpg", ".jpeg")):
        continue
    text = data.decode("utf-8", "replace")
    for name, pattern in PRIVATE.items():
        if re.search(pattern, text):
            problems.append(f"{path}: looks like it holds {name}")
    if path.endswith((".sh", ".py", ".command")) and path not in SCRIPTS:
        problems.append(f"{path}: is a new script")
    if ".xcodeproj/" in path and re.search(IN_PROJECT, text):
        problems.append(f"{path}: the Xcode project would run a script, add outside code or use the network")
    if path.endswith(".swift") and re.search(IN_SWIFT, text):
        problems.append(f"{path}: has code that uses the network or starts other programs")
    if path.endswith(".entitlements") and plistlib.loads(data) != {"com.apple.security.app-sandbox": True}:
        problems.append(f"{path}: the app's permissions changed (it should only be sandboxed)")

with open("Words.json", encoding="utf-8") as f:
    for entry in json.load(f):
        if not re.fullmatch(r"[A-Za-z][A-Za-z' -]*", entry["word"]):
            problems.append(f"Words.json: unusual word {entry['word']!r}")

for problem in problems:
    print("PROBLEM", problem)
print(f"Checked {len(files)} files: " + (f"{len(problems)} problem(s)." if problems else "all clear."))
sys.exit(1 if problems else 0)

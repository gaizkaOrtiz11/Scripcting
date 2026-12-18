#!/usr/bin/env python3
import os
import sys
from datetime import datetime

if len(sys.argv) != 2:
    print(f"Usage: {sys.argv[0]} directory")
    sys.exit(1)

directory = sys.argv[1]
if not os.path.isdir(directory):
    print(f"Error: {directory} is not a directory")
    sys.exit(1)

print(f"Arguments: {directory}")

files = []
for root, dirs, names in os.walk(directory):
    for name in names:
        path = os.path.join(root, name)
        if os.path.isfile(path) and not os.path.islink(path):
            mtime = datetime.fromtimestamp(os.path.getmtime(path)).replace(second=0, microsecond=0)
            files.append((mtime, os.path.relpath(path, directory)))

files.sort()

print("b) Results:")
for mtime, rel in files:
    print(f"{rel} {mtime:%Y-%m-%d %H:%M}")

hours = {}
for mtime, rel in files:
    hours[mtime.hour] = hours.get(mtime.hour, 0) + 1

print()
print("c) Results:")
print("Hour - Number of files - Bar")
for hour in sorted(hours):
    print(f"{hour:02d} - {hours[hour]} - {'#' * hours[hour]}")

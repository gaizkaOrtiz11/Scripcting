#!/bin/bash
source "$(dirname "$0")/backup.lib"

if [ $# -ne 1 ]; then
    echo "Usage: $0 YYYYMMDD"
    exit 1
fi

check_date "$1"

if [ ! -d "$FILES" ]; then
    echo "Directory $FILES not found"
    exit 1
fi

make_full "$1"

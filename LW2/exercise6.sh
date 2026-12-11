#!/bin/bash
source "$(dirname "$0")/backup.lib"

if [ $# -ne 2 ] || [[ ! $1 =~ ^(full|incremental)$ ]]; then
    echo "Usage: $0 full|incremental YYYYMMDD"
    exit 1
fi

type=$1
date=$2
check_date "$date"

if [ ! -d "$FILES" ]; then
    echo "Directory $FILES not found"
    exit 1
fi

if [ "$type" = full ]; then
    make_full "$date"
    exit 0
fi

full=$(remote_dates full | last_before "$date")

if [ -z "$full" ]; then
    echo "No full copy found, creating a full copy"
    make_full "$date"
    exit 0
fi

if [ "$(days_between "$full" "$date")" -gt 7 ]; then
    echo "Full copy $full is older than a week, creating a full copy"
    make_full "$date"
    exit 0
fi

prev=$( (echo "$full"; remote_dates daily | awk -v f="$full" -v d="$date" '$1 > f && $1 < d') | sort | tail -1)
make_incremental "$date" "$prev"

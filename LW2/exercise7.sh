#!/bin/bash
source "$(dirname "$0")/backup.lib"

if [ $# -ne 1 ]; then
    echo "Usage: $0 YYYYMMDD"
    exit 1
fi

date=$1
check_date "$date"

full=$(remote_dates full | last_before "$date")

if [ -z "$full" ]; then
    echo "No full copy before $date"
    exit 1
fi

target="restore_$date"
rm -rf "$target"
mkdir -p "$target"
tmp=$(mktemp -d)

fetch() {
    scp -rpq "$LOGIN@$SERVER:backup/$1/backup_files_$2" "$tmp/" < /dev/null
    cp -rp "$tmp/backup_files_$2/." "$target/"
    echo "Restored $1 copy $2"
}

fetch full "$full"
for d in $(remote_dates daily | awk -v f="$full" -v d="$date" '$1 > f && $1 <= d'); do
    fetch daily "$d"
done

rm -rf "$tmp"
echo "Files restored to $target"

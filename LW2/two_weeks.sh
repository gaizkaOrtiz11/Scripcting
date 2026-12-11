#!/bin/bash
source "$(dirname "$0")/backup.lib"

start=${1:-20261130}
check_date "$start"

if [ "$(date -d "$start" +%u)" -ne 1 ]; then
    echo "Start date must be a Monday"
    exit 1
fi

mapfile -t list < <(find "$FILES" -type f)

for i in $(seq 0 13); do
    day=$(date -d "$start +$i day" +%Y%m%d)
    file=${list[RANDOM % ${#list[@]}]}
    echo "change $day" >> "$file"
    touch -t "${day}1200" "$file"
    echo "$day: modified $file"

    case $(date -d "$day" +%u) in
        1) "$(dirname "$0")/exercise6.sh" full "$day" ;;
        3|6) "$(dirname "$0")/exercise6.sh" incremental "$day" ;;
    esac
done

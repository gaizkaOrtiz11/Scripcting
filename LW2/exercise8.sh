#!/bin/bash
source "$(dirname "$0")/backup.lib"

if [ $# -lt 2 ] || [[ ! $1 =~ ^(delete|archive)$ ]] || [[ ! ${3:-all} =~ ^(full|daily|all)$ ]]; then
    echo "Usage: $0 delete|archive YYYYMMDD [full|daily|all]"
    exit 1
fi

action=$1
date=$2
kind=${3:-all}
check_date "$date"

limit=$(date -d "$date -7 day" +%Y%m%d)

[ "$kind" = all ] && dirs="full daily" || dirs=$kind

for dir in $dirs; do
    for d in $(remote_dates "$dir" | awk -v l="$limit" '$1 < l'); do
        name="backup_files_$d"
        if [ "$action" = delete ]; then
            remote "rm -rf backup/$dir/$name"
            echo "Deleted backup/$dir/$name"
        else
            remote "mkdir -p backup/archive && tar czf backup/archive/${dir}_$name.tar.gz -C backup/$dir $name && rm -rf backup/$dir/$name"
            echo "Archived backup/$dir/$name -> backup/archive/${dir}_$name.tar.gz"
        fi
    done
done

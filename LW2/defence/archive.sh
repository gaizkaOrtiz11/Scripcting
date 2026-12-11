#!/bin/bash
set -e

mkdir -p ~/lw2d
cd ~/lw2d

FULL=full20261016
DIFF=diff20261017

echo "== Task 1"
rm -rf files "$FULL" "$DIFF"
mkdir files
seq 1 400 > files/file1.txt
head -c 1500 /dev/urandom | base64 > files/file2.txt
yes "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" | head -n 60 > files/file3.txt
for i in $(seq 1 100); do echo "record number $i value $(( i * i * 37 % 1000 ))"; done > files/file4.txt
touch -t 202610151200 files/*
ls -l --time-style=+%Y-%m-%d files

echo "== Task 2"
mkdir -p "$FULL"
find files -type f ! -newermt 2026-10-17 | sort > list_full.txt
tar cvzf "$FULL/archive.tar.gz" -T list_full.txt
touch -t 202610162359 "$FULL/archive.tar.gz"
rm list_full.txt

echo "== Task 3"
echo "modified on 2026-10-17" >> files/file1.txt
echo "modified on 2026-10-17" >> files/file3.txt
touch -t 202610171200 files/file1.txt files/file3.txt
mkdir -p "$DIFF"
find files -type f -newer "$FULL/archive.tar.gz" ! -newermt 2026-10-18 | sort > list_diff.txt
tar cvzf "$DIFF/archive.tar.gz" -T list_diff.txt
touch -t 202610172359 "$DIFF/archive.tar.gz"
rm list_diff.txt

echo "== Task 4"
> file_counts.txt
for a in "./$FULL/archive.tar.gz" "./$DIFF/archive.tar.gz"; do
    tmp=$(mktemp -d)
    tar xzf "$a" -C "$tmp"
    count=0
    total_after=0
    total_before=0
    > "$tmp/list"
    while read -r f; do
        name=$(basename "$f")
        before=$(stat -c %s "$f")
        tar czf "$tmp/one.tar.gz" -C "$(dirname "$f")" "$name"
        after=$(stat -c %s "$tmp/one.tar.gz")
        rm "$tmp/one.tar.gz"
        echo "$name $after $before" >> "$tmp/list"
        count=$(( count + 1 ))
        total_after=$(( total_after + after ))
        total_before=$(( total_before + before ))
    done < <(find "$tmp" -type f ! -name list | sort)
    {
        echo "Archive name: $a"
        echo "Number of files in the archive: $count"
        echo "Total files size in the archive and total files size before archiving: $total_after $total_before"
        echo "List of files (file size in the archive, file size before archiving):"
        cat "$tmp/list"
        echo
    } >> file_counts.txt
    rm -rf "$tmp"
done
cat file_counts.txt

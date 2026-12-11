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
    count=$(tar tvzf "$a" | grep -c '^-')
    before=$(tar tvzf "$a" | awk '/^-/ {s += $3} END {print s + 0}')
    after=$(stat -c %s "$a")
    {
        echo "Archive name: $a"
        echo "Number of files in the archive: $count"
        echo "Total files size in the archive and total files size before archiving: $after $before"
        echo
    } >> file_counts.txt
done
cat file_counts.txt

echo "== Task 5"
tmp=$(mktemp -d)
tar xzf "$FULL/archive.tar.gz" -C "$tmp"
for f in $(tar tzf "$FULL/archive.tar.gz"); do
    name=$(basename "$f")
    orig=$(stat -c %s "$tmp/$f")
    tar czf "$tmp/$name.tar.gz" -C "$tmp/$(dirname "$f")" "$name"
    comp=$(stat -c %s "$tmp/$name.tar.gz")
    echo "$name $(( comp * 100 / orig ))"
done | sort -k2,2n > "$tmp/ratios"
rm -rf "$tmp/files"
{
    echo "name ratio%"
    awk '{print $1, $2 "%"}' "$tmp/ratios"
    echo "Best: $(head -1 "$tmp/ratios" | cut -d' ' -f1)"
} > compression_ratio.txt
rm -rf "$tmp"
cat compression_ratio.txt

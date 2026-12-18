#!/bin/bash
rm -rf testdir
mkdir -p testdir/docs testdir/docs/old
cd testdir
echo 1 > file1.txt;      touch -d "2026-03-01 09:15" file1.txt
echo 2 > docs/file2.txt; touch -d "2026-03-02 14:40" docs/file2.txt
echo 3 > file3.txt;      touch -d "2026-03-04 09:50" file3.txt
echo 4 > file4.txt;      touch -d "2026-03-05 14:05" file4.txt
echo 5 > docs/file5.txt; touch -d "2026-03-07 14:59" docs/file5.txt
echo 6 > file6.txt;      touch -d "2026-03-08 21:30" file6.txt
echo 7 > docs/old/a.txt; touch -d "2026-03-08 21:30" docs/old/a.txt

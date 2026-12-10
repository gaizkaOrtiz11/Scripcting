#!/usr/bin/python3
import sys
import csv
import gzip
import ipaddress

DB = "/home/stud/stud/dbip-country-lite-2026-11.csv.gz"

if len(sys.argv) < 2:
    print("Usage: {} IPv4_address".format(sys.argv[0]))
    sys.exit(1)

try:
    ip = int(ipaddress.IPv4Address(sys.argv[1]))
except ipaddress.AddressValueError:
    print("Invalid IPv4 address: {}".format(sys.argv[1]))
    sys.exit(1)

ranges = []
with gzip.open(DB, 'rt', encoding='utf-8') as f:
    for row in csv.reader(f):
        if len(row) < 3 or ':' in row[0]:
            continue
        ranges.append([int(ipaddress.IPv4Address(row[0])),
                       int(ipaddress.IPv4Address(row[1])),
                       row[2]])

country = None
for start, end, code in ranges:
    if start <= ip <= end:
        country = code
        break

if country:
    print("{} -> {}".format(sys.argv[1], country))
else:
    print("{} -> country not found".format(sys.argv[1]))

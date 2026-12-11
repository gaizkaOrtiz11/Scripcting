#!/usr/bin/python3
import sys
import csv
import requests
from io import BytesIO, TextIOWrapper
from zipfile import ZipFile

LISTS = {
    "Tranco": "https://tranco-list.eu/top-1m.csv.zip",
    "Umbrella": "http://s3-us-west-1.amazonaws.com/umbrella-static/top-1m.csv.zip",
}


def load_ranking(url):
    r = requests.get(url)
    if r.status_code != 200:
        print("Cannot download {}: {}".format(url, r))
        return None
    ranks = {}
    zf = ZipFile(BytesIO(r.content), 'r')
    for item in zf.namelist():
        file = zf.open(item)
        for row in csv.reader(TextIOWrapper(file, 'utf-8')):
            if len(row) >= 2 and row[0].isdigit():
                ranks[row[1].strip().lower()] = int(row[0])
    return ranks


if len(sys.argv) < 2:
    print("Usage: {} domain".format(sys.argv[0]))
    sys.exit(1)

domain = sys.argv[1].strip().lower()
if '.' not in domain:
    print("Invalid domain: {}".format(domain))
    sys.exit(1)
ending = "." + domain.split('.')[-1]

print("Domain: {}".format(domain))
print("Ending: {}".format(ending))

for name, url in LISTS.items():
    ranks = load_ranking(url)
    if ranks is None:
        continue
    print()
    if domain in ranks:
        print("{} Top 1 mln rank: {}".format(name, ranks[domain]))
    else:
        print("{} Top 1 mln: not found".format(name))

    count = 0
    best_domain, best_rank = None, None
    for d, rank in ranks.items():
        if d.endswith(ending):
            count += 1
            if best_rank is None or rank < best_rank:
                best_domain, best_rank = d, rank

    if count == 0:
        print("{}: no domains ending with {}".format(name, ending))
    else:
        print("{}: {} domains end with {}".format(name, count, ending))
        print("{}: highest ranked {} domain: {} (rank {})".format(name, ending, best_domain, best_rank))

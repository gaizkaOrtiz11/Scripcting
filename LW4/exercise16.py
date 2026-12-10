#!/usr/bin/python3
import sys
import requests
import xml.etree.ElementTree as ET

if len(sys.argv) != 4:
    print("Usage: {} CURRENCY START_DATE END_DATE".format(sys.argv[0]))
    print("Example: {} USD 2026-01-02 2026-01-31".format(sys.argv[0]))
    sys.exit(1)

ccy, dt_from, dt_to = sys.argv[1].upper(), sys.argv[2], sys.argv[3]

url = "https://www.lb.lt/webservices/FxRates/FxRates.asmx/getFxRatesForCurrency"
params = {"tp": "EU", "ccy": ccy, "dtFrom": dt_from, "dtTo": dt_to}

r = requests.get(url, params=params)
if r.status_code != 200:
    print("Results are unavailable: ", r)
    print(r.text)
    sys.exit(1)

root = ET.fromstring(r.content)
rates = []
for fx in root.findall("{*}FxRate"):
    date = fx.find("{*}Dt").text
    for ca in fx.findall("{*}CcyAmt"):
        if ca.find("{*}Ccy").text == ccy:
            rates.append((date, float(ca.find("{*}Amt").text)))

if not rates:
    print("No {} rates found for period {} - {}".format(ccy, dt_from, dt_to))
    sys.exit(0)

rates.sort()
min_date, min_rate = min(rates, key=lambda x: x[1])
max_date, max_rate = max(rates, key=lambda x: x[1])
avg = sum(rate for _, rate in rates) / len(rates)

print("Currency: {} (units per 1 EUR), period {} - {}".format(ccy, dt_from, dt_to))
for date, rate in rates:
    print("{} {}".format(date, rate))
print("Minimum: {} ({})".format(min_rate, min_date))
print("Maximum: {} ({})".format(max_rate, max_date))
print("Average: {:.4f} ({} days)".format(avg, len(rates)))

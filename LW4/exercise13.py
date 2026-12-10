#!/usr/bin/python3
import sys
import json
import requests

if len(sys.argv) < 2:
    print("Usage: {} location".format(sys.argv[0]))
    sys.exit(1)

url = "https://api.weatherapi.com/v1/current.json"
params = {'key': "2d351b25a5ec46fab0694510221411", 'q': sys.argv[1]}

r = requests.get(url=url, params=params)
if r.status_code != 200:
    print("Results are unavailable: ", r)
    print(json.dumps(r.json(), indent=4, sort_keys=True))
    sys.exit(1)

data = r.json()
temp = data['current']['temp_c']
updated = data['current']['last_updated']
place = data['location']['name'] + ", " + data['location']['country']

print("Location: {}".format(place))
print("Temperature: {} C".format(temp))
print("Last updated: {}".format(updated))

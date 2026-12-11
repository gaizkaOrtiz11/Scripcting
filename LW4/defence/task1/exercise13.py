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
feels = data['current']['feelslike_c']
name = data['location']['name']
country = data['location']['country']
localtime = data['location']['localtime']

if feels < -10:
    message = "Very cold"
elif feels < 10:
    message = "Cold"
elif feels <= 25:
    message = "Warm"
else:
    message = "Hot"

print("Temperature: {} C".format(temp))
print("Last updated: {}".format(updated))
print("Location: {}, {}".format(name, country))
print("Local time: {}".format(localtime))
print("Feels like: {} C - {}".format(feels, message))

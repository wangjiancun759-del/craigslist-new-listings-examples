"""Run Craigslist New Listings Monitor and print the listings it returns.

pip install apify-client
APIFY_TOKEN=... python python_example.py
"""
import os

from apify_client import ApifyClient

client = ApifyClient(os.environ["APIFY_TOKEN"])

run_input = {
    "searches": [
        "https://sfbay.craigslist.org/search/bia?query=trek&max_price=500",
        # the newer URL form works too
        "https://www.craigslist.org/search/area/newyork?cat=sss&query=ipad&max_price=300",
    ],
    # True (default): return only listings not returned by earlier runs.
    # Direct API runs share one memory per search URL.
    "onlyNew": False,
    "maxItemsPerSearch": 10,
    "excludeKeywords": ["wanted", "parts"],
    "includeDetails": False,  # True adds description and postedAt (slower, same price)
}

# Starts the run and waits for it to finish.
run = client.actor("duongtuanvu1111/craigslist-new-listings").call(run_input=run_input)

for item in client.dataset(run["defaultDatasetId"]).iterate_items():
    if item["status"] != "ok":
        print(f"ERROR {item['search']}: {item['error']}")
        continue
    print(f"{item['priceText'] or '-'} {item['title']} ({item['area']}/{item['subArea']}) {item['renewedAt']}")
    print(f"    {item['url']}")

#!/usr/bin/env bash
# Run Craigslist New Listings Monitor and print one line per listing.
# Usage: APIFY_TOKEN=... ./curl.sh
# Needs: curl. jq is optional (used only to format the output).
set -euo pipefail
: "${APIFY_TOKEN:?Set APIFY_TOKEN (Apify Console > Settings > API & Integrations)}"

ACTOR="duongtuanvu1111~craigslist-new-listings"

# Starts a run, waits for it to finish (up to 300 s) and returns the dataset items as JSON.
# onlyNew: true returns only listings not returned before (direct API runs share one memory per search URL).
curl -sS --fail-with-body -X POST \
  "https://api.apify.com/v2/acts/${ACTOR}/run-sync-get-dataset-items" \
  -H "Authorization: Bearer ${APIFY_TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{
        "searches": [
          "https://sfbay.craigslist.org/search/bia?query=trek&max_price=500",
          "https://www.craigslist.org/search/area/newyork?cat=sss&query=ipad&max_price=300"
        ],
        "onlyNew": false,
        "maxItemsPerSearch": 10,
        "excludeKeywords": ["wanted", "parts"]
      }' \
  | if command -v jq >/dev/null; then
      jq -r '.[] | if .status == "ok"
        then "\(.priceText // "-")\t\(.area)/\(.subArea // "-")\t\(.renewedAt)\t\(.title)\t\(.url)"
        else "ERROR\t\(.search)\t\(.error)" end'
    else
      cat
    fi

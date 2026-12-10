# craigslist-new-listings-examples

Examples for calling the [Craigslist Scraper: New Listings Monitor](https://apify.com/duongtuanvu1111/craigslist-new-listings) Apify actor from your own code and automation tools.

The actor takes a list of Craigslist search URLs and returns one row per listing:

- it reads the same JSON the Craigslist website loads (no browser, no login, no proxy needed),
- any city or area, any category, any filter you set on the site (keywords, price range, postal code and distance), in both URL forms (`https://sfbay.craigslist.org/search/bia?query=trek` and `https://www.craigslist.org/search/area/sfbay?cat=bia&query=trek`),
- every listing has the same fields: `search`, `postingId`, `title`, `price`, `priceText`, `renewedAt`, `postedAt`, `area`, `subArea`, `category`, `latitude`, `longitude`, `imageUrls`, `url`, `description`, `status`, `error`, `scrapedAt`,
- with `onlyNew: true` (the default) it returns only listings that earlier runs of the same search did not return, so a schedule every 30 minutes becomes a feed of new listings,
- a listing that matches two of your searches is returned once per run, and a search with nothing new returns no rows at all.

This repo contains only examples. The actor itself runs on Apify.

## Quick start

1. Create a free Apify account and copy your API token from **Console > Settings > API & Integrations**.
2. Export it. Never commit it.

   ```bash
   export APIFY_TOKEN=your_token_here
   ```

3. Run one of the examples:

   ```bash
   ./examples/curl.sh                                   # curl (+ jq if installed)

   pip install apify-client
   python examples/python_example.py                    # Python

   npm install apify-client
   node examples/javascript_example.mjs                 # Node.js 18+
   ```

Example input:

```json
{
  "searches": [
    "https://sfbay.craigslist.org/search/bia?query=trek&max_price=500",
    "https://www.craigslist.org/search/area/newyork?cat=sss&query=ipad&max_price=300"
  ],
  "onlyNew": true,
  "maxItemsPerSearch": 20,
  "excludeKeywords": ["wanted", "parts"],
  "includeDetails": false
}
```

Only `searches` is required. `onlyNew` defaults to `true`, `maxItemsPerSearch` is 1-360 (default 20), `excludeKeywords` skips listings whose title contains any of the words, and `includeDetails` opens each returned listing to add `description` and the original posting time `postedAt`.

## What is in here

| Path | What it does |
|---|---|
| [`examples/curl.sh`](examples/curl.sh) | Runs the actor synchronously and prints one line per listing |
| [`examples/python_example.py`](examples/python_example.py) | Same with the `apify-client` Python package |
| [`examples/javascript_example.mjs`](examples/javascript_example.mjs) | Same with the `apify-client` npm package |
| [`n8n/workflow.json`](n8n/workflow.json) | n8n workflow: every 30 minutes, run the actor for new listings, drop error rows, post each listing to Slack |
| [`INTEGRATION.md`](INTEGRATION.md) | Step-by-step setup for n8n, Make, Zapier/webhooks, Google Sheets and plain cron |

## Good to know

- `onlyNew` memory is kept in a key-value store named `craigslist-new-listings-state` in your account, per search URL and per saved Apify task. Runs started directly through the API without a task (including these examples) share one memory per search URL.
- The first `onlyNew` run returns the newest listings (up to `maxItemsPerSearch`) and saves the rest of the current results as a baseline. Later runs return only listings that appear after that.
- New listings above `maxItemsPerSearch`, or cut off by your max charge per run, are not remembered and come in the next run.
- Craigslist returns at most the 360 newest listings of a search. For very busy searches, add keywords or a category so new posts do not scroll past 360 between runs.
- If a seller renews an old listing you never saw, it counts as new. A listing you already got is not returned again when renewed. Removed or sold listings are not reported.
- No seller names, phone numbers or emails are returned. Contact details typed into descriptions are replaced with `[contact removed]` on a best-effort basis.
- A URL that is not a Craigslist search becomes one row with `status: "error"`; the other searches carry on.
- Price: $1.50 per 1,000 listings returned (less on Bronze, Silver and Gold). No start fee and no per-run fee, so a run with nothing new costs nothing. Listings skipped by `excludeKeywords` are not charged.
- Follow Craigslist's terms and local law, and keep volumes reasonable.

## Links

- Actor page: https://apify.com/duongtuanvu1111/craigslist-new-listings
- Actor ID for the API: `duongtuanvu1111~craigslist-new-listings`
- Apify API docs: https://docs.apify.com/api/v2
- apify-client for Python: https://docs.apify.com/api/client/python
- apify-client for JavaScript: https://docs.apify.com/api/client/js

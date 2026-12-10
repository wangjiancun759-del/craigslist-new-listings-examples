// Run Craigslist New Listings Monitor and print the listings it returns.
//
// npm install apify-client
// APIFY_TOKEN=... node javascript_example.mjs
import { ApifyClient } from 'apify-client';

const client = new ApifyClient({ token: process.env.APIFY_TOKEN });

const input = {
    searches: [
        'https://sfbay.craigslist.org/search/bia?query=trek&max_price=500',
        // the newer URL form works too
        'https://www.craigslist.org/search/area/newyork?cat=sss&query=ipad&max_price=300',
    ],
    onlyNew: false, // true (default): only listings not returned by earlier runs (direct API runs share one memory per search URL)
    maxItemsPerSearch: 10,
    excludeKeywords: ['wanted', 'parts'],
    includeDetails: false, // true adds description and postedAt (slower, same price)
};

// Starts the run and waits for it to finish.
const run = await client.actor('duongtuanvu1111/craigslist-new-listings').call(input);
const { items } = await client.dataset(run.defaultDatasetId).listItems();

for (const item of items) {
    if (item.status !== 'ok') {
        console.log(`ERROR ${item.search}: ${item.error}`);
        continue;
    }
    console.log(`${item.priceText ?? '-'} ${item.title} (${item.area}/${item.subArea}) ${item.renewedAt}`);
    console.log(`    ${item.url}`);
}

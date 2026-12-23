# WHMCS Marketplace Scraper Examples

![Python](https://img.shields.io/badge/Python-3.12-blue.svg)
![Memory](https://img.shields.io/badge/RAM-256%20MB-lightgrey.svg)
![Proxy](https://img.shields.io/badge/Proxy-Not%20required-success.svg)
![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)

Ready-to-run sample datasets, screenshots, and minimal Python/cURL scripts for the **WHMCS Marketplace Scraper** on Apify (`lenivich/whmcs-marketplace-scraper`). Collect modules, themes, pricing, `WHMCS 8.x` / `9.x` compatibility, ratings, reviews, and B2B vendor contacts from `marketplace.whmcs.com` over direct HTTP (`httpx` + `beautifulsoup4`) - no headless browser, proxy off by default.

**🚀 Run it on Apify:** [WHMCS Marketplace Scraper](https://apify.com/lenivich/whmcs-marketplace-scraper)

![WHMCS Marketplace Scraper dataset overview](assets/1.png)

> 📌 **Repo scope:** only docs, sample exports, and client scripts live here. The actor runs on Apify and its source code stays private.

## 🎯 What you can build with this data

- **✅ Compatibility audits:** filter active `WHMCS 9.x` modules before upgrading a hosting stack.
- **📈 Competitor tracking:** monitor pricing changes, new releases, ratings, and vendor reply rates across all 18 categories.
- **🤝 B2B outreach:** extract vendor websites, support portals, and social links in `vendors` mode.

## 📂 Repository contents

- [Dataset JSON](samples/dataset_whmcs-marketplace-scraper_2026-12-22_12-16-06-318.json): 20 product records from a default browse run (34 top-level fields)
- [Dataset CSV](samples/dataset_whmcs-marketplace-scraper_2026-12-22_12-16-06-318.csv): raw Apify CSV export of the same dataset (20 rows, 73 columns)
- [Market summary](samples/MARKET_SUMMARY.json): aggregated summary exported from the `MARKET_SUMMARY` Key-Value Store record
- [Dataset screenshot](assets/1.png): `Overview` dataset table in Apify Console
- [Input screenshot](assets/2.png): actor input form (`1. Start Here` section)
- [Python script](examples/run.py): minimal Python client using `apify-client`
- [cURL script](examples/run.sh): minimal Bash script calling the synchronous Apify REST API

> ⚠️ **CSV flattening tip:** Apify flattens nested objects and arrays during CSV export, so **34 top-level JSON keys turn into 73 CSV columns**. Stick to JSON if you parse data in code.

## ⚡ Quick start

Grab your API token in Apify Console (`Settings -> API & Integrations`) and export it as `APIFY_TOKEN`. Do not hardcode or commit it.

**🐍 Python:**

```bash
pip install apify-client
export APIFY_TOKEN="your_apify_token"
python3 examples/run.py
```

**💻 cURL:**

```bash
export APIFY_TOKEN="your_apify_token"
bash examples/run.sh
```

Both scripts write to `output.json` by default, or to a custom path passed as the first argument. `run.sh` calls `run-sync-get-dataset-items` (great for short runs); for larger crawls, switch to the async `/runs` endpoint so the request does not time out.

![WHMCS Marketplace Scraper input UI](assets/2.png)

## ⚙️ Default input

Used by both scripts and the sample dataset:

```json
{
  "mode": "browse",
  "category": "recently-updated",
  "maxItems": 20,
  "detailLevel": "standard",
  "pricingType": "all",
  "onlyChanged": false,
  "speed": "balanced",
  "proxyConfiguration": {
    "useApifyProxy": false
  }
}
```

<details>
<summary>⚙️ <b>Other options you can pass (click to expand)</b></summary>

- Modes: `browse`, `search` (`searchQuery`), `urls` (`startUrls`), `vendors`
- `category`: 6 feeds (`recently-updated`, `featured`, `most-popular`, `new`, `top-free`, `top-rated`), `all`, or any of the 18 marketplace categories; `maxItems` goes up to `5000`
- `detailLevel`: `fast`, `standard`, `with_reviews`, `deep`
- Filters: `pricingType` (`all`, `free`, `commercial`), `maxPrice` (USD), `minRating`, `minReviews`, `whmcsVersion`, `updatedWithinDays` (`30`, `90`, `180`, `365`)
- Monitoring & speed: `stateStoreName`, `onlyChanged`, `speed` (`safe`, `balanced`, `fast`)

</details>

## 📊 Sample snapshot & output fields

The files in `samples/` come from a default 20-item `recently-updated` run in December 2026: a mix of free and commercial modules, most compatible with WHMCS 9.x. Live prices, ratings, and update dates change over time, so check [MARKET_SUMMARY.json](samples/MARKET_SUMMARY.json) for full numbers (`topVendors` caps at 10 entries).

<details>
<summary>📦 <b>All 34 top-level output fields (click to expand)</b></summary>

Most fields match their names directly:

- **Identity & vendor:** `productId`, `title`, `url`, `vendorName`, `vendorSlug`, `vendorUrl`, `vendorWebsite`, `supportUrl`, `category`
- **Pricing & reviews:** `pricingType`, `currency`, `rating`, `reviewsCount`, `latestReviewAt`
- **Versions & updates:** `latestVersion`, `releasesCount`, `updatedAt`, `latestWhmcsVersion`, `whmcsVersions`
- **Text & media:** `summary`, `description`, `imageUrl`, `screenshots`

The ones worth explaining:

| Field | Notes |
| :--- | :--- |
| `recordType` | `"product"` or `"vendor"` |
| `vendorSocials` | Map of social profile links from the vendor page |
| `price` / `priceAmount` | Raw card string vs parsed number (`null` when unpriced) |
| `ratingBreakdown` | Star-count map from `5` down to `1` |
| `positiveRate` | Share of 4- and 5-star reviews when reviews exist |
| `vendorReplyRate` | Share of reviews that got a developer reply |
| `daysSinceUpdate` | Days elapsed since `updatedAt` at scrape time |
| `maintenanceStatus` | `"active"`, `"aging"`, or `"stale"` |
| `systemRequirements` | Listed PHP, ionCube, or hosting requirements |
| `scrapedAt` | UTC ISO timestamp |

</details>

## 📌 Good to know & MCP

- **🔓 No proxy or WHMCS account needed** on public pages.
- **💲 Unpriced commercial cards:** `price` and `priceAmount` can be `null` when vendors list usage-based pricing inside the description instead of the card.
- **🏢 Direct vendor expansion:** `startUrls` accepts full `/product/...` links, numeric product IDs, or `/group/...` vendor URLs (which expand into all modules from that vendor).
- **🔁 Monitoring & billing:** `onlyChanged: true` skips unchanged modules when `stateStoreName` is set, though `apify-actor-start` still applies once per run.

Plug it into MCP clients via Apify's MCP server:

```json
{
  "mcpServers": {
    "apify": {
      "type": "http",
      "url": "https://mcp.apify.com?tools=lenivich/whmcs-marketplace-scraper"
    }
  }
}
```

## 🔗 Bugs & more actors by Lenivich

Script broke, a field went missing, or the marketplace changed? Open an issue in [GitHub Issues](https://github.com/Lenivich/whmcs-scraper-apify-examples/issues) with your input JSON and error output.

| Actor | Scope |
| :--- | :--- |
| [Bitrix24 Marketplace Scraper](https://apify.com/lenivich/bitrix24-marketplace-scraper) | Bitrix24 Market listings, pricing, REST API scopes, and developer contacts across 21 regional storefronts |
| [Internet Archive & Wayback Machine Scraper](https://apify.com/lenivich/internet-archive-scraper) | `archive.org` metadata, download links, OCR text, and Wayback Machine CDX snapshots |

---

The [MIT License](LICENSE) covers only the docs, sample exports, and client scripts here. The hosted actor source on Apify stays proprietary. Independent project, not affiliated with WHMCS or WebPros.

Copyright (c) 2026 Lenivich •ᴥ•

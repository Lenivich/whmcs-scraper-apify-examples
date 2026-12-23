#!/usr/bin/env bash
set -euo pipefail

# Lenivich cURL example for the hosted WHMCS Marketplace Scraper (•ᴥ•)
: "${APIFY_TOKEN:?Set APIFY_TOKEN environment variable first.}"

ACTOR_ID="lenivich~whmcs-marketplace-scraper"
OUT_FILE="${1:-output.json}"
TMP_FILE="$(mktemp)"
trap 'rm -f "${TMP_FILE}"' EXIT

# Sync endpoint fits short runs; use async /runs for large crawls.
HTTP_CODE="$(curl -sS -X POST \
  "https://api.apify.com/v2/acts/${ACTOR_ID}/run-sync-get-dataset-items" \
  -H "Authorization: Bearer ${APIFY_TOKEN}" \
  -H "Content-Type: application/json" \
  -o "${TMP_FILE}" \
  -w "%{http_code}" \
  -d '{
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
  }')"

if [[ "${HTTP_CODE}" -lt 200 || "${HTTP_CODE}" -ge 300 ]]; then
  echo "Apify API error (HTTP ${HTTP_CODE}):" >&2
  cat "${TMP_FILE}" >&2
  exit 1
fi

mv "${TMP_FILE}" "${OUT_FILE}"
echo "Saved dataset items to ${OUT_FILE}"

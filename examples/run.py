import json
import os
import sys
from pathlib import Path

from apify_client import ApifyClient

# Lenivich Python example for the hosted WHMCS Marketplace Scraper (•ᴥ•)
ACTOR_ID = "lenivich/whmcs-marketplace-scraper"

DEFAULT_INPUT = {
    "mode": "browse",
    "category": "recently-updated",
    "maxItems": 20,
    "detailLevel": "standard",
    "pricingType": "all",
    "onlyChanged": False,
    "speed": "balanced",
    "proxyConfiguration": {
        "useApifyProxy": False,
    },
}


def main() -> None:
    token = os.environ.get("APIFY_TOKEN")
    if not token:
        sys.exit("Set APIFY_TOKEN environment variable first.")

    client = ApifyClient(token)
    run = client.actor(ACTOR_ID).call(run_input=DEFAULT_INPUT)
    if not run:
        sys.exit("Actor run returned no result.")

    status = run.get("status")
    if status != "SUCCEEDED":
        sys.exit(f"Actor run did not succeed (status: {status}).")

    dataset_id = run.get("defaultDatasetId")
    if not dataset_id:
        sys.exit("Actor run finished without a dataset ID.")

    items = list(client.dataset(dataset_id).iterate_items())
    out_path = Path(sys.argv[1] if len(sys.argv) > 1 else "output.json")
    out_path.write_text(json.dumps(items, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Saved {len(items)} items to {out_path}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Read-only Map Images discovery; never echo or persist the API key."""
import getpass
import json
import re
import sys
from urllib.parse import quote
from urllib.request import Request, build_opener, HTTPRedirectHandler
from urllib.error import HTTPError, URLError

BASE = "https://data.hub.api.metoffice.gov.uk/map-images/1.0.0"
LIMIT = 8 * 1024 * 1024

class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None

def main():
    key = getpass.getpass("Map Images API key (hidden): ").strip()
    if not key:
        print("No key entered.")
        return 1
    opener = build_opener(NoRedirect())
    def get(path):
        req = Request(BASE + path, headers={"apikey": key, "Accept": "application/json",
                                            "User-Agent": "Skies/1.2.0 discovery"})
        with opener.open(req, timeout=30) as response:
            payload = response.read(LIMIT + 1)
        if len(payload) > LIMIT:
            raise ValueError("Metadata exceeds safety limit")
        return json.loads(payload)
    try:
        orders = get("/orders")
        runs = get("/runs?sort=RUNDATETIME")
        def safe(value):
            return json.dumps(value, ensure_ascii=True).replace(key, "[REDACTED]")
        print("\nOrders response fields:", safe(sorted(orders)))
        rows = orders.get("orders", [])
        print("Order count:", len(rows))
        for i, order in enumerate(rows[:10], 1):
            fields = {k: order[k] for k in ("orderId", "modelId", "requiredLatestRuns",
                        "region", "domain", "parameters", "timeSteps") if k in order}
            print("ORDER", i, safe(fields))
            print("ORDER FIELDS", safe(sorted(order)))
        print("\nRuns response fields:", safe(sorted(runs)))
        for model in runs.get("runs", [])[:2]:
            print("RUN SAMPLE", safe(model)[:2000])
        for order in rows[:6]:
            oid = order.get("orderId")
            if not isinstance(oid, str) or not oid:
                continue
            details = get("/orders/" + quote(oid, safe="") + "/latest")
            root = details.get("orderDetails", details)
            files = root.get("files", [])
            print("\nCATALOGUE", safe(oid))
            print("ROOT FIELDS", safe(sorted(root)))
            print("FILE COUNT", len(files))
            # Sample each distinct identifier prefix, not every forecast time.
            seen = set()
            for f in files:
                if not isinstance(f, dict):
                    continue
                fid = str(f.get("fileId", ""))
                prefix = re.sub(r"_ts\\d+.*$", "", fid)
                if prefix in seen:
                    continue
                seen.add(prefix)
                print("FILE SAMPLE", safe(f)[:2500])
                if len(seen) >= 8:
                    break
            print("FIRST IDS", safe([f.get("fileId") for f in files[:4] if isinstance(f, dict)]))
            print("LAST IDS", safe([f.get("fileId") for f in files[-4:] if isinstance(f, dict)]))
        if not rows:
            print("No orders found. Create a Map Images data order in DataHub first.")
        return 0
    except HTTPError as exc:
        print("HTTP error", exc.code, "- verify the subscription/order and try again.")
    except (URLError, ValueError, TypeError, KeyError, AttributeError):
        print("Discovery failed: network or unexpected metadata format. No credentials printed.")
    return 1

if __name__ == "__main__":
    sys.exit(main())

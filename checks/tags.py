"""List resources missing required nonblank tags."""
import argparse
import json
import subprocess

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("subscription")
parser.add_argument("tags", nargs="+")
args = parser.parse_args()
resources = json.loads(subprocess.check_output([
    "az", "resource", "list", "--subscription", args.subscription,
    "--query", "[].{id:id,tags:tags}", "-o", "json"
]))
count = 0
for item in resources:
    tags = {k.casefold(): v for k, v in (item["tags"] or {}).items()}
    missing = [k for k in args.tags if not (tags.get(k.casefold()) or "").strip()]
    if missing:
        print(item["id"], ",".join(missing), sep="\t")
        count += 1
print(f"{count} of {len(resources)} resources missing required tags")
raise SystemExit(int(count > 0))

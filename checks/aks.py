"""Show node health and non-ready pods for an explicit Kubernetes context."""
import argparse
import json
import subprocess

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("context")
args = parser.parse_args()


def items(kind):
    return json.loads(subprocess.check_output([
        "kubectl", "--context", args.context, "get", kind,
        "--all-namespaces", "-o", "json"
    ]))["items"]


nodes = items("nodes")
pods = items("pods")
issues = 0
for node in nodes:
    status = {c["type"]: c["status"] for c in node["status"]["conditions"]}
    flags = [k for k in ("MemoryPressure", "DiskPressure", "PIDPressure")
             if status.get(k) != "False"]
    if status.get("Ready") != "True":
        flags.append("NotReady")
    if flags:
        print("NODE", node["metadata"]["name"], ",".join(flags))
        issues += 1
for pod in pods:
    meta, status = pod["metadata"], pod.get("status", {})
    phase = status.get("phase", "Unknown")
    if phase == "Succeeded" or any(
        c["type"] == "Ready" and c["status"] == "True"
        for c in status.get("conditions", [])
    ):
        continue
    print("POD", meta["namespace"], meta["name"],
          pod["spec"].get("nodeName", "unscheduled"), phase)
    issues += 1
print(f"{len(nodes)} nodes, {len(pods)} pods, {issues} findings")
raise SystemExit(int(bool(issues) or not nodes))

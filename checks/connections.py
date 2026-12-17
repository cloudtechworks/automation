"""Report Azure DevOps service connection authorization by project."""
import argparse
import json
import subprocess

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("organization", help="Organization URL")
parser.add_argument("project")
args = parser.parse_args()


def devops(*command):
    return json.loads(subprocess.check_output([
        "az", "devops", *command, "--org", args.organization, "-o", "json"
    ]))


endpoints = devops("service-endpoint", "list", "--project", args.project,
                   "--query", "[].{id:id,name:name,scheme:authorization.scheme}")
report = []
for endpoint in endpoints:
    access = devops("invoke", "--area", "pipelines", "--resource",
                    "pipelinePermissions", "--route-parameters",
                    f"project={args.project}", "resourceType=endpoint",
                    "resourceId=" + endpoint["id"], "--http-method", "GET",
                    "--api-version", "7.1-preview.1")
    report.append({
        "project": args.project, **endpoint,
        "allPipelines": (access.get("allPipelines") or {}).get("authorized"),
        "authorizedPipelineIds": [p["id"] for p in access.get("pipelines") or []
                                  if p.get("authorized")],
    })
print(json.dumps(report, indent=2))

"""Offline smoke tests. Run with python3 checks/test_checks.py."""
import io
import os
import subprocess
import sys
import tarfile
import tempfile
import zipfile
from pathlib import Path

root = Path(__file__).resolve().parent
with tempfile.TemporaryDirectory() as directory:
    tmp = Path(directory)
    for tool in ("az", "kubectl", "terraform"):
        stub = tmp / tool
        stub.write_text("""#!/bin/sh
case "$*" in
  'resource list '*) echo '[{"id":"demo","tags":{"Owner":"team"}}]' ;;
  'devops service-endpoint list '*) echo '[{"id":"1","name":"demo","scheme":"test"}]' ;;
  'devops invoke '*) echo '{"pipelines":[{"id":7,"authorized":true}]}' ;;
  *'get nodes '*) echo '{"items":[{"metadata":{"name":"n"},"status":{"conditions":[]}}]}' ;;
  *'get pods '*) echo '{"items":[{"metadata":{"namespace":"demo","name":"p"},"spec":{}}]}' ;;
  'fmt -check -recursive'|'init -backend=false -input=false') exit 0 ;;
  'bicep build-params '*) exit 0 ;;
  'deployment group what-if '*)
    echo '{"changes":[{"changeType":"Deploy","resourceId":"private-id"}]}'
    ;;
  validate) test -z "$FAIL_VALIDATE" || exit 1
    test -f main.tf || test -f Main.tf ;;
  *) exit 99 ;;
esac
""")
        stub.chmod(0o755)
    env = dict(os.environ, PATH=directory + os.pathsep + os.environ["PATH"])

    def check(script, *args, code=0, contains=""):
        command = [root / script, *args]
        if script.endswith(".py"):
            command.insert(0, sys.executable)
        result = subprocess.run(command, env=env, text=True, capture_output=True)
        assert result.returncode == code and contains in result.stdout, result
        return result.stdout

    check("tags.py", "demo", "owner", contains="0 of 1")
    check("tags.py", "demo", "Cost", code=1, contains="Cost")
    check("aks.py", "demo", code=1, contains="2 findings")
    check("connections.py", "demo", "test", contains="7")
    results = check("terraform.sh", contains="PASS Azure")
    assert results.count("/modules/") >= 8
    env["FAIL_VALIDATE"] = "1"
    check("terraform.sh", code=1, contains="Checking Azure")
    del env["FAIL_VALIDATE"]
    preview = "../Azure/Bicep/what-if.sh"
    params = root.parent / "Azure/Bicep/managedIdentity.example.bicepparam"
    check(preview, "invalid", "demo", params, code=2)
    summary = check(preview, "00000000-0000-0000-0000-000000000000",
                    "demo", params)
    assert summary.strip() == "Deploy\t1"
    bundle = tmp / "backup.zip"
    payload = io.BytesIO()
    with zipfile.ZipFile(payload, "w") as repo:
        repo.writestr("README.md", "demo")
    with tarfile.open(bundle, "w:gz") as archive:
        for name, data in [("good", payload.getvalue()), ("bad", b"broken")]:
            member = tarfile.TarInfo(f"Backup/GitHub/Repos/{name}.zip")
            member.size = len(data)
            archive.addfile(member, io.BytesIO(data))
    check("backup.py", bundle, "GitHub/Repos/good.zip", contains="OK GitHub")
    check("backup.py", bundle, "GitHub/Repos/bad.zip", code=1, contains="CORRUPT")
    check("backup.py", bundle, "missing.zip", code=1, contains="MISSING")
    os.utime(bundle, (1, 1))
    check("backup.py", bundle, "GitHub/Repos/good.zip", code=1, contains="CHECK AGE")
print("Offline checks passed")

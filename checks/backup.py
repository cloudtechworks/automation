"""Verify a local RepoBackup archive against expected team/Repos/name.zip paths."""
import argparse
import shutil
import tarfile
import tempfile
import time
import zipfile
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("archive", type=Path)
parser.add_argument("expected", nargs="+")
parser.add_argument("--hours", type=int, default=48)
args = parser.parse_args()
age = (time.time() - args.archive.stat().st_mtime) / 3600
failed = not 0 <= age <= args.hours
print(f"Archive age {age:.1f}h", "CHECK AGE" if failed else "OK")
pending = set(args.expected)
with tarfile.open(args.archive, "r|gz") as archive:
    for member in archive:
        name = member.name.removeprefix("Backup/")
        if name not in pending or not member.isfile():
            continue
        pending.remove(name)
        try:
            with tempfile.TemporaryFile() as temp:
                shutil.copyfileobj(archive.extractfile(member), temp)
                with zipfile.ZipFile(temp) as repo:
                    valid = any(f.file_size for f in repo.infolist()
                                if not f.is_dir()) and repo.testzip() is None
        except zipfile.BadZipFile:
            valid = False
        print("OK" if valid else "EMPTY OR CORRUPT", name)
        failed |= not valid
for name in sorted(pending):
    print("MISSING", name)
raise SystemExit(int(failed or bool(pending)))

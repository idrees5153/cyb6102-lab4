import json
import re
import sys
from pathlib import Path

errors = []

manifest = json.loads(Path("package.json").read_text())
lock = json.loads(Path("package-lock.json").read_text())

for section in [
    "dependencies",
    "devDependencies",
    "optionalDependencies",
    "peerDependencies"
]:
    for name, version in manifest.get(section, {}).items():
        if not re.fullmatch(r"\d+\.\d+\.\d+", version):
            errors.append(
                f"Unpinned dependency: {name} = {version}"
            )

if lock.get("lockfileVersion", 0) < 2:
    errors.append("Unsupported lockfile version")

for name, package in lock.get("packages", {}).items():
    if not name:
        continue
    if not re.fullmatch(
        r"\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?",
        package.get("version", "")
    ):
        errors.append(f"Unpinned lockfile package: {name}")
    if not package.get("integrity"):
        errors.append(f"Missing integrity hash: {name}")

if errors:
    for error in errors:
        print("DENIED:", error)
    print("FAIL: Dependency policy violation")
    sys.exit(1)

print("PASS: All dependencies are pinned")
print("PASS: Lockfile integrity hashes verified as present")

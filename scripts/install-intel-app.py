#!/usr/bin/env python3
import os
import shutil
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / ".build" / "PalmierPro-Intel.app"
DESTINATION = Path("/Applications/PalmierPro-Intel.app")


def fail(message):
    print(f"error: {message}", file=sys.stderr)
    raise SystemExit(1)


def main():
    if not SOURCE.is_dir():
        fail(f"missing built app: {SOURCE}")
    if not DESTINATION.exists():
        fail(f"missing installed app: {DESTINATION}")
    if not DESTINATION.is_dir():
        fail(f"installed path is not an app bundle: {DESTINATION}")

    temp_root = Path(tempfile.mkdtemp(prefix="palmier-intel-install-", dir=str(DESTINATION.parent)))
    staged = temp_root / DESTINATION.name
    try:
        shutil.copytree(SOURCE, staged, symlinks=True)
        shutil.rmtree(DESTINATION)
        shutil.move(str(staged), str(DESTINATION))
    except PermissionError as error:
        fail(f"permission denied while updating {DESTINATION}: {error}")
    finally:
        if temp_root.exists():
            shutil.rmtree(temp_root, ignore_errors=True)

    print(f"updated {DESTINATION} from {SOURCE}")


if __name__ == "__main__":
    main()

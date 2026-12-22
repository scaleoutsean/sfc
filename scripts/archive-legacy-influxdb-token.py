#!/usr/bin/env python3
import argparse
import json
from pathlib import Path
import subprocess
from tempfile import mkdtemp


ROOT = Path(__file__).resolve().parents[1]


def compose(*args):
    return subprocess.run(
        ["docker", "compose", *args], cwd=ROOT, check=True, stdout=subprocess.PIPE, text=True
    ).stdout


def main():
    parser = argparse.ArgumentParser(
        description="Check the old default InfluxDB token path without touching database files."
    )
    parser.add_argument("--archive", action="store_true", help="Move only the unused legacy token.")
    args = parser.parse_args()

    data = ROOT / "data"
    legacy = data / "influxdb_tokens"
    token = legacy / "sfc.token"
    admin = legacy / "admin.json"
    try:
        if data.is_symlink() or legacy.is_symlink() or token.is_symlink():
            parser.exit(1, "Refusing to archive through a symlink.\n")
        if not token.exists():
            print("No legacy sfc.token found.")
            return
        if not token.is_file() or admin.exists() or admin.is_symlink():
            parser.exit(1, "Not a standalone legacy token; leaving it untouched.\n")

        config = json.loads(compose("config", "--format", "json"))
        mounts = [
            mount for service in config["services"].values()
            for mount in service.get("volumes", ())
            if mount.get("target") == "/influxdb_tokens"
        ]
        if not mounts:
            parser.exit(1, "Could not determine which token directory Compose uses.\n")
        if any(mount["type"] == "bind" and Path(mount["source"]).resolve() == legacy
               for mount in mounts):
            parser.exit(1, "Compose still uses the legacy token directory; leaving it untouched.\n")

        if not args.archive:
            print(f"Unused legacy token: {token.relative_to(ROOT)}. No files changed.")
            return
        if compose("ps", "--all", "--quiet"):
            parser.exit(1, "Run docker compose down (without -v) before archiving the token.\n")

        # Keep the archived credential in a private directory outside the token mounts.
        backup = Path(mkdtemp(prefix="influxdb-token-archive-", dir=data))
        archived = backup / token.name
        try:
            token.rename(archived)
        except OSError:
            backup.rmdir()
            raise
        print(f"Archived to {archived.relative_to(ROOT)}. No database files changed.")
    except subprocess.CalledProcessError as exc:
        parser.exit(1, f"Docker Compose failed (exit {exc.returncode}); no token was moved.\n")
    except (OSError, ValueError, KeyError) as exc:
        parser.exit(1, f"Could not archive the legacy token: {exc}\n")


if __name__ == "__main__":
    main()

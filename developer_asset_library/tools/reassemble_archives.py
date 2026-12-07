#!/usr/bin/env python3
"""Reassemble large developer asset archives and verify every byte."""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DOWNLOADS = ROOT / "downloads"
OUTPUT = ROOT / "reassembled"
MANIFEST = ROOT / "archive_parts.json"


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def reassemble(name: str, record: dict[str, object]) -> Path:
    parts = record.get("parts")
    if not isinstance(parts, list) or not parts:
        raise ValueError(f"{name}: missing parts metadata")
    OUTPUT.mkdir(parents=True, exist_ok=True)
    destination = OUTPUT / name
    temporary = OUTPUT / (name + ".tmp")
    total_bytes = 0
    with temporary.open("wb") as output:
        for part in parts:
            filename = str(part["filename"])
            source = DOWNLOADS / filename
            if not source.is_file():
                raise FileNotFoundError(f"Missing archive part: {source}")
            expected_size = int(part["size_bytes"])
            expected_hash = str(part["sha256"])
            actual_size = source.stat().st_size
            actual_hash = sha256_file(source)
            if actual_size != expected_size or actual_hash != expected_hash:
                raise ValueError(f"Part failed integrity check: {filename}")
            with source.open("rb") as handle:
                for chunk in iter(lambda: handle.read(1024 * 1024), b""):
                    output.write(chunk)
            total_bytes += actual_size
    expected_size = int(record["size_bytes"])
    expected_hash = str(record["sha256"])
    if total_bytes != expected_size or temporary.stat().st_size != expected_size:
        temporary.unlink(missing_ok=True)
        raise ValueError(f"{name}: reconstructed size mismatch")
    if sha256_file(temporary) != expected_hash:
        temporary.unlink(missing_ok=True)
        raise ValueError(f"{name}: reconstructed SHA-256 mismatch")
    with zipfile.ZipFile(temporary) as archive:
        bad_file = archive.testzip()
        if bad_file is not None:
            temporary.unlink(missing_ok=True)
            raise ValueError(f"{name}: ZIP CRC failed at {bad_file}")
    temporary.replace(destination)
    print(f"VERIFIED {destination.relative_to(ROOT)} ({total_bytes:,} bytes)")
    return destination


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--all", action="store_true", help="Reassemble every split archive")
    parser.add_argument("archives", nargs="*", help="Specific archive names from archive_parts.json")
    args = parser.parse_args()
    data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    names = sorted(data) if args.all or not args.archives else args.archives
    for name in names:
        if name not in data:
            parser.error(f"Unknown archive: {name}")
        reassemble(name, data[name])
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError, KeyError, zipfile.BadZipFile) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        raise SystemExit(1)

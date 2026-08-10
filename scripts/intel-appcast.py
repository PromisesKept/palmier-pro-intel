#!/usr/bin/env python3

import argparse
import base64
import binascii
import email.utils
import json
import os
import re
from pathlib import Path
import stat
import tempfile
import xml.etree.ElementTree as ET
from urllib.parse import urlparse


SPARKLE_NAMESPACE = "http://www.andymatuschak.org/xml-namespaces/sparkle"
SPARKLE = f"{{{SPARKLE_NAMESPACE}}}"
ET.register_namespace("sparkle", SPARKLE_NAMESPACE)


class AppcastError(ValueError):
    pass


def required_text(parent: ET.Element, name: str) -> str:
    child = parent.find(name)
    if child is None or not child.text or not child.text.strip():
        raise AppcastError(f"missing {name}")
    return child.text.strip()


def parse_appcast(path: Path) -> tuple[ET.ElementTree, ET.Element]:
    try:
        tree = ET.parse(path)
    except (OSError, ET.ParseError) as error:
        raise AppcastError(f"cannot parse {path}: {error}") from error
    root = tree.getroot()
    if root.tag != "rss" or root.get("version") != "2.0":
        raise AppcastError("root must be RSS 2.0")
    channel = root.find("channel")
    if channel is None:
        raise AppcastError("missing RSS channel")
    if "intel" not in required_text(channel, "title").lower():
        raise AppcastError("channel title must identify the Intel feed")
    return tree, channel


def decode_signature(value: str) -> bytes:
    try:
        signature = base64.b64decode(value, validate=True)
    except (binascii.Error, ValueError) as error:
        raise AppcastError("Sparkle signature is not valid base64") from error
    if len(signature) != 64:
        raise AppcastError("Sparkle Ed25519 signature must contain 64 bytes")
    return signature


def validate_pub_date(value: str, version: str | None = None) -> None:
    try:
        parsed = email.utils.parsedate_to_datetime(value)
        if parsed is None or parsed.utcoffset() is None:
            raise ValueError
    except (TypeError, ValueError) as error:
        prefix = f"version {version} has an" if version is not None else "pubDate is"
        raise AppcastError(f"{prefix} invalid pubDate" if version is not None else f"{prefix} invalid") from error


def validate_item(item: ET.Element) -> dict[str, object]:
    version = required_text(item, f"{SPARKLE}shortVersionString")
    pub_date = required_text(item, "pubDate")
    validate_pub_date(pub_date, version)
    try:
        build = int(required_text(item, f"{SPARKLE}version"))
    except ValueError as error:
        raise AppcastError(f"version {version} has a non-numeric build") from error
    if build <= 0:
        raise AppcastError(f"version {version} has an invalid build")
    if required_text(item, f"{SPARKLE}minimumSystemVersion") != "15.0":
        raise AppcastError(f"version {version} does not require macOS 15.0")

    enclosure = item.find("enclosure")
    if enclosure is None:
        raise AppcastError(f"version {version} has no enclosure")
    url = enclosure.get("url", "")
    parsed_url = urlparse(url)
    if parsed_url.scheme != "https" or Path(parsed_url.path).name != "PalmierPro-Intel.dmg":
        raise AppcastError(f"version {version} does not use the Intel HTTPS DMG")
    if enclosure.get("type") != "application/octet-stream":
        raise AppcastError(f"version {version} has an unexpected MIME type")
    try:
        length = int(enclosure.get("length", ""))
    except ValueError as error:
        raise AppcastError(f"version {version} has a non-numeric length") from error
    if length <= 0:
        raise AppcastError(f"version {version} has an invalid length")
    signature = enclosure.get(f"{SPARKLE}edSignature", "")
    decode_signature(signature)
    return {
        "version": version,
        "build": build,
        "pubDate": pub_date,
        "url": url,
        "length": length,
        "signature": signature,
    }


def validate_feed(
    path: Path,
    allow_empty: bool,
    dmg: Path | None,
    expected_url: str | None,
    expected_repository: str | None,
) -> list[dict[str, object]]:
    _, channel = parse_appcast(path)
    if expected_repository is not None:
        expected_link = f"https://github.com/{expected_repository}"
        if required_text(channel, "link").rstrip("/") != expected_link:
            raise AppcastError(f"channel link must equal {expected_link}")
    records = [validate_item(item) for item in channel.findall("item")]
    if not records and not allow_empty:
        raise AppcastError("Intel appcast has no releases")
    builds = [record["build"] for record in records]
    if builds != sorted(set(builds)):
        raise AppcastError("Sparkle builds must be unique and strictly increasing")
    versions = [record["version"] for record in records]
    if len(versions) != len(set(versions)):
        raise AppcastError("short versions must be unique")
    if expected_repository is not None:
        for record in records:
            expected_release_url = (
                f"https://github.com/{expected_repository}/releases/download/"
                f"intel-v{record['version']}/PalmierPro-Intel.dmg"
            )
            if record["url"] != expected_release_url:
                raise AppcastError(
                    f"version {record['version']} enclosure URL must equal {expected_release_url}"
                )
    if dmg is not None:
        if not records:
            raise AppcastError("cannot match a DMG against an empty feed")
        latest = records[-1]
        if latest["length"] != dmg.stat().st_size:
            raise AppcastError("latest enclosure length does not match the DMG")
        if expected_url is not None and latest["url"] != expected_url:
            raise AppcastError("latest enclosure URL does not match the release URL")
    return records


def write_tree(tree: ET.ElementTree, path: Path) -> None:
    ET.indent(tree, space="    ")
    existing_mode = stat.S_IMODE(path.stat().st_mode)
    descriptor, temporary_name = tempfile.mkstemp(prefix=f".{path.name}.", dir=path.parent)
    try:
        os.fchmod(descriptor, existing_mode)
        with os.fdopen(descriptor, "wb") as stream:
            tree.write(stream, encoding="utf-8", xml_declaration=True)
            stream.write(b"\n")
        os.replace(temporary_name, path)
    except BaseException:
        try:
            os.unlink(temporary_name)
        except FileNotFoundError:
            pass
        raise


def add_item(args: argparse.Namespace) -> None:
    records = validate_feed(
        args.appcast,
        allow_empty=True,
        dmg=None,
        expected_url=None,
        expected_repository=args.expected_repository,
    )
    if re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", args.version) is None:
        raise AppcastError("short version must use X.Y.Z format")
    if records and args.build <= records[-1]["build"]:
        raise AppcastError(f"build {args.build} must be greater than {records[-1]['build']}")
    if any(record["version"] == args.version for record in records):
        raise AppcastError(f"version {args.version} already exists")
    if args.length <= 0:
        raise AppcastError("DMG length must be positive")
    if urlparse(args.url).scheme != "https" or Path(urlparse(args.url).path).name != "PalmierPro-Intel.dmg":
        raise AppcastError("release URL must be HTTPS and end in PalmierPro-Intel.dmg")
    decode_signature(args.signature)
    validate_pub_date(args.pub_date)

    tree, channel = parse_appcast(args.appcast)
    item = ET.SubElement(channel, "item")
    ET.SubElement(item, "title").text = f"Version {args.version} (Intel)"
    ET.SubElement(item, "pubDate").text = args.pub_date
    ET.SubElement(item, f"{SPARKLE}version").text = str(args.build)
    ET.SubElement(item, f"{SPARKLE}shortVersionString").text = args.version
    ET.SubElement(item, f"{SPARKLE}minimumSystemVersion").text = "15.0"
    enclosure = ET.SubElement(item, "enclosure")
    enclosure.set("url", args.url)
    enclosure.set("length", str(args.length))
    enclosure.set("type", "application/octet-stream")
    enclosure.set(f"{SPARKLE}edSignature", args.signature)
    write_tree(tree, args.appcast)


def show_item(args: argparse.Namespace) -> None:
    records = validate_feed(
        args.appcast,
        allow_empty=False,
        dmg=None,
        expected_url=None,
        expected_repository=args.expected_repository,
    )
    matches = [record for record in records if args.version is None or record["version"] == args.version]
    if not matches:
        raise AppcastError(f"version {args.version} is not present in the Intel appcast")
    print(json.dumps(matches[-1], sort_keys=True))


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Validate and update Palmier Pro's Intel-only Sparkle feed")
    subparsers = parser.add_subparsers(dest="command", required=True)

    verify = subparsers.add_parser("verify")
    verify.add_argument("appcast", type=Path)
    verify.add_argument("--allow-empty", action="store_true")
    verify.add_argument("--dmg", type=Path)
    verify.add_argument("--expected-url")
    verify.add_argument("--expected-repository")

    add = subparsers.add_parser("add")
    add.add_argument("appcast", type=Path)
    add.add_argument("--version", required=True)
    add.add_argument("--build", required=True, type=int)
    add.add_argument("--pub-date", required=True)
    add.add_argument("--url", required=True)
    add.add_argument("--length", required=True, type=int)
    add.add_argument("--signature", required=True)
    add.add_argument("--expected-repository")

    show = subparsers.add_parser("show")
    show.add_argument("appcast", type=Path)
    show.add_argument("--version")
    show.add_argument("--expected-repository")
    return parser


def main() -> None:
    args = build_parser().parse_args()
    try:
        if args.command == "verify":
            records = validate_feed(
                args.appcast,
                args.allow_empty,
                args.dmg,
                args.expected_url,
                args.expected_repository,
            )
            print(f"Intel appcast validation passed ({len(records)} release(s))")
        elif args.command == "add":
            add_item(args)
            print(f"Added Intel appcast entry for {args.version} (build {args.build})")
        else:
            show_item(args)
    except (AppcastError, OSError) as error:
        raise SystemExit(f"error: {error}") from error


if __name__ == "__main__":
    main()

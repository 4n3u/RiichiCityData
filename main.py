#!/usr/bin/env python3

from __future__ import annotations

import concurrent.futures
import gzip
import hashlib
import io
import json
import re
import shutil
import struct
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path, PurePosixPath

import UnityPy

ROOT = Path(__file__).resolve().parent
ASSETS_DIR = ROOT / "assets"

API_URL = "https://cn2aws.sanbeiman.com/users/getLauncherAppVersion"
CHECK_VERSION_URL = "https://aga-alb.mahjong-jp.net/users/checkVersion"
USER_AGENT = "RiichiCityData/1.0"
HEADER_KEY = bytes.fromhex("331e1e8fe458ab4506d02c05ca008c46")
UNITYFS_MAGIC = b"UnityFS\x00"

MAX_WORKERS = 8
REQUEST_RETRIES = 5
RETRYABLE_STATUS = {408, 429, 500, 502, 503, 504}
HASH_RE = re.compile(r"^[0-9a-f]{32}$")
TOKEN_RE = re.compile(rb"\b[A-Za-z_][A-Za-z0-9_]*\b")

# Used only to propose MD5 preimages for hashed Lua names.  A proposal is
# accepted only when its MD5 exactly matches a real asset filename.
NAME_SUFFIXES = (
    "Binder", "ViewBinder", "Controller", "Manager", "Model", "Comp",
    "Component", "Panel", "Page", "Item", "Base", "Helper", "Utils", "Util",
    "Config", "Data", "Cfg", "Cmp", "Dlg", "Dialog", "Window", "Popup",
    "View", "Scene", "Ctrl", "State", "Processor", "Handler", "Type",
    "Template", "Temp", "Director", "Tree", "Launcher", "_config",
)
STANDARD_NAMES = (
    "dis_arm", "dis_arm64be", "dis_arm64le", "dis_armv5", "dis_armv6",
    "dis_armv7", "dis_mips", "dis_mips64", "dis_mips64el", "dis_mipsel",
    "dis_ppc", "dis_x64", "dis_x86", "testall", "test_lab", "testrpc",
)
KNOWN_NAMES = (
    "ActivityOneRoundFightBigRewardView",
    "ActivityOneRoundFightSmallRewardView",
    "ActivitySummerLiveDessertView",
    "AndroidUseCutOutItems",
    "AwakenExplosionHandler",
    "DynamicTabList",
    "GuideTeachingChooseView",
    "HuEffect_Template",
    "KJGameBuyConfirmView",
    "KoKuraShootGame",
    "KoKuraShootTarget",
    "MiniGameSimulatedWinEndView",
    "PressProgressCmp",
    "RoleInteractiveComponent",
    "SDKBindPhoneView",
    "SkillCardAddTwoChange",
    "SkillMahjongPkCmp",
    "SpecialPackLuaTemp",
    "StarActivityLevelRuleView",
    "growth_task_config",
    "head_avatar_config",
    "simulated_event_config",
    "task_active_box_config",
)
WORD_RE = re.compile(r"[A-Z]+(?=[A-Z][a-z]|\d|$)|[A-Z]?[a-z]+|\d+")
STORY_LANGUAGES = (
    "en", "ko", "jp", "ja", "cn", "chs", "cht", "tc", "tw", "zh", "zhcn",
    "zhtw", "kr", "han", "th", "vi", "id", "fr", "de", "es", "ru", "pt", "br",
)


def open_with_retry(request: urllib.request.Request, timeout: int = 120, attempts: int = REQUEST_RETRIES):
    """Open a request, retrying transient network failures with backoff."""
    for attempt in range(attempts):
        try:
            return urllib.request.urlopen(request, timeout=timeout)
        except urllib.error.HTTPError as exc:
            if exc.code in RETRYABLE_STATUS and attempt + 1 < attempts:
                exc.close()
                time.sleep(min(2**attempt, 8))
                continue
            raise
        except (urllib.error.URLError, TimeoutError, ConnectionError):
            if attempt + 1 >= attempts:
                raise
            time.sleep(min(2**attempt, 8))
    raise AssertionError("unreachable")


def fetch_latest_windows_url() -> tuple[str, str]:
    """Ask the launcher API for the current Windows client base URL and version."""
    request = urllib.request.Request(
        API_URL,
        data=b"{}",
        method="POST",
        headers={
            "User-Agent": USER_AGENT,
            "Accept": "application/json",
            "Content-Type": "application/json",
        },
    )
    with open_with_retry(request, timeout=60) as response:
        payload = json.loads(response.read().decode("utf-8"))

    if payload.get("code") != 0:
        raise RuntimeError(f"getLauncherAppVersion API error: {payload}")

    data = payload.get("data") or {}
    url = data.get("DownloadUrl")
    version = data.get("Version") or "unknown"
    if not isinstance(url, str) or not url.startswith(("https://", "http://")):
        raise RuntimeError(f"Windows download URL missing from API response: {payload}")
    return url.rstrip("/"), str(version)


def format_filelist_md5(data: bytes) -> str:
    """Format MD5 the same way the Windows launcher's filelist.bin does.

    Each digest byte is rendered with uppercase hex without zero-padding
    (equivalent to C#'s ``b.ToString("X")``).
    """
    return "".join(f"{byte:X}" for byte in hashlib.md5(data).digest())


def is_lua_base_entry(name: str) -> bool:
    """Select entries below .../StreamingAssets/Base whose name starts with lua."""
    path = PurePosixPath(name)
    parts = path.parts
    return (
        not name.endswith("/")
        and len(parts) >= 2
        and parts[-2] == "Base"
        and "StreamingAssets" in parts
        and parts[-1].startswith("lua")
    )


def fetch_lua_manifest(base_url: str) -> tuple[int, list[tuple[str, int, str]]]:
    """Download and parse filelist.bin, returning only StreamingAssets/Base/lua*."""
    request = urllib.request.Request(
        f"{base_url}/filelist.bin",
        headers={"User-Agent": USER_AGENT, "Accept-Encoding": "identity"},
    )
    with open_with_retry(request, timeout=120) as response:
        raw = response.read()

    if raw[:2] == b"\x1f\x8b":
        raw = gzip.decompress(raw)

    total_entries = 0
    selected: list[tuple[str, int, str]] = []
    for line in raw.decode("utf-8").splitlines():
        if not line:
            continue
        parts = line.split("\t")
        if len(parts) != 3:
            raise RuntimeError(f"malformed filelist.bin entry: {line!r}")
        total_entries += 1
        relative_raw, size_text, expected_md5 = parts
        relative = relative_raw.replace("\\", "/")
        path = PurePosixPath(relative)
        if path.is_absolute() or ".." in path.parts:
            raise RuntimeError(f"unsafe path in filelist.bin: {relative_raw!r}")
        if is_lua_base_entry(relative):
            selected.append((relative, int(size_text), expected_md5.upper()))

    if not selected:
        raise RuntimeError("no lua* bundles found in filelist.bin")
    return total_entries, selected


def download_bundle(
    base_url: str, relative: str, expected_size: int, expected_md5: str
) -> tuple[str, bytes]:
    """Download one bundle directly from CloudFront and verify its size and MD5."""
    url = f"{base_url}/{urllib.parse.quote(relative, safe='/')}"
    request = urllib.request.Request(
        url,
        headers={"User-Agent": USER_AGENT, "Accept-Encoding": "identity"},
    )
    with open_with_retry(request, timeout=120) as response:
        data = response.read()

    if len(data) != expected_size:
        raise RuntimeError(
            f"size mismatch for {relative}: expected {expected_size}, got {len(data)}"
        )
    actual_md5 = format_filelist_md5(data)
    if actual_md5 != expected_md5:
        raise RuntimeError(
            f"MD5 mismatch for {relative}: expected {expected_md5}, got {actual_md5}"
        )
    return relative, data


def download_lua_bundles(base_url: str) -> dict[str, bytes]:
    """Read filelist.bin and download only the lua* bundle entries."""
    total_entries, selected = fetch_lua_manifest(base_url)
    selected_bytes = sum(size for _, size, _ in selected)
    print(
        f"filelist.bin: {total_entries} entries; "
        f"{len(selected)} lua* bundles, {selected_bytes} bytes"
    )

    bundles: dict[str, bytes] = {}
    errors: list[str] = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=MAX_WORKERS) as pool:
        futures = {
            pool.submit(download_bundle, base_url, relative, size, expected_md5): relative
            for relative, size, expected_md5 in selected
        }
        for future in concurrent.futures.as_completed(futures):
            relative = futures[future]
            try:
                name, data = future.result()
                bundles[name] = data
            except Exception as exc:  # keep going so all failures are visible
                errors.append(f"{relative}: {type(exc).__name__}: {exc}")

    if errors:
        raise RuntimeError("failed to download bundles:\n" + "\n".join(sorted(errors)))
    print(f"Downloaded {len(bundles)} lua* bundles")
    return bundles


def extract_bundle_assets(bundle_name: str, raw: bytes) -> dict[str, bytes]:
    """Extract TextAssets from one UnityFS bundle."""
    if raw[:16] == HEADER_KEY and raw[16:24] == UNITYFS_MAGIC:
        payload = raw[16:]
    elif raw[:8] == UNITYFS_MAGIC:
        payload = raw
    else:
        raise RuntimeError(
            f"{bundle_name}: not a recognized UnityFS bundle "
            f"(prefix {raw[:24].hex()})"
        )

    environment = UnityPy.load(io.BytesIO(payload))
    result: dict[str, bytes] = {}

    for obj in environment.objects:
        if obj.type.name != "TextAsset":
            continue
        container = obj.container
        if not container or not isinstance(container, str):
            raise RuntimeError(f"{bundle_name}: TextAsset has no container path")

        container_path = PurePosixPath(container)
        if (
            container_path.is_absolute()
            or ".." in container_path.parts
            or container_path.parts[:2] != ("assets", "lua")
        ):
            raise RuntimeError(f"{bundle_name}: unexpected container path {container!r}")

        asset = obj.read()
        script = asset.m_Script
        if isinstance(script, bytes):
            data = script
        else:
            data = script.encode("utf-8", "surrogateescape")

        output_path = container_path.as_posix()
        if output_path in result:
            raise RuntimeError(f"duplicate output path: {output_path}")
        result[output_path] = data

    return result


def extract_all_assets(bundles: dict[str, bytes]) -> dict[str, bytes]:
    """Extract every bundle into container paths."""
    files: dict[str, bytes] = {}

    for i, (bundle_name, raw) in enumerate(sorted(bundles.items()), 1):
        bundle_files = extract_bundle_assets(bundle_name, raw)
        for path, data in bundle_files.items():
            if path in files:
                raise RuntimeError(f"duplicate output path across bundles: {path}")
            files[path] = data
        if i % 50 == 0 or i == len(bundles):
            print(f"[{i}/{len(bundles)}] {bundle_name.rsplit('/', 1)[-1]}: "
                  f"{len(bundle_files)} TextAssets", flush=True)

    print(f"Extracted {len(files)} files ({len(bundles)} bundles)")
    return files


def write_assets(files: dict[str, bytes]) -> None:
    """Replace assets/ atomically enough for an updater, removing stale files."""
    staging = ROOT / ".assets-staging"
    backup = ROOT / ".assets-backup"
    if staging.exists():
        shutil.rmtree(staging)
    if backup.exists():
        shutil.rmtree(backup)

    for relative, data in sorted(files.items()):
        relative_path = PurePosixPath(relative)
        if relative_path.parts[0] != "assets":
            raise ValueError(f"unexpected output path: {relative}")
        # `staging` becomes the repository's assets/ directory, so drop the
        # leading container prefix to avoid assets/assets/....
        target = staging.joinpath(*relative_path.parts[1:])
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(data)

    moved_old = False
    try:
        if ASSETS_DIR.exists():
            ASSETS_DIR.rename(backup)
            moved_old = True
        staging.rename(ASSETS_DIR)
    except Exception:
        if moved_old and backup.exists() and not ASSETS_DIR.exists():
            backup.rename(ASSETS_DIR)
        raise
    if moved_old and backup.exists():
        shutil.rmtree(backup)
    print(f"Wrote {len(files)} files to {ASSETS_DIR}")


def load_existing_names() -> dict[str, str]:
    """Recover the hash -> original-name map from the currently stored tree.

    A file kept under its original name already gives us the inverse of the
    game's md5("<name>.lua") scheme.  Hashed fallback names are skipped.
    """
    names: dict[str, str] = {}
    if not ASSETS_DIR.exists():
        return names
    for path in ASSETS_DIR.rglob("*.lua"):
        if HASH_RE.fullmatch(path.stem):
            continue
        names[hashlib.md5(path.name.encode("utf-8")).hexdigest()] = path.name
    return names


def infer_missing_names(
    files: dict[str, bytes], existing: dict[str, str]
) -> dict[str, str]:
    """Infer original Lua filenames from identifiers and literal module ids.

    Stored names are md5("<original basename>.lua"); a proposal is accepted
    only on an exact MD5 match.  This lets a fresh checkout rebuild the name
    mapping without a checked-in mapping table.
    """
    missing: set[str] = set()
    hash_to_dir: dict[str, str] = {}
    for relative in files:
        path = PurePosixPath(relative)
        if not path.name.endswith(".lua.bytes"):
            continue
        stem = path.name[: -len(".lua.bytes")]
        if HASH_RE.fullmatch(stem):
            hash_to_dir[stem] = path.parent.as_posix()
            if stem not in existing:
                missing.add(stem)
    if not missing:
        return {}

    tokens: set[str] = set()
    for data in files.values():
        tokens.update(match.group(0).decode("ascii") for match in TOKEN_RE.finditer(data))

    stems = set(tokens)
    for token in tokens:
        parts = token.split("_")
        for i in range(1, len(parts)):
            stems.add("_".join(parts[:i]))
            stems.add("_".join(parts[i:]))

        boundaries = [
            i
            for i, char in enumerate(token)
            if i > 0
            and char.isupper()
            and (token[i - 1].islower() or token[i - 1].isdigit())
        ]
        for i in boundaries:
            stems.add(token[:i])
            stems.add(token[i:])

        for suffix in NAME_SUFFIXES:
            if token.endswith(suffix) and len(token) > len(suffix):
                stems.add(token[: -len(suffix)])

    candidates = set(stems)
    for candidate in list(stems):
        if candidate:
            candidates.add(candidate[0].lower() + candidate[1:])
            candidates.add(candidate[0].upper() + candidate[1:])
            candidates.add(candidate.lower())
    candidates.update(STANDARD_NAMES)
    candidates.update(KNOWN_NAMES)

    found: dict[str, str] = {}
    md5 = hashlib.md5

    def consider(candidate: str) -> None:
        digest = md5((candidate + ".lua").encode("utf-8")).hexdigest()
        if digest in missing:
            missing.remove(digest)
            found[digest] = candidate + ".lua"

    for candidate in candidates:
        consider(candidate)

    # Numbered story tables whose ids are not otherwise present in Lua source.
    for number in range(1_000_000):
        consider(f"story_{number:06d}")

    # Some story tables have a language suffix: story_801021_en etc.
    story_ids: set[str] = set()
    for data in files.values():
        story_ids.update(
            match.group(1).decode("ascii")
            for match in re.finditer(rb"story_(\d{4,8})", data)
        )
    for story_id in story_ids:
        for language in STORY_LANGUAGES:
            for prefix in ("story_", ""):
                for separator in ("_", ""):
                    consider(f"{prefix}{story_id}{separator}{language}")

    # Pac-Man map tables loaded via Config/mapconfig/map_<mapId>_<num>.
    for map_id in range(1, 100):
        for num in range(1, 10):
            consider(f"map_{map_id}_{num}")

    # StarChat link tables loaded via Config/links/link_<eventId>.
    link_account_ids: set[str] = set()
    for data in files.values():
        link_account_ids.update(
            match.group(1).decode("ascii")
            for match in re.finditer(rb"\baccountID\s*=\s*(\d{4,10})\b", data)
        )
        link_account_ids.update(
            match.group(1).decode("ascii")
            for match in re.finditer(rb"\blink_(\d{4,10})_", data)
        )
    for account_id in link_account_ids:
        consider(f"link_{account_id}")
        consider(f"link_{account_id}_org")
        for index in range(1, 100):
            consider(f"link_{account_id}{index:02d}")

    # Try appending common suffixes to discovered stems.
    suffix_bytes = [(suffix + ".lua").encode("utf-8") for suffix in NAME_SUFFIXES]
    if missing:
        suffix_stems = {
            stem
            for stem in stems
            if 2 <= len(stem) <= 40 and not stem.startswith("_") and not stem.endswith("_")
        }
        for stem in list(suffix_stems):
            if stem[0].islower() and "_" not in stem:
                suffix_stems.add(stem[0].upper() + stem[1:])
        for stem in suffix_stems:
            stem_bytes = stem.encode("utf-8")
            for suffix, suf_bytes in zip(NAME_SUFFIXES, suffix_bytes):
                digest = md5(stem_bytes + suf_bytes).hexdigest()
                if digest in missing:
                    missing.remove(digest)
                    found[digest] = stem + suffix + ".lua"
            if not missing:
                break

    # Try directory sibling common prefixes + PascalCase candidates (+ suffixes).
    if missing:
        dir_sibs: dict[str, set[str]] = {}
        dir_missing: dict[str, set[str]] = {}
        for digest, directory in hash_to_dir.items():
            resolved = found.get(digest) or existing.get(digest)
            if resolved is not None:
                dir_sibs.setdefault(directory, set()).add(resolved[: -len(".lua")])
            elif digest in missing:
                dir_missing.setdefault(directory, set()).add(digest)

        pascal_cands = {
            stem
            for stem in stems
            if 2 <= len(stem) <= 30 and stem[0].isupper() and "_" not in stem
        }
        for stem in stems:
            if 2 <= len(stem) <= 30 and stem[0].islower() and "_" not in stem and stem.isalpha():
                pascal_cands.add(stem[0].upper() + stem[1:])
            elif (
                2 <= len(stem) <= 30
                and stem[0].islower()
                and "_" not in stem
                and any(char.isupper() for char in stem[1:])
            ):
                pascal_cands.add(stem[0].upper() + stem[1:])

        for directory, dir_miss in sorted(dir_missing.items()):
            sibs = dir_sibs.get(directory)
            if not sibs or len(sibs) < 2:
                continue
            prefix_counts: dict[str, int] = {}
            for name in sibs:
                words = WORD_RE.findall(name)
                for i in range(1, len(words)):
                    prefix = "".join(words[:i])
                    if len(prefix) >= 4:
                        prefix_counts[prefix] = prefix_counts.get(prefix, 0) + 1
            prefixes = {prefix for prefix, count in prefix_counts.items() if count >= 2}
            max_prefixes = {
                prefix
                for prefix in prefixes
                if not any(
                    other != prefix
                    and other.startswith(prefix)
                    and prefix_counts[other] == prefix_counts[prefix]
                    for other in prefixes
                )
            }
            for prefix in sorted(max_prefixes):
                prefix_bytes = prefix.encode("utf-8")
                for cand in pascal_cands:
                    base_bytes = prefix_bytes + cand.encode("utf-8")
                    digest = md5(base_bytes + b".lua").hexdigest()
                    if digest in dir_miss:
                        missing.remove(digest)
                        dir_miss.remove(digest)
                        found[digest] = prefix + cand + ".lua"
                        for suffix, suf_bytes in zip(NAME_SUFFIXES, suffix_bytes):
                            digest2 = md5(base_bytes + suf_bytes).hexdigest()
                            if digest2 in dir_miss:
                                missing.remove(digest2)
                                dir_miss.remove(digest2)
                                found[digest2] = prefix + cand + suffix + ".lua"
                        if not dir_miss:
                            break
                if not dir_miss:
                    break

    print(f"Inferred {len(found)} original names from Lua contents; {len(missing)} hashes remain")
    return found


def apply_name_map(
    files: dict[str, bytes], name_map: dict[str, str]
) -> tuple[dict[str, bytes], int, int]:
    """Rename hashed .lua.bytes entries to original .lua names where known."""
    output: dict[str, bytes] = {}
    resolved = 0
    unresolved = 0

    for relative, data in files.items():
        path = PurePosixPath(relative)
        output_path = relative
        if path.name.endswith(".lua.bytes"):
            stem = path.name[: -len(".lua.bytes")]
            mapped = name_map.get(stem)
            if mapped is None:
                output_name = f"{stem}.lua"
                unresolved += 1
            else:
                if mapped != PurePosixPath(mapped).name or "/" in mapped or "\\" in mapped:
                    raise ValueError(f"invalid mapped filename: {mapped!r}")
                if not mapped.endswith(".lua"):
                    raise ValueError(f"mapped filename does not end in .lua: {mapped!r}")
                output_name = mapped
                resolved += 1
            output_path = path.with_name(output_name).as_posix()

        if output_path in output:
            raise RuntimeError(f"duplicate output path across bundles: {output_path}")
        output[output_path] = data

    return output, resolved, unresolved


def fetch_latest_hot_update(version: str) -> tuple[str, str] | None:
    """Query the game's checkVersion API for the Windows hot-update URL."""
    request = urllib.request.Request(
        CHECK_VERSION_URL,
        data=json.dumps(
            {"version": version, "channel": "default", "platform": "pc"}
        ).encode("utf-8"),
        method="POST",
        headers={
            "User-Agent": USER_AGENT,
            "Accept": "application/json",
            "Content-Type": "application/json",
        },
    )
    with open_with_retry(request, timeout=60) as response:
        payload = json.loads(response.read().decode("utf-8"))

    if payload.get("code") != 0:
        raise RuntimeError(f"checkVersion API error: {payload}")

    data = payload.get("data") or {}
    hot_url = data.get("HotUpdateUrl") or ""
    res_version = str(data.get("MinVersion") or "unknown")
    if not hot_url:
        return None
    if not isinstance(hot_url, str) or not hot_url.startswith(("https://", "http://")):
        raise RuntimeError(f"invalid HotUpdateUrl in API response: {payload}")
    return hot_url.rstrip("/"), res_version


def _read_7bit_str(buf: bytes, pos: int) -> tuple[str, int]:
    """Read a .NET BinaryWriter length-prefixed UTF-8 string."""
    length = 0
    shift = 0
    while True:
        byte = buf[pos]
        pos += 1
        length |= (byte & 0x7F) << shift
        if not (byte & 0x80):
            return buf[pos : pos + length].decode("utf-8"), pos + length
        shift += 7


def fetch_hot_update_manifest(
    hot_url: str,
) -> tuple[int, list[tuple[str, str, int, int, int]]]:
    """Download and parse base_version.txt, returning lua* bundle ranges."""
    request = urllib.request.Request(
        f"{hot_url}/base_version.txt",
        headers={"User-Agent": USER_AGENT, "Accept-Encoding": "identity"},
    )
    with open_with_retry(request, timeout=120) as response:
        raw = response.read()

    pos = 0
    (count,) = struct.unpack_from("<I", raw, pos)
    pos += 4

    selected: list[tuple[str, str, int, int, int]] = []
    for _ in range(count):
        name, pos = _read_7bit_str(raw, pos)
        md5_hex, pos = _read_7bit_str(raw, pos)
        (size,) = struct.unpack_from("<q", raw, pos)
        pos += 8
        md5_repeat, pos = _read_7bit_str(raw, pos)
        (_flags,) = struct.unpack_from("<q", raw, pos)
        pos += 8
        module, pos = _read_7bit_str(raw, pos)
        (start,) = struct.unpack_from("<q", raw, pos)
        pos += 8
        (end,) = struct.unpack_from("<q", raw, pos)
        pos += 8

        if md5_hex != md5_repeat:
            raise RuntimeError(f"MD5 mismatch inside base_version.txt for {name!r}")
        if end - start + 1 != size:
            raise RuntimeError(
                f"range mismatch for {name!r}: {start}-{end} vs size {size}"
            )
        if is_lua_base_entry(f"StreamingAssets/{module}/{name}"):
            selected.append((name, md5_hex.lower(), size, start, end))

    if pos != len(raw):
        raise RuntimeError(
            f"base_version.txt trailing bytes: parsed {pos} of {len(raw)}"
        )
    if not selected:
        raise RuntimeError("no lua* bundles found in base_version.txt")
    return count, selected


def download_hot_update_range(
    hot_url: str, name: str, expected_md5: str, size: int, start: int, end: int
) -> tuple[str, bytes]:
    """Fetch one bundle slice from base_res_bundle_data.dat and verify it."""
    request = urllib.request.Request(
        f"{hot_url}/base_res_bundle_data.dat",
        headers={
            "User-Agent": USER_AGENT,
            "Accept-Encoding": "identity",
            "Range": f"bytes={start}-{end}",
        },
    )
    with open_with_retry(request, timeout=120) as response:
        if response.status != 206:
            raise RuntimeError(
                f"range request for {name} returned HTTP {response.status}: {start}-{end}"
            )
        data = response.read()

    if len(data) != size:
        raise RuntimeError(
            f"size mismatch for {name}: expected {size}, got {len(data)}"
        )
    actual_md5 = hashlib.md5(data).hexdigest()
    if actual_md5 != expected_md5:
        raise RuntimeError(
            f"MD5 mismatch for {name}: expected {expected_md5}, got {actual_md5}"
        )
    bundle_name = name[: -len(".zip")] if name.endswith(".zip") else name
    return bundle_name, data


def download_hot_update_lua_bundles(hot_url: str) -> dict[str, bytes]:
    """Read base_version.txt and download all lua* bundles with hot-updates."""
    total_entries, selected = fetch_hot_update_manifest(hot_url)
    selected_bytes = sum(size for _, _, size, _, _ in selected)
    print(
        f"base_version.txt: {total_entries} entries; "
        f"{len(selected)} lua* bundles, {selected_bytes} bytes"
    )

    bundles: dict[str, bytes] = {}
    errors: list[str] = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=MAX_WORKERS) as pool:
        futures = {
            pool.submit(
                download_hot_update_range,
                hot_url,
                name,
                expected_md5,
                size,
                start,
                end,
            ): name
            for name, expected_md5, size, start, end in selected
        }
        for future in concurrent.futures.as_completed(futures):
            name = futures[future]
            try:
                bundle_name, data = future.result()
                bundles[bundle_name] = data
            except Exception as exc:  # keep going so all failures are visible
                errors.append(f"{name}: {type(exc).__name__}: {exc}")

    if errors:
        raise RuntimeError(
            "failed to download hot-update bundles:\n" + "\n".join(sorted(errors))
        )
    print(f"Downloaded {len(bundles)} hot-update lua* bundles")
    return bundles


def main() -> None:
    name_map = load_existing_names()
    print(f"Loaded {len(name_map)} original names from the existing asset tree")

    windows_url, version = fetch_latest_windows_url()
    print(f"Windows client {version}: {windows_url}")

    hot_update = fetch_latest_hot_update(version)
    if hot_update is not None:
        hot_url, res_version = hot_update
        print(f"Windows hot-update {res_version}: {hot_url}")
        bundles = download_hot_update_lua_bundles(hot_url)
    else:
        print("No hot-update URL returned; falling back to base filelist.bin")
        bundles = download_lua_bundles(windows_url)
    files = extract_all_assets(bundles)
    name_map.update(infer_missing_names(files, name_map))
    files, resolved, unresolved = apply_name_map(files, name_map)
    print(f"Original names resolved for {resolved} Lua files; {unresolved} keep hash names")
    write_assets(files)


if __name__ == "__main__":
    main()

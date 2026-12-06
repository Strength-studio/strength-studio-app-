#!/usr/bin/env python3
"""Verify Flutter mobile API paths against the versioned backend OpenAPI snapshot.

Ensures:
1. Every REST endpoint referenced in lib/*.dart matches an explicit path in contracts/openapi.snapshot.json.
2. Zero unauthorized admin-only financial/commission endpoints or direct database drivers are referenced.
3. contracts/SOURCE.json records provenance metadata for the OpenAPI snapshot.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

FORBIDDEN_PATH_PATTERNS = [
    re.compile(r"/admin/commissions", re.IGNORECASE),
    re.compile(r"/operations/(?:report|queues|audit|exports|readiness)", re.IGNORECASE),
    re.compile(r"postgresql://|postgres://", re.IGNORECASE),
]

EXACT_OR_PREFIX_ROOTS = (
    "me",
    "bookings",
    "notifications",
    "payments",
    "health",
)
PREFIX_ONLY_ROOTS = (
    "auth/",
    "client/",
    "coach/",
    "attendance/",
    "entitlements/",
    "finance/",
    "memberships/",
    "purchases/",
    "scheduling/",
    "studio-settings/",
)

# Match Dart string literals while allowing nested ${...} interpolations containing inner quotes
DART_STR_RE = re.compile(
    r"'(?:\\.|(?:\$\{[^}]*\})|[^'\\])*'|\"(?:\\.|(?:\$\{[^}]*\})|[^\"\\])*\""
)


def normalize_openapi_path(path: str) -> list[str]:
    p = path.strip()
    if p.startswith("/api/v1/"):
        p = p[len("/api/v1/"):]
    elif p.startswith("/"):
        p = p[1:]
    return [re.sub(r"^\{[^}]+\}$", "{param}", seg) for seg in p.split("/") if seg]


def normalize_dart_path(raw: str) -> list[str] | None:
    s = raw.strip()
    if not s or " " in s or "\n" in s:
        return None
    if s.startswith("/api/v1/"):
        s = s[len("/api/v1/"):]
    elif s.startswith("/"):
        s = s[1:]
    s = s.split("?", 1)[0].rstrip("/")
    valid = any(s == r or s.startswith(r + "/") for r in EXACT_OR_PREFIX_ROOTS) or any(
        s.startswith(r) for r in PREFIX_ONLY_ROOTS
    )
    if not valid:
        return None
    s = re.sub(r"\$\{[^}]+\}", "{param}", s)
    s = re.sub(r"\$[A-Za-z_][A-Za-z0-9_]*", "{param}", s)
    segs = [seg for seg in s.split("/") if seg]
    if len(segs) == 1 and segs[0] not in ("me", "bookings", "notifications", "payments", "health"):
        return None
    return segs


def matches_openapi(dart_segs: list[str], openapi_routes: list[list[str]]) -> bool:
    for route in openapi_routes:
        if len(route) == len(dart_segs):
            if all(
                d == r or d == "{param}" or r == "{param}"
                for d, r in zip(dart_segs, route)
            ):
                return True
        # Also allow prefix match when Dart concatenates + id at callsite (e.g., 'finance/purchases/' + id)
        if len(dart_segs) < len(route) and route[len(dart_segs)] == "{param}":
            if all(
                d == r or d == "{param}" or r == "{param}"
                for d, r in zip(dart_segs, route[: len(dart_segs)])
            ):
                return True
    return False


def verify(root: Path = ROOT) -> dict:
    contract_file = root / "contracts" / "openapi.snapshot.json"
    source_file = root / "contracts" / "SOURCE.json"
    if not contract_file.is_file():
        raise FileNotFoundError(f"Missing OpenAPI snapshot: {contract_file}")
    if not source_file.is_file():
        raise FileNotFoundError(f"Missing contract provenance: {source_file}")

    openapi = json.loads(contract_file.read_text(encoding="utf-8"))
    source = json.loads(source_file.read_text(encoding="utf-8"))
    if not source.get("sourceCommitSha") or len(source["sourceCommitSha"]) != 40:
        raise ValueError("contracts/SOURCE.json must contain a full 40-char sourceCommitSha")

    openapi_routes = [
        normalize_openapi_path(p) for p in openapi.get("paths", {}).keys()
    ]
    if not openapi_routes:
        raise ValueError("OpenAPI snapshot contains no paths")

    discovered: set[tuple[str, ...]] = set()
    forbidden_hits: list[str] = []
    lib_dir = root / "lib"
    for dart_file in sorted(lib_dir.glob("*.dart")):
        text = dart_file.read_text(encoding="utf-8")
        for pat in FORBIDDEN_PATH_PATTERNS:
            if pat.search(text):
                forbidden_hits.append(f"{dart_file.name}: {pat.pattern}")
        for match in DART_STR_RE.finditer(text):
            lit = match.group(0)[1:-1]
            segs = normalize_dart_path(lit)
            if segs:
                discovered.add(tuple(segs))

    if forbidden_hits:
        raise ValueError(f"Forbidden backend/DB references in mobile lib/: {forbidden_hits}")

    unmatched = [
        "/".join(segs)
        for segs in sorted(discovered)
        if not matches_openapi(list(segs), openapi_routes)
    ]
    if unmatched:
        raise ValueError(f"Mobile Dart paths missing from OpenAPI snapshot: {unmatched}")

    return {
        "status": "OK",
        "sourceCommitSha": source["sourceCommitSha"],
        "openapiPathCount": len(openapi_routes),
        "verifiedMobilePaths": len(discovered),
    }


if __name__ == "__main__":
    try:
        result = verify()
        print(json.dumps(result, indent=2))
    except Exception as exc:
        print(f"API CONTRACT VERIFICATION FAILED: {exc}", file=sys.stderr)
        sys.exit(1)

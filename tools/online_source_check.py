#!/usr/bin/env python3
"""Manual, best-effort availability check for ledger source URLs."""
from __future__ import annotations

import csv
import urllib.error
import urllib.request
from collections import Counter
from pathlib import Path
from typing import NamedTuple

LEDGER = Path("official_sources/versions.csv")
REPORT = Path("online-source-results.md")
TIMEOUT = 15
MAX_BYTES = 65536
MAINTENANCE_MARKERS = (
    "maintenance", "temporarily unavailable", "under construction",
    "service unavailable", "site is currently unavailable",
)
LOGIN_MARKERS = (
    "sign in", "log in", "login", "password", "用户名", "登录", "账号",
)


class Result(NamedTuple):
    classification: str
    status: str
    final_url: str
    reason: str


def classify_response(url: str, status: str, final_url: str, content_type: str,
                      body: bytes) -> Result:
    text = body[:MAX_BYTES].decode("utf-8", errors="replace").lower()
    ctype = content_type.lower()
    if not body.strip():
        return Result("unverified", status, final_url, "empty response body")
    if status.startswith("3"):
        return Result("unverified", status, final_url, "redirect response; target content not established")
    if final_url != url and _is_homepage(final_url):
        return Result("unverified", status, final_url, "redirected to homepage; requested document not established")
    if any(marker in text for marker in MAINTENANCE_MARKERS):
        return Result("maintenance-page", status, final_url, "maintenance marker in response body")
    if "application/pdf" in ctype or body.lstrip().startswith(b"%PDF-"):
        if body.lstrip().startswith(b"%PDF-"):
            return Result("target-document-readable", status, final_url, "PDF signature present")
        return Result("unverified", status, final_url, "PDF content type but PDF signature absent")
    if any(marker in text for marker in LOGIN_MARKERS):
        return Result("unverified", status, final_url, "login/authentication page; target document not established")
    if status.isdigit() and 200 <= int(status) < 300 and ("html" in ctype or "text/" in ctype) and text.strip():
        return Result("target-document-readable", status, final_url, "non-empty text/HTML body; no login or maintenance marker")
    return Result("host-responded", status, final_url, f"response received; target content not established (content-type={content_type or 'unspecified'})")


def _is_homepage(url: str) -> bool:
    from urllib.parse import urlparse
    return urlparse(url).path.rstrip("/") == ""


def check_url(url: str) -> Result:
    req = urllib.request.Request(url, headers={"User-Agent": "GlobalESGLean-source-check/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=TIMEOUT) as response:
            final_url = response.geturl()
            status = str(response.status)
            content_type = response.headers.get("Content-Type", "")
            body = response.read(MAX_BYTES)
        return classify_response(url, status, final_url, content_type, body)
    except urllib.error.HTTPError as exc:
        return Result("host-responded", str(exc.code), exc.geturl() or url, f"HTTP error: {exc.reason}")
    except Exception as exc:
        return Result("unverified", "—", url, f"{type(exc).__name__}: {exc}")


def load_sources(path: Path = LEDGER) -> list[str]:
    with path.open(encoding="utf-8-sig", newline="") as stream:
        rows = csv.DictReader(stream)
        return sorted({row.get("official_source_url", "").strip() for row in rows
                       if row.get("official_source_url", "").strip().startswith("https://")})


def generate_report(sources: list[str], output: Path = REPORT) -> Counter:
    totals: Counter = Counter()
    with output.open("w", encoding="utf-8", newline="\n") as report:
        report.write("# Online official-source availability results\n\n")
        report.write("| Source URL | Classification | Final URL | HTTP status | Reason |\n|---|---|---|---|---|\n")
        for url in sources:
            result = check_url(url)
            totals[result.classification] += 1
            cells = (url, result.classification, result.final_url, result.status, result.reason)
            report.write("| " + " | ".join(str(c).replace("|", "/").replace("\n", " ") for c in cells) + " |\n")
        report.write("\n## Classification totals\n\n")
        for category in ("host-responded", "target-document-readable", "maintenance-page", "unverified"):
            report.write(f"- {category}: {totals[category]}\n")
        report.write(f"- total URLs checked: {len(sources)}\n")
        report.write("\n## Review note\n\nOnline checks are manual and best-effort. `target-document-readable` indicates only a sampled response, not semantic validation. Review each `unverified` row and the downloaded artifact after the manual workflow run.\n")
    return totals


def main() -> None:
    sources = load_sources()
    totals = generate_report(sources)
    print(f"Per-source report: {REPORT}")
    print(f"Classification totals: {dict(totals)}; total URLs: {len(sources)}")


if __name__ == "__main__":
    main()

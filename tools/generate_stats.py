#!/usr/bin/env python3
"""Generate deterministic repository statistics from Git-tracked inputs.

The fixed report contains no clock/toolchain data, so rerunning it for the same
commit and tracked inputs is byte-identical.  Volatile build metadata is written
separately under ``build-artifacts/source-stats.run.log``.
"""
from __future__ import annotations

import csv
import datetime as dt
import pathlib
import platform
import shutil
import subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "official_sources"
REPORTS = SRC / "_reports"
EXCLUDED_PARTS = {"_reports", "_extracted", "invalid_downloads"}
ARCHIVE_SUFFIXES = {".pdf", ".html", ".htm"}
TEXT_SUFFIXES = {".txt", ".md", ".html", ".htm"}


def git_files() -> list[pathlib.Path]:
    out = subprocess.check_output(["git", "-C", str(ROOT), "ls-files", "-z"])
    return [ROOT / item for item in out.decode().split("\0") if item]


def excluded(path: pathlib.Path) -> bool:
    rel = path.relative_to(ROOT)
    try:
        under_src = rel.parts.index("official_sources")
    except ValueError:
        return True
    return any(part in EXCLUDED_PARTS for part in rel.parts[under_src + 1 :])


def substantive_words(path: pathlib.Path) -> int:
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return 0
    # Keep the text statistic stable and intentionally simple; HTML tags count
    # as source text, while reports/caches are excluded by the file scope.
    return len(text.split())


def version_count() -> int:
    with (SRC / "versions.csv").open(encoding="utf-8-sig", newline="") as fh:
        rows = csv.DictReader(fh)
        return len({(row.get("document_id", ""), row.get("version_or_period", "")) for row in rows})


def command_version(command: str, flag: str) -> str:
    path = shutil.which(command)
    if not path:
        return "not installed"
    try:
        proc = subprocess.run([path, flag], capture_output=True, text=True, timeout=10)
        return (proc.stdout or proc.stderr).splitlines()[0].strip()
    except Exception as exc:  # pragma: no cover - environment dependent
        return f"unavailable ({type(exc).__name__})"


def main() -> None:
    tracked = git_files()
    archive = [p for p in tracked if p.is_file() and not excluded(p) and p.suffix.lower() in ARCHIVE_SUFFIXES]
    text = [p for p in tracked if p.is_file() and not excluded(p) and p.suffix.lower() in TEXT_SUFFIXES]
    lean = [p for p in tracked if p.is_file() and p.suffix == ".lean" and "GlobalESGLean" in p.relative_to(ROOT).parts]
    # Provisions/checks have no repository-wide machine-readable annotation.
    # Do not infer them from declarations: report them explicitly as uncounted.
    provisions = "未统计 (not-counted)"
    checks = "未统计 (not-counted)"
    head = subprocess.check_output(["git", "-C", str(ROOT), "rev-parse", "HEAD"], text=True).strip()
    fixed = f"""# Official-source extraction and statistics

Generated deterministically by `python3 tools/generate_stats.py` from Git-tracked inputs.

## Current computed statistics

| Measure | Count | Definition |
|---|---:|---|
| Archive source files | {len(archive)} | Tracked PDF/HTML files under `official_sources/`, excluding caches, failed downloads, and reports |
| Available text files | {len(text)} | Tracked TXT/Markdown/HTML files in the same excluded scope |
| Available text words | {sum(substantive_words(p) for p in text)} | Whitespace-delimited words in available text files |
| Deduplicated versions | {version_count()} | Unique `(document_id, version_or_period)` pairs in tracked `versions.csv` |
| Lean modules | {len(lean)} | Tracked `GlobalESGLean/**/*.lean` files |
| Provisions | {provisions} | No explicit repository-wide provision annotation |
| Implemented checks | {checks} | No explicit repository-wide check annotation |

Archive-material counts include every tracked PDF/HTML artifact, including metadata-only or translation captures. Available-text counts only indicate extractable text files and do not claim normative coverage. PDF OCR is not performed by this script.
"""
    REPORTS.mkdir(parents=True, exist_ok=True)
    (REPORTS / "source-stats.md").write_text(fixed, encoding="utf-8")
    run_log = (
        f"run_date={dt.datetime.now(dt.timezone.utc).isoformat()}\n"
        f"git_head={head}\n"
        f"python={platform.python_version()}\n"
        f"pdftotext={command_version('pdftotext', '-v')}\n"
    )
    (ROOT / "build-artifacts").mkdir(parents=True, exist_ok=True)
    (ROOT / "build-artifacts" / "source-stats.run.log").write_text(run_log, encoding="utf-8")
    print(fixed, end="")


if __name__ == "__main__":
    main()

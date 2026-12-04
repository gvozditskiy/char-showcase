#!/usr/bin/env python3
"""Fails when dependencies are resolved outside DI code.

`get`/`maybeGet` on a scope and any mention of `Resolver` are allowed only in DI components and
modules (any `di/` folder), in lib/main.dart for at most one root lookup, and in the paths passed
with --allow (the DI implementation itself, e.g. --allow 'packages/core/lib/src/di/*').
Routes receive what they need typed from `RouteScope<T>`; everything else gets its dependencies
through constructors. Global locators and lookups through `context` are always reported.

Usage: check_di_access.py <repo-root> [--allow GLOB ...]
"""

import fnmatch
import re
import sys
from pathlib import Path

ALLOWED = ["lib/main.dart", "*/di/*", "*/*/di/*"]

ALWAYS_FORBIDDEN = {
    "global locator": re.compile(r"\b(ServiceLocator|GetIt\.instance|GetIt\.I\b)"),
    "lookup through context": re.compile(
        r"context\.(read|watch|select)\s*[<(]|BlocProvider\.of|RepositoryProvider\.of|Provider\.of<|"
        r"ProviderScope\.containerOf|RouteScope\.of|AppScope\.of"
    ),
}

RESOLVE = re.compile(r"\.(?:get|maybeGet)\s*[<(]|\bResolver\b")
MAIN_FILE = "lib/main.dart"
MAIN_MAX_RESOLVES = 1

SKIP_PARTS = {"build", ".dart_tool", "test", "l10n"}


def parse_args(argv: list[str]) -> tuple[Path, list[str]]:
    root = "."
    allowed = list(ALLOWED)
    i = 0
    while i < len(argv):
        if argv[i] == "--allow" and i + 1 < len(argv):
            allowed.append(argv[i + 1])
            i += 2
            continue
        root = argv[i]
        i += 1
    return Path(root).resolve(), allowed


def main() -> int:
    root, allowed = parse_args(sys.argv[1:])
    findings = []
    for path in sorted(root.rglob("*.dart")):
        rel_parts = path.relative_to(root).parts
        if SKIP_PARTS & set(rel_parts):
            continue
        rel = path.relative_to(root).as_posix()
        text = path.read_text(encoding="utf-8")
        if rel == MAIN_FILE:
            resolves = sum(1 for line in text.splitlines() if RESOLVE.search(line))
            if resolves > MAIN_MAX_RESOLVES:
                findings.append(f"{rel}: {resolves} resolve calls, at most {MAIN_MAX_RESOLVES} allowed")
        for lineno, line in enumerate(text.splitlines(), 1):
            for label, pattern in ALWAYS_FORBIDDEN.items():
                if pattern.search(line):
                    findings.append(f"{rel}:{lineno}: {label}: {line.strip()}")
            if RESOLVE.search(line) and not any(fnmatch.fnmatchcase(rel, g) for g in allowed):
                findings.append(f"{rel}:{lineno}: resolved outside DI code: {line.strip()}")
    if findings:
        print("\n".join(findings))
        return 1
    print("DI access OK.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

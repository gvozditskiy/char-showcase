#!/usr/bin/env python3
"""Fails on top-level functions, variables and constants in Dart code.

`main()` (void or Future<void>) is the only allowed top-level function; getters and record-returning functions count too; typedefs are allowed.
Generated localization files are skipped.
"""

import re
import sys
from pathlib import Path

GETTER = re.compile(r"^(?:[A-Za-z_]\w*(?:<.*>)?\??|\(.*\)\??)\s+get\s+_?[a-z]\w*\s*(?:=>|\{)")
RECORD_FUNCTION = re.compile(r"^\([^)]*\)\??\s+_?[a-z]\w*\s*(?:<[^>]*>)?\s*\(")
TOP_LEVEL = re.compile(
    r"^(?:(?:final|const|var|late)\s|"
    r"(?:(?:Future|Stream|FutureOr|List|Map|Set|Iterable)<[^>]*>|[A-Z]\w*(?:<[^>]*>)?\??|"
    r"void|bool|int|double|num|String|dynamic|Object)\s+_?[a-z]\w*\s*(?:<[^>]*>)?\s*(?:\(|=|;))"
)
ALLOWED = re.compile(r"^(?:void|Future<void>) main\(|^(?:abstract |final |sealed |base |interface )*class |^(?:extension|enum|mixin|typedef) ")
SKIP_PARTS = {"build", ".dart_tool", "l10n"}


def main() -> int:
    root = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
    findings = []
    for path in sorted(root.rglob("*.dart")):
        if SKIP_PARTS & set(path.relative_to(root).parts):
            continue
        for lineno, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            if (TOP_LEVEL.match(line) or GETTER.match(line) or RECORD_FUNCTION.match(line)) and not ALLOWED.match(line):
                findings.append(f"{path.relative_to(root).as_posix()}:{lineno}: {line.strip()}")
    if findings:
        print("Top-level code is not allowed (move it into a class):")
        print("\n".join(findings))
        return 1
    print("No top-level code.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

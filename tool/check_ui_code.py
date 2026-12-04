#!/usr/bin/env python3
"""Fails on widget-builder methods, layout/style literals and raw colors in widget code.

- A method (any name, public or private, except `build`) that returns a widget must be a widget class instead.
- Spacing, radii, sizes and durations come from design tokens (`context.appStyle`) or from a
  package's `constants/` (`<Pkg>Dimens`, named by meaning). Literals 0, 1 and fractions are allowed.
- Colors come from `context.palette`; only `Colors.transparent` is allowed outside colors.dart.
"""

import re
import sys
from pathlib import Path

BUILDER = re.compile(
    r"^\s+(?:static\s+)?(?:Widget\??|PreferredSizeWidget|List<Widget>|"
    r"\w*(?:Widget|Toolbar|Bar|Button|Page|Scaffold|View|Text|Row|Column|Padding|SizedBox|Stack|"
    r"Builder|Center|Expanded|Card|Box)\??)\s+(?!build\s*\(|Function\b)_?\w+\s*\("
)
WIDGET_FILE = re.compile(r"extends (?:StatelessWidget|StatefulWidget|State<)")
INLINE_CONST = re.compile(
    r"static const (?:(?:double|int|Duration)\s+)?_?\w+\s*=\s*(?:const\s+)?-?(?:[0-9]|Duration\()"
)
EDGE_INSETS_LITERAL = re.compile(
    r"EdgeInsets\.\w+\((?:[^)(]*[:,]\s*|\s*)-?(?:[1-9]\d*(?:\.\d+)?|0?\.\d*[1-9]\d*)\b"
)
LITERAL = re.compile(
    r"\b(?:height|width|size|radius|elevation|blurRadius|spreadRadius|fontSize|letterSpacing|"
    r"maxWidth|maxHeight|minHeight|minWidth|top|bottom|left|right|horizontal|vertical|all)\s*[:(]\s*"
    r"-?(?:[2-9]|[1-9][0-9]+)(?:\.[0-9]+)?\b"
    r"|Duration\((?:milliseconds|seconds): [0-9]|Size\.fromHeight\([0-9]|Radius\.circular\([0-9]"
)
RAW_COLOR = re.compile(r"Color\(0x|\bColors\.(?!transparent\b)\w+")
TOKEN_FILES = {"spacing.dart", "radii.dart", "durations.dart", "styles.dart", "colors.dart"}
SKIP_PARTS = {"build", ".dart_tool", "l10n", "test", "constants", "tool"}


def main() -> int:
    root = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
    findings = []
    for path in sorted(root.rglob("*.dart")):
        rel = path.relative_to(root)
        if SKIP_PARTS & set(rel.parts) or "lib" not in rel.parts:
            continue
        token_file = path.name in TOKEN_FILES
        text = path.read_text(encoding="utf-8")
        widget_file = bool(WIDGET_FILE.search(text))
        for lineno, line in enumerate(text.splitlines(), 1):
            where = f"{rel.as_posix()}:{lineno}: "
            if widget_file and INLINE_CONST.search(line):
                findings.append(where + "numeric constant inside a widget file: " + line.strip())
            if BUILDER.match(line):
                findings.append(where + "widget-builder method: " + line.strip())
            if widget_file and not token_file and (LITERAL.search(line) or EDGE_INSETS_LITERAL.search(line)):
                findings.append(where + "literal instead of a token: " + line.strip())
            if path.name != "colors.dart" and RAW_COLOR.search(line):
                findings.append(where + "raw color: " + line.strip())
    if findings:
        print("\n".join(findings))
        return 1
    print("UI code OK.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

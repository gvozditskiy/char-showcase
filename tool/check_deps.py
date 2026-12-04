#!/usr/bin/env python3
"""Check a Flutter/Dart monorepo against the flutter-app-architecture dependency rules.

Reads every pubspec.yaml under the repo, classifies packages into layers by path globs, and reports
forbidden edges, dependency cycles and declared-but-unused internal dependencies.

Usage:
  check_deps.py <repo> --report                      # print the graph and every finding, exit 0
  check_deps.py <repo> [--config arch_layers.json] [--fail-unused]
                                                     # exit 1 on violations, cycles and, with --fail-unused,
                                                     # declared internal dependencies that are never imported

Config (JSON, optional) maps layer -> list of globs relative to the repo root, e.g.
  {"layers": {"feature": ["packages/features/*"], "domain_api": ["packages/domains/*/*_api"]}}
Layers: app, feature, kit, domain_api, domain_impl, ui_kit, infra. Unmatched packages are "unknown"
and are not checked against layer rules (cycles are still reported).

Stdlib only.
"""
from __future__ import annotations

import argparse
import fnmatch
import json
import os
import re
import sys
from pathlib import Path

DEFAULT_LAYERS = {
    "app": [".", "app", "apps/*"],
    "feature": ["packages/features/*", "features/*"],
        "kit": ["packages/kits/*", "kits/*"],
    "domain_api": ["packages/domains/*/*_api", "domains/*/*_api"],
    "domain_impl": ["packages/domains/*/*_impl", "domains/*/*_impl"],
    "ui_kit": ["packages/ui_kit", "ui_kit"],
    "infra": ["packages/infra/*", "infra/*"],
}

ALLOWED = {
    "app": None,
    "feature": {"domain_api", "kit", "ui_kit", "infra"},
    "kit": {"domain_api", "ui_kit", "infra"},
    "domain_api": {"domain_api", "ui_kit", "infra"},
    "domain_impl": {"domain_api", "infra"},
    "ui_kit": {"ui_kit"},
    "infra": {"infra"},
    "unknown": None,
}

REASONS = {
    ("feature", "feature"): "features must not know each other: use exits, slots or a domain",
    ("feature", "domain_impl"): "only the app shell may see implementations",
    ("kit", "domain_impl"): "only the app shell may see implementations",
    ("domain_api", "domain_impl"): "only the app shell may see implementations",
    ("domain_impl", "domain_impl"): "implementations depend on other domains' *_api, not *_impl",
    ("kit", "feature"): "a kit is reused by features and cannot know them",
    ("ui_kit", "domain_api"): "ui_kit must not know domain models",
    ("ui_kit", "domain_impl"): "ui_kit must not know domains",
}

SKIP_DIRS = {".git", ".dart_tool", "build", "node_modules", ".symlinks", ".plugin_symlinks", ".pub-cache",
             "Pods", "ephemeral", ".fvm"}


def find_pubspecs(root: Path) -> list[Path]:
    found = []
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS and not d.startswith(".")]
        if "pubspec.yaml" in filenames:
            found.append(Path(dirpath) / "pubspec.yaml")
    return found


def parse_pubspec(path: Path) -> tuple[str | None, list[str]]:
    name = None
    deps: list[str] = []
    section = None
    for raw in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = raw.split("#", 1)[0].rstrip()
        if not line.strip():
            continue
        indent = len(line) - len(line.lstrip(" "))
        if indent == 0:
            key = line.split(":", 1)[0].strip()
            section = key
            if key == "name":
                name = line.split(":", 1)[1].strip().strip("'\"")
            continue
        if section == "dependencies":
            m = re.match(r"^ {2}([A-Za-z0-9_]+)\s*:", line)
            if m and indent == 2:
                deps.append(m.group(1))
    return name, deps


def classify(rel: str, layers: dict[str, list[str]]) -> str:
    for layer, globs in layers.items():
        for g in globs:
            if rel == g or fnmatch.fnmatchcase(rel, g):
                return layer
    return "unknown"


def imports_package(pkg_dir: Path, dep: str) -> bool:
    needle = f"package:{dep}/"
    for sub in ("lib", "bin", "test", "integration_test"):
        base = pkg_dir / sub
        if not base.is_dir():
            continue
        for dirpath, dirnames, filenames in os.walk(base):
            dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
            for f in filenames:
                if f.endswith(".dart"):
                    try:
                        if needle in (Path(dirpath) / f).read_text(encoding="utf-8", errors="replace"):
                            return True
                    except OSError:
                        pass
    return False


def find_cycles(graph: dict[str, set[str]]) -> list[list[str]]:
    index, low, on_stack, stack, comps = {}, {}, set(), [], []
    counter = [0]

    def strong(v: str) -> None:
        index[v] = low[v] = counter[0]
        counter[0] += 1
        stack.append(v)
        on_stack.add(v)
        for w in graph.get(v, ()):
            if w not in index:
                strong(w)
                low[v] = min(low[v], low[w])
            elif w in on_stack:
                low[v] = min(low[v], index[w])
        if low[v] == index[v]:
            comp = []
            while True:
                w = stack.pop()
                on_stack.discard(w)
                comp.append(w)
                if w == v:
                    break
            if len(comp) > 1:
                comps.append(sorted(comp))

    sys.setrecursionlimit(10000)
    for v in graph:
        if v not in index:
            strong(v)
    return comps


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("repo", type=Path)
    ap.add_argument("--config", type=Path)
    ap.add_argument("--fail-unused", action="store_true", help="exit 1 on declared but never imported dependencies")
    ap.add_argument("--report", action="store_true", help="print everything and exit 0")
    ap.add_argument("--no-unused", action="store_true", help="skip the declared-but-unused scan")
    ap.add_argument("--exclude", action="append", default=[],
                    help="glob of package dirs to ignore (repeatable), e.g. 'showcase/*'")
    args = ap.parse_args()

    root = args.repo.resolve()
    layers = DEFAULT_LAYERS
    if args.config:
        layers = json.loads(args.config.read_text(encoding="utf-8"))["layers"]

    packages: dict[str, dict] = {}
    duplicates: list[tuple[str, str, str]] = []
    for pubspec in find_pubspecs(root):
        rel = os.path.relpath(pubspec.parent, root).replace(os.sep, "/")
        if any(fnmatch.fnmatchcase(rel, g) or rel.startswith(g.rstrip("/*") + "/") for g in args.exclude):
            continue
        name, deps = parse_pubspec(pubspec)
        if not name or "{{" in name:
            continue
        entry = {"dir": pubspec.parent, "rel": rel, "deps": deps, "layer": classify(rel, layers)}
        if name in packages:
            kept, other = packages[name], entry
            if kept["layer"] == "unknown" and entry["layer"] != "unknown" or (
                kept["layer"] == entry["layer"] and len(entry["rel"]) < len(kept["rel"])
            ):
                kept, other = entry, kept
            packages[name] = kept
            duplicates.append((name, kept["rel"], other["rel"]))
            continue
        packages[name] = entry

    graph = {n: {d for d in p["deps"] if d in packages} for n, p in packages.items()}

    violations = []
    for src, targets in graph.items():
        src_layer = packages[src]["layer"]
        allowed = ALLOWED.get(src_layer)
        for dst in sorted(targets):
            dst_layer = packages[dst]["layer"]
            if allowed is None or dst_layer == "unknown" or dst_layer in allowed:
                continue
            reason = REASONS.get((src_layer, dst_layer), f"{src_layer} may not depend on {dst_layer}")
            violations.append((src, dst, src_layer, dst_layer, reason))

    cycles = find_cycles(graph)

    unused = []
    if (args.report or args.fail_unused) and not args.no_unused:
        for src, targets in graph.items():
            for dst in sorted(targets):
                if not imports_package(packages[src]["dir"], dst):
                    unused.append((src, dst))

    if duplicates:
        print("# Duplicate package names (kept the first path; pass --exclude for copies)")
        for name, kept, other in duplicates:
            print(f"- {name}: {kept} (kept), {other}")
        print()

    if args.report:
        by_layer: dict[str, list[str]] = {}
        for n, p in packages.items():
            by_layer.setdefault(p["layer"], []).append(n)
        print("# Packages by layer")
        for layer in list(ALLOWED):
            names = sorted(by_layer.get(layer, []))
            if names:
                print(f"- {layer} ({len(names)}): {', '.join(names)}")
        print("\n# Internal dependencies")
        for src in sorted(graph):
            if graph[src]:
                print(f"- {src} [{packages[src]['layer']}] -> {', '.join(sorted(graph[src]))}")

    if unused:
        print("\n# Declared but never imported")
        for src, dst in unused:
            print(f"- {src} -> {dst}")
    if violations:
        print("\n# Layer violations")
        for src, dst, sl, dl, reason in violations:
            print(f"- {src} [{sl}] -> {dst} [{dl}]: {reason}")
    if cycles:
        print("\n# Dependency cycles")
        for c in cycles:
            print(f"- {' <-> '.join(c)}")
    if not violations and not cycles and not unused:
        print("No layer violations or cycles.")

    if args.report:
        return 0
    return 1 if violations or cycles or (args.fail_unused and unused) else 0


if __name__ == "__main__":
    sys.exit(main())

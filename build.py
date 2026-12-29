#!/usr/bin/env python3
"""Whitepaper Studio — turn a client's Markdown into a print-ready PDF.

Usage:
    python3 build.py examples/protocol            # -> examples/protocol/output.pdf
    python3 build.py path/to/project -o out.pdf

A project folder contains:
    content.md    Markdown with YAML front matter (title, subtitle, author, abstract, ...)
    figures.typ   (optional) project-specific diagrams, callable from Markdown via
                  ```{=typst}\n#fig-name()\n``` blocks
    theme.typ     (optional) `#let theme = (...)` to re-brand colours
"""
import argparse
import json
import pathlib
import re
import subprocess
import sys

import yaml

ROOT = pathlib.Path(__file__).resolve().parent
TYPST = str(ROOT / "bin" / "typst") if (ROOT / "bin" / "typst").exists() else "typst"
FONTS = ROOT / "fonts" / "use"


def split_front_matter(md: str):
    m = re.match(r"^---\n(.*?)\n---\n(.*)$", md, re.S)
    if not m:
        sys.exit("content.md must start with a YAML front matter block (--- ... ---)")
    return yaml.safe_load(m.group(1)) or {}, m.group(2)


def special_headings(md: str):
    """Find headings tagged {.unnumbered} / {.references} in the Markdown."""
    out = []
    for m in re.finditer(r"^(#{1,6})\s+(.+?)\s*\{([^}]*)\}\s*$", md, re.M):
        classes = set(re.findall(r"\.([\w-]+)", m.group(3)))
        out.append((len(m.group(1)), m.group(2).strip(), classes))
    return out


def md_to_typst(body_md: str) -> str:
    res = subprocess.run(
        ["pandoc", "-f", "markdown", "-t", "typst", "--wrap=none"],
        input=body_md, capture_output=True, text=True,
    )
    if res.returncode != 0:
        sys.exit(res.stderr)
    typ = res.stdout
    for level, title, classes in special_headings(body_md):
        marker = "=" * level + " " + title
        pattern = re.compile(r"^" + re.escape(marker) + r"\n(<[^>]+>)?", re.M)
        if not pattern.search(typ):
            continue
        if "references" in classes:
            # Wrap everything from this heading to the next same-level heading.
            start = pattern.search(typ)
            nxt = re.compile(r"^={1," + str(level) + r"} ", re.M).search(typ, start.end())
            end = nxt.start() if nxt else len(typ)
            section = typ[start.end():end]
            typ = (typ[:start.start()]
                   + f"#heading(level: {level}, numbering: none)[{title}]\n#references[\n{section}\n]\n"
                   + typ[end:])
        elif "unnumbered" in classes:
            typ = pattern.sub(f"#heading(level: {level}, numbering: none)[{title}]\n", typ, count=1)
    return typ


def build(project: pathlib.Path, out: pathlib.Path):
    meta, body_md = split_front_matter((project / "content.md").read_text(encoding="utf-8"))
    body = md_to_typst(body_md)

    build_dir = project / "_build"
    build_dir.mkdir(exist_ok=True)
    (build_dir / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")

    rel = "/" + project.relative_to(ROOT).as_posix()
    lines = ['#import "/template/core.typ": *']
    if (project / "theme.typ").exists():
        lines.append(f'#import "{rel}/theme.typ": theme')
    else:
        lines.append("#let theme = default-theme")
    if (project / "figures.typ").exists():
        lines.append(f'#import "{rel}/figures.typ": *')
    lines.append('#show: whitepaper.with(meta: json("meta.json"), theme: theme)')
    lines.append("")
    lines.append(body)
    main = build_dir / "main.typ"
    main.write_text("\n".join(lines), encoding="utf-8")

    cmd = [TYPST, "compile", "--root", str(ROOT)]
    if FONTS.exists():
        cmd += ["--font-path", str(FONTS), "--ignore-system-fonts"]
    cmd += [str(main), str(out)]
    res = subprocess.run(cmd, capture_output=True, text=True)
    sys.stderr.write(res.stderr)
    if res.returncode != 0:
        sys.exit("typst compile failed")
    print(f"OK → {out}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("project", type=pathlib.Path)
    ap.add_argument("-o", "--out", type=pathlib.Path)
    a = ap.parse_args()
    project = a.project.resolve()
    build(project, (a.out or project / "output.pdf").resolve())

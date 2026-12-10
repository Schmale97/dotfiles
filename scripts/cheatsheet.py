#!/usr/bin/env python3
"""Generate a Markdown cheat sheet from this repo's configs.

Run at build time by modules/home/cheatsheet.nix, which passes the shell
aliases and custom commands as JSON (taken from the Nix config itself), plus
the Neovim, AeroSpace and Rex config files. Key mappings only appear if they
have a description, so give new ones a `desc`.
"""

import argparse
import json
import re
import tomllib

KEY_NAMES = {
    "<leader>": "Space ",
    "<cr>": "Enter",
    "<esc>": "Esc",
    "<tab>": "Tab",
}


def pretty_key(key: str) -> str:
    out = key
    for raw, nice in KEY_NAMES.items():
        out = re.sub(re.escape(raw), nice, out, flags=re.I)
    out = re.sub(r"<C-(\w)>", r"Ctrl+\1", out)
    out = re.sub(r"<M-(\w)>", r"Alt+\1", out)
    # Space then letters reads best spaced out: "Space f f"
    m = re.match(r"Space (\S+)$", out)
    if m:
        out = "Space " + " ".join(m.group(1))
    return out.strip()


def table(headers, rows):
    lines = ["| " + " | ".join(headers) + " |", "|" + "---|" * len(headers)]
    for row in rows:
        cells = [str(c).replace("|", "\\|").replace("\n", " ") for c in row]
        lines.append("| " + " | ".join(cells) + " |")
    return "\n".join(lines)


def code(s: str) -> str:
    return "`" + s.replace("`", "'") + "`"


def neovim_maps(path: str):
    """Mappings with a desc, grouped by the plugin spec they appear in."""
    group = "General"
    rows = []
    plugin = re.compile(r'^\s*"([\w.-]+/[\w.-]+)"')
    map_call = re.compile(r'map\("(\w+)",\s*"([^"]+)",.*?desc\s*=\s*"([^"]+)"')
    key_spec = re.compile(r'\{\s*"([^"]+)",\s*"[^"]*",\s*desc\s*=\s*"([^"]+)"\s*\}')
    for line in open(path, encoding="utf-8"):
        if line.strip().startswith("--"):
            continue
        if m := plugin.match(line):
            group = m.group(1).split("/")[1].removesuffix(".nvim").removesuffix(".lua")
        for m in map_call.finditer(line):
            rows.append((group, pretty_key(m.group(2)), m.group(3)))
        for m in key_spec.finditer(line):
            rows.append((group, pretty_key(m.group(1)), m.group(2)))
    return rows


def aerospace_maps(path: str):
    with open(path, "rb") as f:
        cfg = tomllib.load(f)
    out = {}
    for mode, body in cfg.get("mode", {}).items():
        rows = []
        for key, action in body.get("binding", {}).items():
            if isinstance(action, list):
                action = " → ".join(action)
            rows.append((key, action))
        out[mode] = collapse_numbered(rows)
    return out


def collapse_numbered(rows):
    """Turn ctrl-alt-1 → workspace 1 ... ctrl-alt-9 → workspace 9 into one row."""
    out, i = [], 0
    num = re.compile(r"^(.*?)(\d)$")
    while i < len(rows):
        k, v = rows[i]
        mk, mv = num.match(k), num.match(v)
        j = i
        if mk and mv:
            while j + 1 < len(rows):
                nk, nv = num.match(rows[j + 1][0]), num.match(rows[j + 1][1])
                if not (nk and nv and nk.group(1) == mk.group(1) and nv.group(1) == mv.group(1)):
                    break
                j += 1
        if j > i:
            first, last = mk.group(2), num.match(rows[j][0]).group(2)
            out.append((f"{mk.group(1)}{first}…{last}", f"{mv.group(1)}N"))
        else:
            out.append((k, v))
        i = j + 1
    return out


def rex_maps(path: str):
    bind = re.compile(r'^\s*rex\.bind\("([^"]+)",\s*"([^"]+)"(?:,\s*(\{.*\}))?')
    rows = []
    for line in open(path, encoding="utf-8"):
        if m := bind.match(line):
            args = m.group(3) or ""
            rows.append((m.group(1), m.group(2) + (" " + args if args else "")))
    return rows


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--data", required=True)
    p.add_argument("--nvim", required=True)
    p.add_argument("--aerospace", required=True)
    p.add_argument("--rex", required=True)
    a = p.parse_args()
    data = json.load(open(a.data, encoding="utf-8"))

    parts = [
        "# Setup cheat sheet",
        "",
        "> [!info] Generated from the dotfiles repo on every `rebuild` (on "
        f"{data['host']}). Edits here are overwritten: keep your own notes in a "
        "separate note and link to [[Setup cheat sheet]].",
        "",
        "## Looking things up live",
        "",
        table(
            ["Where", "How"],
            [
                ("Neovim", "Press Space and wait: which-key lists what comes next. `:FzfLua keymaps` searches every mapping"),
                ("lazygit", "`?` shows the keys for the current panel"),
                ("Shell", "Type a command and press Tab for options with descriptions"),
                ("This setup", "`~/.dotfiles/README.md`"),
            ],
        ),
        "",
        "## Commands",
        "",
        table(["Command", "What it does"], [(code(c["name"]), c["desc"]) for c in data["commands"]]),
        "",
        "## Shell keys",
        "",
        table(["Keys", "What it does"], [(k, v) for k, v in data["shellKeys"]]),
        "",
        "## Aliases",
        "",
        table(
            ["Alias", "Runs"],
            [(code(k), code(v if len(v) < 70 else v[:67] + "...")) for k, v in sorted(data["aliases"].items())],
        ),
        "",
        "## Neovim",
        "",
        "Leader is **Space**. Built in: `gd` definition, `grr` references, `grn` rename, "
        "`gra` code action, `K` docs, `[d` / `]d` previous/next problem.",
        "",
        table(["Area", "Keys", "What it does"], neovim_maps(a.nvim)),
        "",
        "## AeroSpace (windows)",
        "",
    ]
    for mode, rows in aerospace_maps(a.aerospace).items():
        title = "Main" if mode == "main" else f"{mode.capitalize()} mode"
        parts += [f"### {title}", "", table(["Keys", "Action"], rows), ""]
    parts += ["## Rex", "", table(["Keys", "Action"], rex_maps(a.rex) or [("(none yet)", "")]), ""]
    parts += [
        "## lazygit",
        "",
        table(["Keys", "What it does"], [(k, v) for k, v in data["lazygit"]]),
        "",
    ]
    print("\n".join(parts))


if __name__ == "__main__":
    main()

"""Compile Gridfall sources into one standalone Bash script. Standard library only."""
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TARGET = ROOT / "gridfall-2.0.sh"
# Keep the four original number keys stable when a new catalogue is added.
BASE = ("de", "en", "th", "mk")
LANGS = BASE + tuple(sorted({p.stem for p in (ROOT / "locales").glob("*.json")} - set(BASE)))


def unique(items):
    data = dict(items)
    if len(data) != len(items):
        raise ValueError("Duplicate translation key")
    return data


def hints(value):
    return re.findall(r"\[[^]]+\]", value)


def catalogue():
    tables = [json.loads((ROOT / "locales" / (code + ".json")).read_text("utf-8"),
                         object_pairs_hook=unique) for code in LANGS]
    keys = list(tables[0])
    for code, table in zip(LANGS, tables):
        if set(table) != set(keys):
            raise ValueError(f"{code}: incorrect keys {set(table) ^ set(keys)}")
        for key, value in table.items():
            if (not re.fullmatch(r"[a-zA-Z0-9_]+", key) or not isinstance(value, str)
                    or not value.strip() or re.search(r"[\x00-\x1f\x7f-\x9f|~@\\]", value)):
                raise ValueError(f"{code}: invalid entry {key}")
            if hints(value) != hints(tables[0][key]):
                raise ValueError(f"{code}: key hints differ in {key}")
    return "\n".join("\t".join(["Z", key] + [t[key] for t in tables]) for key in keys)


def expand(name):
    if name == "languages":
        if len(LANGS) > 9 or any(not re.fullmatch("[a-z]{2}", s) for s in LANGS):
            raise ValueError("Use up to nine two-letter language codes")
        columns = " ".join(str(i + 3) for i in range(len(LANGS)))
        return (f"declare -a tongues=({' '.join(LANGS)}) columns=({columns})\n"
                f"codes='{'|'.join(LANGS)}'")
    if name == "catalog":
        return catalogue()
    source = (ROOT / "src" / name).read_text("utf-8").rstrip()
    return re.sub(r"^@@([a-z.]+)@@$", lambda m: expand(m[1]), source, flags=re.M)


if __name__ == "__main__":
    script = expand("entry.sh") + "\n"
    subprocess.run(["bash", "-n"], input=script.encode(), check=True)
    if "--check" in sys.argv:
        if TARGET.read_bytes() != script.encode():
            sys.exit("Rebuild gridfall-2.0.sh with make")
    else:
        TARGET.write_bytes(script.encode())
        TARGET.chmod(0o755)

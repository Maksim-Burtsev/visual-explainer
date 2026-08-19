#!/usr/bin/env bash
# Render every ```mermaid block in the repo's Markdown; fail on any syntax error.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

printf '{"args":["--no-sandbox"]}\n' > "$WORK_DIR/puppeteer.json"

python3 - "$REPO_ROOT" "$WORK_DIR" <<'PY'
import pathlib
import re
import sys

repo, work = (pathlib.Path(p) for p in sys.argv[1:3])
block_pattern = re.compile(r"```mermaid\n(.*?)```", re.S)
count = 0

for markdown in sorted(repo.rglob("*.md")):
    if ".git" in markdown.parts:
        continue
    for index, block in enumerate(block_pattern.findall(markdown.read_text()), start=1):
        count += 1
        slug = markdown.relative_to(repo).as_posix().replace("/", "_")
        (work / f"{count:03d}-{slug}-{index}.mmd").write_text(block)
PY

shopt -s nullglob
diagrams=("$WORK_DIR"/*.mmd)
if [[ ${#diagrams[@]} -eq 0 ]]; then
  printf 'No mermaid blocks found.\n'
  exit 0
fi

for diagram in "${diagrams[@]}"; do
  printf 'Checking %s\n' "$(basename "$diagram")"
  npx -y @mermaid-js/mermaid-cli@11 \
    --puppeteerConfigFile "$WORK_DIR/puppeteer.json" \
    --input "$diagram" \
    --output "$diagram.svg" >/dev/null
done

printf 'All %s mermaid blocks rendered.\n' "${#diagrams[@]}"

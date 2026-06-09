#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

if ! command -v pandoc >/dev/null 2>&1; then
  echo "SKIP: pandoc is not available; manual PDF validation is pending." >&2
  exit 2
fi

if ! command -v xelatex >/dev/null 2>&1; then
  echo "SKIP: xelatex is not available; manual PDF validation is pending." >&2
  exit 2
fi

(
  cd "$REPO_ROOT"
  pandoc \
    "$SCRIPT_DIR/article.md" \
    --from markdown+task_lists \
    --metadata-file "$REPO_ROOT/template/branding/default/brand.default.yml" \
    --lua-filter "$REPO_ROOT/utilities/journal-builder/filters/zg-breakable-inline-paths.lua" \
    --pdf-engine=xelatex \
    --template "$REPO_ROOT/template/ZGtemplate_pandoc.tex" \
    --highlight-style=tango \
    --output "$WORK_DIR/pandoc-compatibility-smoke.pdf" \
    2>&1 | tee "$WORK_DIR/build.log"
)

for forbidden in \
  "Environment Shaded undefined" \
  "No counter 'none' defined" \
  "Undefined control sequence" \
  "\\boxtimes" \
  "Overfull \\hbox"; do
  if grep -Fq "$forbidden" "$WORK_DIR/build.log"; then
    echo "FAIL: forbidden failure symptom found in build log: $forbidden" >&2
    exit 1
  fi
done

if [ ! -s "$WORK_DIR/pandoc-compatibility-smoke.pdf" ]; then
  echo "FAIL: PDF output was not produced." >&2
  exit 1
fi

echo "PASS: Pandoc compatibility smoke PDF produced at $WORK_DIR/pandoc-compatibility-smoke.pdf during validation."

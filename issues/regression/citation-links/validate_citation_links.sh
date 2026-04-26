#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
TEMPLATE_PATH="$REPO_ROOT/template/ZGtemplate_pandoc.tex"
BUILDER_PATH="$REPO_ROOT/utilities/journal-builder/builder.ps1"

require_command() {
  local cmd="$1"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Missing required command: $cmd" >&2
    exit 1
  fi
}

assert_contains() {
  local file_path="$1"
  local expected="$2"
  if ! grep -Fq "$expected" "$file_path"; then
    echo "Expected fragment not found in $file_path: $expected" >&2
    exit 1
  fi
}

assert_not_contains() {
  local file_path="$1"
  local forbidden="$2"
  if grep -Fq "$forbidden" "$file_path"; then
    echo "Forbidden fragment found in $file_path: $forbidden" >&2
    exit 1
  fi
}

run_builder_case() {
  local input_file="$1"
  local output_basename="$2"
  pwsh "$BUILDER_PATH" \
    -InputMd "$input_file" \
    -IssueDir "$SCRIPT_DIR" \
    -TemplateRoot "$REPO_ROOT" \
    -OutputName "$output_basename"
}

require_command pandoc

GLOBAL_OUTPUT="$SCRIPT_DIR/global.tex"
GLOBAL_FALSE_OUTPUT="$SCRIPT_DIR/global-link-false.tex"
GLOBAL_NO_CITATIONS_OUTPUT="$SCRIPT_DIR/global-no-citations.tex"
SECTIONED_OUTPUT_BASENAME="sectioned-output"
SECTIONED_OUTPUT="$SCRIPT_DIR/${SECTIONED_OUTPUT_BASENAME}.tex"
SECTIONED_FALSE_OUTPUT_BASENAME="sectioned-link-false-output"
SECTIONED_FALSE_OUTPUT="$SCRIPT_DIR/${SECTIONED_FALSE_OUTPUT_BASENAME}.tex"

pandoc -s -f markdown -t latex --citeproc --template="$TEMPLATE_PATH" "$SCRIPT_DIR/global.md" -o "$GLOBAL_OUTPUT"
assert_contains "$GLOBAL_OUTPUT" "\\hyperlink{ref-alpha2020}"
assert_contains "$GLOBAL_OUTPUT" "\\hyperlink{ref-beta2021}"
assert_contains "$GLOBAL_OUTPUT" "\\hypertarget{ref-alpha2020}{}"
assert_contains "$GLOBAL_OUTPUT" "\\hypertarget{ref-beta2021}{}"

echo "Validated global bibliography hyperlinks."

pandoc -s -f markdown -t latex --citeproc --template="$TEMPLATE_PATH" "$SCRIPT_DIR/global-link-false.md" -o "$GLOBAL_FALSE_OUTPUT"
assert_not_contains "$GLOBAL_FALSE_OUTPUT" "\\hyperlink{ref-alpha2020}"
assert_not_contains "$GLOBAL_FALSE_OUTPUT" "\\hyperlink{ref-beta2021}"

echo "Validated link-citations=false compatibility."

pandoc -s -f markdown -t latex --citeproc --template="$TEMPLATE_PATH" "$SCRIPT_DIR/global-no-citations.md" -o "$GLOBAL_NO_CITATIONS_OUTPUT"
assert_contains "$GLOBAL_NO_CITATIONS_OUTPUT" "This fixture does not contain inline citation keys."

echo "Validated no-citations compatibility."

require_command pwsh
require_command xelatex
require_command pandoc-crossref

run_builder_case "sectioned.md" "$SECTIONED_OUTPUT_BASENAME"

assert_contains "$SECTIONED_OUTPUT" "\\hyperlink{ref-alpha2020}"
assert_contains "$SECTIONED_OUTPUT" "\\hyperlink{ref-beta2021}"
assert_contains "$SECTIONED_OUTPUT" "\\hypertarget{ref-alpha2020}{}"
assert_contains "$SECTIONED_OUTPUT" "\\hypertarget{ref-beta2021}{}"
assert_not_contains "$SECTIONED_OUTPUT" "\\label{refs}"

echo "Validated sectioned bibliography hyperlinks and item-level anchors."

run_builder_case "sectioned-link-false.md" "$SECTIONED_FALSE_OUTPUT_BASENAME"

assert_not_contains "$SECTIONED_FALSE_OUTPUT" "\\hyperlink{ref-alpha2020}"
assert_not_contains "$SECTIONED_FALSE_OUTPUT" "\\hyperlink{ref-beta2021}"
assert_contains "$SECTIONED_FALSE_OUTPUT" "\\begin{CSLReferences}"
assert_contains "$SECTIONED_FALSE_OUTPUT" "\\hypertarget{ref-alpha2020}{}"
assert_contains "$SECTIONED_FALSE_OUTPUT" "\\hypertarget{ref-beta2021}{}"

echo "Validated sectioned link-citations=false compatibility and bibliography anchors."

echo "All citation link regression fixtures passed."

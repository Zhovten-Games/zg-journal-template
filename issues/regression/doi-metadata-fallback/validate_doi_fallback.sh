#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_PATH="$SCRIPT_DIR/../../../template/ZGtemplate_pandoc.tex"
CORE_CLASS_PATH="$SCRIPT_DIR/../../../ZGCoreArticle_2026.cls"
BRAND_LAYER_PATH="$SCRIPT_DIR/../../../ZGBrandLayer.sty"

assert_contains() {
  local file_path="$1"
  local expected="$2"
  if ! grep -Fq "$expected" "$file_path"; then
    echo "Expected line fragment not found in $file_path: $expected" >&2
    return 1
  fi
}

assert_not_contains() {
  local file_path="$1"
  local forbidden="$2"
  if grep -Fq "$forbidden" "$file_path"; then
    echo "Forbidden line fragment found in $file_path: $forbidden" >&2
    return 1
  fi
}

validate_class_layer_contract() {
  echo "Validating class-layer DOI contract..."

  assert_contains "$CORE_CLASS_PATH" "\\ifdefempty{\\zgarticledoilabel}{}{DOI: \\href{\\zgarticledoiurl}{\\nolinkurl{\\zgarticledoilabel}}}"
  assert_not_contains "$CORE_CLASS_PATH" "DOI: \\href{https://www.doi.org/\\DOI}{\\DOI}"

  assert_contains "$BRAND_LAYER_PATH" "\\renewcommand{\\zgarticledoi}{#1}"
  assert_contains "$BRAND_LAYER_PATH" "\\newcommand{\\zgarticledoiurl}{}"
  assert_contains "$BRAND_LAYER_PATH" "\\newcommand{\\zgarticledoilabel}{}"
  assert_contains "$BRAND_LAYER_PATH" "\\IfBeginWith{#1}{https://doi.org/}"
  assert_contains "$BRAND_LAYER_PATH" "\\DOI{#1}% Backward compatibility with legacy class behavior."

  echo "Class-layer DOI contract is valid."
}

run_case() {
  local input_file="$1"
  local expected_doi="$2"
  local output_file="$SCRIPT_DIR/${input_file%.md}.tex"

  pandoc -s -f markdown -t latex "$SCRIPT_DIR/$input_file" --template="$TEMPLATE_PATH" -o "$output_file"

  local doi_line_count
  doi_line_count="$(grep -c '^\\zgdoi{' "$output_file")"
  if [[ "$doi_line_count" -ne 1 ]]; then
    echo "Expected exactly one \\zgdoi{...} call in $output_file, found $doi_line_count" >&2
    return 1
  fi

  if ! grep -Fq "\\zgdoi{$expected_doi}" "$output_file"; then
    echo "Expected DOI '$expected_doi' not found in $output_file" >&2
    return 1
  fi

  echo "Validated $input_file -> $expected_doi"
}

run_empty_case() {
  local input_file="$1"
  local output_file="$SCRIPT_DIR/${input_file%.md}.tex"

  pandoc -s -f markdown -t latex "$SCRIPT_DIR/$input_file" --template="$TEMPLATE_PATH" -o "$output_file"

  local doi_line_count
  doi_line_count="$(grep -c '^\\zgdoi{' "$output_file")"
  if [[ "$doi_line_count" -ne 1 ]]; then
    echo "Expected exactly one \\zgdoi{...} call in $output_file, found $doi_line_count" >&2
    return 1
  fi

  if ! grep -Fq "\\zgdoi{}" "$output_file"; then
    echo "Expected empty DOI call \\zgdoi{} in $output_file" >&2
    return 1
  fi

  if grep -Eq '^\\zgdoi\{[^}]' "$output_file"; then
    echo "Expected no non-empty DOI substitution in $output_file" >&2
    return 1
  fi

  echo "Validated $input_file -> empty DOI"
}

validate_class_layer_contract

run_case "only-zg-doi.md" "10.1000/zg-fixture"
run_case "only-doi.md" "10.1000/doi-fixture"
run_case "only-DOI.md" "10.1000/DOI-fixture"
run_case "all-three-keys.md" "10.1000/zg-priority"
run_case "doi-and-DOI.md" "10.1000/doi-priority"
run_empty_case "no-doi.md"

echo "All DOI fallback fixtures passed."

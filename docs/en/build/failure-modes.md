# Failure Modes and Diagnostics

This document describes typical build failures and a recommended triage order.

## 1) Input-data failures

### Symptoms

- Build stops before TeX generation.
- Logs show missing required metadata fields or invalid paths.

### Actions

1. Verify required metadata against the contract.
2. Confirm that all input/resource paths exist.
3. Re-run with a minimal reproducible sample.

## 2) Template-layer failures

### Symptoms

- Pandoc produces TeX with invalid macros/variables.
- Compilation fails at an early LaTeX stage.

### Actions

1. Verify expected metadata keys and data types.
2. Verify that the correct template-layer combination is selected.
3. Isolate the issue to one template by disabling optional extensions.

## 3) Bibliography failures

### Symptoms

- Broken links, missing entries, or malformed bibliography sections in PDF.
- Failures reproducible only in sectioned mode.

### Actions

1. Confirm selected bibliography mode matches the expected scenario.
2. Validate `.bib` integrity and citation keys.
3. Run regression scenarios for links and DOI fallback.

## 4) Non-deterministic output between runs

### Symptoms

- Two runs on identical input produce differences in links/numbering.

### Actions

1. Pin exact tool versions (Pandoc/TeX and dependencies).
2. Remove intermediate artifacts and rebuild.
3. Compare logs per stage: TeX generation, bibliography processing, final LaTeX passes.

## 5) Recommended triage order

1. Validate inputs and metadata.
2. Validate template layer and TeX generation.
3. Validate selected bibliography mode.
4. Only then investigate rare engine-level edge cases.

This order usually minimizes diagnosis time and reduces false fixes.

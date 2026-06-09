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

## 6) Pandoc compatibility failures

These failures are owned by the Pandoc template compatibility layer in `template/ZGtemplate_pandoc.tex`. They should not require downstream article metadata, article-local LaTeX snippets, or project-specific workarounds for ordinary Pandoc output.

### Fenced and highlighted code blocks

Pandoc may emit `Shaded`, `Highlighting`, and token macros such as `NormalTok`, `KeywordTok`, and related syntax-highlighting commands when fenced Markdown code blocks are converted with highlighting enabled.

Template support: the Pandoc template includes `$highlighting-macros$` inside its Pandoc compatibility section.

Failure symptom: `Environment Shaded undefined`.

Ownership: template layer, not downstream article metadata.

### Captionless longtables

Pandoc may emit `\def\LTcaptype{none}` for captionless Markdown tables that become `longtable` blocks. Some `caption`/`longtable` combinations still look for a counter named `none`.

Template support: the Pandoc template defines a safe dummy `none` counter for captionless longtables.

Failure symptom: `No counter 'none' defined`.

Ownership: Pandoc template compatibility layer.

### GitHub-style task lists

Pandoc may emit `\boxtimes` and `\square` for checked and unchecked Markdown task-list items.

Template support: the Pandoc template loads `amssymb` in the Pandoc task-list compatibility block.

Failure symptom: `Undefined control sequence \boxtimes`.

Ownership: Pandoc template compatibility layer.

### Missing required abstract

Article metadata must contain a non-empty `zg_abstract` or compatibility `abstract` value.

Failure symptom: build stops during preflight with `Missing required metadata field: abstract`.

Ownership: builder metadata validation. Do not investigate XeLaTeX or `tcolorbox` first.

### Long path-like inline code

Long repository paths may overflow the text width when emitted as ordinary monospaced inline code.

Template support: the builder requires `utilities/journal-builder/filters/zg-breakable-inline-paths.lua`, which transforms path-like inline code into breakable LaTeX path rendering.

Failure symptom: `Overfull \hbox` warnings and repository paths extending beyond the right margin.

Diagnostics:

1. Confirm that the builder log reports the inline-path Lua filter.
2. Confirm that generated TeX contains breakable path rendering for the affected inline fragment.
3. Confirm that ordinary inline code remains unchanged.

Ownership: builder filter wiring + Pandoc compatibility layer.

### Long fenced-code lines

Fenced code blocks may contain lines wider than the available text width.

Template support: long verbatim lines are wrapped while remaining selectable text in the PDF.

Failure symptom: code text extends beyond the shaded code-block background or beyond the page margin.

Ownership: Pandoc template compatibility layer.

### Code blocks and blockquotes

Fenced code blocks and Markdown blockquotes intentionally use different brand-level styles.

Expected behavior:

- code blocks use monospaced text, a neutral background, and a brand-colored left rule;
- blockquotes use serif italic text, a lighter background, and a subdued neutral left rule.

Ownership: brand layer. Do not solve visual differences through article-local `header-includes`.

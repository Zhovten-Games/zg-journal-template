# Build Flow

The canonical build flow is described below.

## 1) Inputs

- Main Markdown source of the article.
- Metadata file/block (YAML), including journal keys, author fields, DOI, and bibliography settings.
- Template set (`core`, journal wrapper, brand layer, pandoc template).
- Bibliography sources (for example `.bib`) and citation-related options.

## 2) Preprocessing

1. Required metadata is validated.
2. Paths and working directories are normalized.
3. Builder-layer vs TeX-layer contract invariants are checked.

Result: a prepared build context suitable for deterministic execution.

## 3) Intermediate TeX generation

1. Builder prepares the Pandoc command.
2. Selected templates and filters are applied.
3. A `.tex` file is generated with metadata already resolved.

Result: intermediate TeX reflecting the document structure and selected modes.

## 4) PDF compilation

1. The LaTeX chain runs (one or multiple passes depending on references/toc/citations).
2. Bibliography helper processing may run between passes when required.
3. Extra passes stabilize links, numbering, and cross-references.

Result: final PDF and accompanying logs.

## 5) Post-processing

- Validate bibliography links and section integrity.
- Validate metadata fallbacks (for example DOI) where auto-fill is expected.
- Clean up or preserve intermediate artifacts according to run mode.

## 6) Quality checkpoints

- Build completes without critical TeX errors.
- No broken bibliography links in final PDF.
- Metadata contracts remain satisfied.
- Repeated runs on the same toolchain produce reproducible output.

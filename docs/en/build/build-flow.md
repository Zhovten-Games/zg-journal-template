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

## 4) Pandoc → LaTeX compatibility stage

Ordinary Markdown is converted by Pandoc into LaTeX through `template/ZGtemplate_pandoc.tex`. This Pandoc template layer is where ordinary Pandoc-generated LaTeX compatibility is applied before XeLaTeX compilation.

The Pandoc compatibility contour owns:

- fenced and highlighted code blocks through `$highlighting-macros$`;
- controlled wrapping of long fenced-code lines while preserving selectable PDF text;
- path-like inline code through the required `utilities/journal-builder/filters/zg-breakable-inline-paths.lua` AST filter and breakable LaTeX path rendering;
- captionless longtables through a dummy `none` counter for Pandoc output such as `\def\LTcaptype{none}`;
- GitHub-style task lists through `amssymb` support for `\boxtimes` and `\square`;
- image scaling helpers and citation/CSL helper definitions;
- brand-level visual differentiation between fenced code blocks and Markdown blockquotes.

The builder owns filter selection and fail-fast validation. The Pandoc template owns LaTeX compatibility primitives. The brand layer owns visual semantics for code blocks and blockquotes.

Downstream articles should not need ad-hoc `header-includes` for ordinary Pandoc output. Diagnostics for these cases belong in `failure-modes.md`; responsibility boundaries are described in `../templates/layers.md`; source-organization rules are described in `../development/source-style.md`.

## 5) PDF compilation

1. The LaTeX chain runs (one or multiple passes depending on references/toc/citations).
2. Bibliography helper processing may run between passes when required.
3. Extra passes stabilize links, numbering, and cross-references.

Result: final PDF and accompanying logs.

## 6) Post-processing

- Validate bibliography links and section integrity.
- Validate metadata fallbacks (for example DOI) where auto-fill is expected.
- Clean up or preserve intermediate artifacts according to run mode.

## 7) Quality checkpoints

- Build completes without critical TeX errors.
- No broken bibliography links in final PDF.
- Metadata contracts remain satisfied.
- Repeated runs on the same toolchain produce reproducible output.

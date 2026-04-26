# Architecture overview

## Purpose

The pipeline builds academically oriented articles from Markdown to PDF with predictable typography and controlled metadata.

The system is designed to keep builds reproducible and formalized enough to:

- produce repeatable output across machines;
- keep layout, branding, and orchestration concerns separated;
- support advanced bibliography scenarios (including sectioned bibliography) without manual edits of final TeX.

## Scope

The system is intended for:

- journal-article style materials;
- inputs as Markdown + YAML front matter + bibliography sources (`.bib`/`.json` CSL);
- builds via `pandoc`, `pandoc-crossref`, `xelatex`.

The system is **not** intended for:

- arbitrary DTP workflows for unrelated page grids;
- automatic normalization of any "dirty" bibliography source without contracts;
- WYSIWYG editing.

## High-level layout

1. **Builder layer** (`utilities/journal-builder/builder.ps1`):
   - validations and preflight;
   - metadata reading;
   - Pandoc/XeLaTeX execution;
   - sectioned bibliography post-processing.
2. **Template layer** (`template/ZGtemplate_pandoc.tex`):
   - metadata -> LaTeX command mapping;
   - citeproc/CSL integration;
   - Unicode fallback rules.
3. **Class/style layer** (`ZGCoreArticle_2026.cls`, `ZGJournalArticle_2026.cls`, `ZGBrandLayer.sty`):
   - typographic core;
   - journal wrapper;
   - brand and metadata-alias layer.

See also: `layers-and-boundaries.md`.

## Overall build flow

1. Tool and input-path preflight.
2. Metadata parsing/validation.
3. Brand config and asset path preparation.
4. Pandoc pass for TeX generation.
5. Optional sectioned bibliography processing and global-block replacement.
6. XeLaTeX x2.
7. Temporary artifact cleanup.

Details: `../build/build-flow.md`.

## Technologies and required dependencies

- `pandoc` — Markdown -> LaTeX conversion and citeproc.
- `pandoc-crossref` — cross-reference/numbering support.
- `xelatex` — final PDF compilation.
- CSL (`template/zg_nocontextualvolume_rev2026.csl`) — citation formatting rules.
- PowerShell builder script — pipeline orchestration.

Version details: `../operations/software-versions.md`.

## Why explicit version pinning matters

The system is sensitive to:

- Pandoc citeproc `CSLReferences` output structure;
- `xelatex` + `fontspec` + local font runtime behavior;
- crossref/citeproc formatting details across Pandoc versions.

Uncontrolled upgrades may break post-processing contracts and typographic invariants.

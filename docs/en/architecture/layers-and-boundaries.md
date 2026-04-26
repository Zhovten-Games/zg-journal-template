# Layers and responsibility boundaries

## 1. Builder layer

File: `utilities/journal-builder/builder.ps1`.

Responsibilities:

- build-step orchestration;
- input/metadata validation;
- template/brand config selection;
- external command execution;
- sectioned bibliography post-processing;
- logging and exit-code control.

The builder layer **must not** take over low-level document typography.

## 2. Template layer

File: `template/ZGtemplate_pandoc.tex`.

Responsibilities:

- mapping YAML metadata to TeX command calls;
- handling optional metadata branches (`zg_*` keys);
- supporting citeproc containers (`CSLReferences`) in final TeX;
- including Unicode fallback templates.

The template layer must not implement orchestration/filesystem policy/checking.

## 3. LaTeX class/style layer

- `ZGCoreArticle_2026.cls` — typographic and package core.
- `ZGJournalArticle_2026.cls` — wrapper inheriting from core.
- `ZGBrandLayer.sty` — brand layer and metadata aliases.

This layer owns visual contracts, not YAML parsing or file-selection logic.

## 4. Builder-layer vs LaTeX-layer boundary

- Builder defines **what** runs and in **which order**.
- LaTeX/template define **how** already assembled data is typographically rendered.

Practical rule:

- If a change affects validation, source selection, orchestration, or post-processing — it belongs to builder.
- If a change affects macros, fonts, geometry, title block, or visual semantics — it belongs to LaTeX/template.

## 5. Reference examples

- Sectioned scenario: `issues/example-sectioned-bibliography-canon-horror/`.
- Global scenario: `issues/example-global-bibliography-minimal/`.

These examples are used as baseline checks for layer boundaries.

# Risks and fragile areas

This document records areas where seemingly harmless “optimization” can break the pipeline contract.

## 1. Dependency on Pandoc output structure

### Risk

Sectioned bibliography relies on post-processing of final TeX and replacement of the `CSLReferences` block.

### Why fragile

- structural changes in `CSLReferences` output in newer Pandoc/citeproc versions;
- bibliography insertion-point drift under non-standard metadata scenarios.

### Invariant

In sectioned mode, replace the **last** global `CSLReferences` block, not the first one.

See: `../narrative/bibliography-philosophy.md`.

## 2. suppress-bibliography and sectioned mode

### Risk

Using `suppress-bibliography` together with a sectioned scenario.

### Why fragile

Sectioned post-processing needs a physically generated global bibliography block as a replacement anchor.

### Invariant

In sectioned scenarios, the global bibliography must not be suppressed before post-processing.

## 3. Fonts and runtime

### Risk

Accidental replacement/removal of files in `template/Fonts` or relying on host-only fonts.

### Why fragile

- some typefaces are loaded from explicit file paths;
- fallback behavior depends on specific `.ttf/.otf` availability;
- `fontspec` + `xeCJK` behavior depends on available files.

### Invariant

Do not change font layout without validating `XeLatexRuntimeConfigurator` and compiling reference examples.

## 4. Metadata contract

### Risk

Breaking `zg_*` keys or silently changing fallback precedence (`zg_doi > doi > DOI`).

### Why fragile

These keys are used by both template logic and builder validations.

### Invariant

Metadata schema changes are allowed only with explicit backward compatibility and documentation updates.

## 5. Path naming policy

### Risk

Relaxing naming policy rules (dash/space constraints) without justification.

### Why fragile

Builder intentionally enforces naming constraints for predictable cross-platform builds.

### Invariant

Naming policy is part of the stable external contract.

## 6. Pandoc compatibility filters and content-block rendering

### Risk

Removing the required inline-path Lua filter, bypassing its builder wiring, or moving content-block rendering fixes into downstream articles.

### Why fragile

- long repository paths may silently overflow the text width;
- ordinary inline code must remain unchanged;
- fenced code blocks and blockquotes have distinct visual semantics;
- ad-hoc article-local fixes fragment the rendering contract.

### Invariant

- path-like inline code is handled through the required journal-builder Lua filter;
- long fenced-code lines are wrapped by the shared Pandoc compatibility layer;
- code-block and blockquote visual styles remain centralized in `ZGBrandLayer.sty`;
- downstream articles must not need local LaTeX workarounds for ordinary Markdown blocks.

## 7. Contract-break symptoms

- `Environment CSLReferences undefined` during XeLaTeX stage.
- Missing or duplicated bibliography in final PDF.
- Incorrect brand logo/colors due to unexpected source resolution.
- Different outputs for the same inputs after a Pandoc version change.
- Incorrect DOI in the title block after fallback logic changes.

## 8. What to validate on version upgrades

1. Global bibliography (`issues/example-global-bibliography-minimal/`).
2. Sectioned bibliography (`issues/example-sectioned-bibliography-canon-horror/`).
3. Regression fixtures (`issues/regression/**`).
4. Unicode fallback and brand assets separately.

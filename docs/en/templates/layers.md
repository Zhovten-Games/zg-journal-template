# Templates and TeX layers

## 1. Why layers are separated

Separating `core / journal wrapper / brand layer / pandoc template` keeps change control manageable:

- the typographic core can be stabilized independently;
- branding can evolve without rewriting core layout;
- YAML metadata mapping stays separate from builder orchestration.

## 2. `ZGCoreArticle_2026.cls`

Role:

- base typography class (geometry, fonts, sections, tables, header/footer, caption rules);
- file-based loading of project-local fonts;
- fallback behavior for incomplete font installations.

Critical zones:

- font setup and fallback branches;
- page size/margins;
- macro definitions expected by wrapper layer.

## 3. `ZGJournalArticle_2026.cls`

Role:

- thin wrapper inheriting from `ZGCoreArticle_2026`;
- attaches `ZGBrandLayer` as a composition layer.

Critical zones:

- inheritance itself and pass-through options.

## 4. `ZGBrandLayer.sty`

Role:

- branding variables (journal name, ISSN, logo, colors);
- header style token for odd-page running header text (`zg_brand_header_left_text`);
- `zg*` alias commands for metadata mapping;
- DOI normalization logic (URL + bare DOI support).

Critical zones:

- DOI normalization precedence/behavior;
- `\graphicspath` behavior with `\setzgbrandassetsdir`;
- default license and brand defaults.

## 5. `template/ZGtemplate_pandoc.tex`

Role:

- maps metadata (`zg_*`) to class commands;
- owns Pandoc-generated LaTeX compatibility for lists, tables, task lists, images, citeproc/CSL, and code highlighting;
- includes citeproc/CSL definitions;
- defines bibliography-flow behavior in TeX;
- includes optional Unicode fallback template.

Critical zones:

Pandoc compatibility ownership:

- fenced and highlighted code blocks are supported with `$highlighting-macros$` so `Shaded`, `Highlighting`, `NormalTok`, `KeywordTok`, and related token macros are defined;
- captionless longtables are supported by a dummy `none` counter for Pandoc output that emits `\def\LTcaptype{none}`;
- GitHub-style task-list checkboxes are supported by loading `amssymb` for `\boxtimes` and `\square`;
- `$for(header-includes)$` remains after the template-owned compatibility blocks so article-level includes stay the final local override layer.

- `CSLReferences` environments and associated rendering;
- conditional DOI fallback blocks (`zg_doi`, `doi`, `DOI`);
- author metadata branches (`zg_authors` list, legacy fallbacks);
- legacy `zg_authorlist` / `authorlist` are preserved for compatibility but no longer drive running headers;
- inclusion of `fallback/$zg_unicode_fallback_template$`.

## 6. Boundary with builder

- Builder selects and validates files/data.
- Template + class/style layers render already validated data.

See also: `metadata-contract.md`, `../architecture/layers-and-boundaries.md`.

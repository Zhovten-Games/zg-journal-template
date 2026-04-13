# Zhovten Games Game Studio article template (ZG)

This directory contains a template pack for building PDF articles via
a stable pipeline:

1. `pandoc` converts Markdown to LaTeX.
2. `xelatex` runs twice to produce the final PDF.

## Architecture (modular/OOP-style)

- `ZGCoreArticle_2026.cls` is the reusable core typography layer.
- `ZGJournalArticle_2026.cls` inherits from the core layer.
- `ZGBrandLayer.sty` is a composition layer that contains brand styling and
  metadata aliases with `zg_` semantics.
- `template/ZGtemplate_pandoc.tex` is the Pandoc template with `zg_*`
  metadata variables.
- `utilities/journal-builder/builder.ps1` is the build helper that executes the same
  two-stage flow (Pandoc -> XeLaTeX x2).

This keeps responsibilities separate: base typographic engine, brand layer,
metadata mapping, and build automation.

## Custom journal branding profile

The builder supports both article-local branding and reusable branding profiles:

- Journal naming (`zg_brand_journal_name`, ISSN/e-ISSN, URL).
- Colors (`zg_brand_primary_color`, `zg_brand_abstract_bg_gray`).
- Decorative graphics like logos (`zg_brand_logo`) from a dedicated assets folder.

This keeps article metadata (author/content data in YAML front matter) separate
from journal-level branding data (layout identity and visuals).

## Dependencies

Required tools:

- `pandoc`
- `xelatex`
- `pandoc-crossref`

Required assets:

- Fonts in `template/Fonts/`
- Figures in `template/Figures/` (`cc-by-sa.pdf`, `ORCIDiD.pdf`, `logoupdorigsm.pdf.png`)

Optional for full main-serif bold rendering:
- `template/Fonts/Gentium/Gentium-Bold.ttf`
- `template/Fonts/Gentium/Gentium-BoldItalic.ttf`

If these files are absent, the class emits a warning and continues with regular/italic main serif only.

## Build usage

### Recommended: run from the template pack

```powershell
./utilities/journal-builder/builder.ps1 -IssueDir "C:\path\to\article" -InputMd text.md -OutputName text
```

### Build with custom branding profile directory

```powershell
# Directory layout example:
# C:\brand-profile\
#   brand.yml
#   assets\
#     custom-logo.png
./utilities/journal-builder/builder.ps1 `
  -IssueDir "C:\path\to\article" `
  -InputMd text.md `
  -BrandProfileDir "C:\brand-profile"
```

Brand configuration resolution rules (highest priority first):

1. `-BrandConfig` explicitly sets a YAML file with branding metadata.
2. If `-BrandConfig` is omitted, builder looks for article-local config in the
   issue directory: `brand.yaml` or `brand.yml`.
3. If both are missing and `-BrandProfileDir` is set, builder looks for
   `<BrandProfileDir>/brand.yaml` or `<BrandProfileDir>/brand.yml`.
4. If nothing is found, builder uses fallback
   `template/branding/default/brand.default.yml`.

User-facing contract (recommended mental model):

1. **Normal case:** place `brand.yml` and optional `brand/assets` in article directory.
2. **Custom override case:** use CLI flags (`-BrandConfig`, `-BrandAssetsDir`, optionally `-BrandProfileDir`).
3. **Safe fallback case:** rely on template default branding.

Avoid mixing multiple override mechanisms in a single build unless you need a
very specific result.

Brand config may declare `zg_brand_required_asset_files`. During build, each
file from that list is validated against the resolved brand assets directory.
This key must use YAML block-list format:
`zg_brand_required_asset_files:` + indented `- "file.ext"` items (not inline arrays).

Brand assets directory resolution rules:

1. `-BrandAssetsDir` explicitly sets a custom graphics directory.
2. `<IssueDir>/brand/assets` (article-local assets).
3. `<BrandProfileDir>/assets` when `-BrandProfileDir` is set.
4. `<brand-config-directory>/assets` (sibling to selected brand YAML).
5. For fallback default branding, the builder uses the default brand config
   directory itself: `template/branding/default`.
6. If none exist, template defaults from `template/Figures` are used.

The resolution chain above is intentionally fixed. Do not extend it with extra
fallback layers unless there is a hard compatibility need.

When a custom assets directory is resolved, it is added to both Pandoc metadata
and XeLaTeX search paths.

Builder logging includes `ConfigSource` and `AssetsSource`. It emits an
informational mixed-source warning whenever both sources differ and assets are
not taken from `template-default`.

### Recommended article-local branding (now primary workflow)

Copy `template/branding/default/brand.default.yml` into each article directory
as `brand.yml`, then edit values for your issue.
If you copy the default brand config into an article, also copy or replace all
files listed in `zg_brand_required_asset_files`.

Example:

```text
<IssueDir>/
  text.md
  references.json
  brand.yml
  brand/
    assets/
      custom-logo.png
```

This makes branding settings explicit at the article level and avoids editing a
shared global YAML file for every build.

## Multiple bibliography files and sectioned bibliography strategy

### Where to configure bibliography grouping

Bibliography grouping logic should live in article metadata (YAML front matter
of the Markdown), not in `brand.yml`.

Reason: branding controls visual identity, while bibliography grouping controls
content structure and citation composition.

### Current engine limitation

Pandoc citeproc in this pipeline produces a single reference block per article.
Multiple bibliography JSON files are supported via standard `bibliography:`
list metadata, but split rendering under multiple independent headings is not
native in the current template pipeline.

### Recommended current practice

- Keep grouped bibliography headings in article body manually when needed.
- Keep citation source files in YAML `bibliography:` list.
- Keep all bibliography behavior settings in article front matter, not in brand
  profile files.

This preserves clean separation of responsibilities and keeps the branding layer
reusable.

### Sectioned bibliography renderer (new)

The builder supports optional sectioned bibliography rendering via
`zg_bibliography_sections` metadata in article YAML.

Example:

```yaml
zg_bibliography_sections:
  - title: "A. Theoretical foundations"
    bibliography: "Библиография/BibTeX/Теоретические опоры.bib"
    level: 3
  - title: "B. Case studies"
    bibliography: "Библиография/JSON/Исследования по кейсам.json"
    level: 3
```

In article body, place a marker where rendered sections should appear:

```md
## Bibliography
<!-- ZG_BIBLIOGRAPHY_SECTIONS -->
```

Notes:
- `title` and `bibliography` are required.
- `level` is optional (defaults to heading level 3; accepted range is 2..6).
- Every `zg_bibliography_sections[*].bibliography` entry must also exist in the top-level `bibliography:` list.
- If marker is missing, the builder appends generated sections at document end.
- Keep `bibliography:` in YAML for in-text citation resolution.
- In sectioned mode (`zg_bibliography_sections` is present), the builder disables the global citeproc references block automatically via `suppress-bibliography=true`.
- `zg_disable_global_references: true` is optional for sectioned mode, and is mainly used to disable the global references block in non-sectioned mode.

### Optional: copy build script into article folder

If you copy `builder.ps1` into an article folder, provide template root
explicitly:

```powershell
.\builder.ps1 -TemplateRoot "C:\path\to\repo\at-work\Статья1\zg-template" -InputMd text.md -OutputName text
```

## Date normalization mode (non-interactive)

`-NormalizeDoubleDates` is non-interactive and only normalizes season-based
records (`issued.date-parts` with one year + `issued.season`).

Config file resolution order for normalization:

1. Explicit `-ConfigJson` path.
2. `bibliography` from YAML metadata in the input Markdown.
3. Auto-detection in issue directory (single `*.json` file).

If YAML metadata contains multiple bibliography files, the builder fails fast for
`-NormalizeDoubleDates` and requires explicit `-ConfigJson`.

Examples:

```powershell
# Normalize all season-based records
./utilities/journal-builder/builder.ps1 -IssueDir "C:\path\to\article" -InputMd text.md -NormalizeDoubleDates -NormalizeMode all

# Normalize only selected bibliography keys
./utilities/journal-builder/builder.ps1 -IssueDir "C:\path\to\article" -InputMd text.md -NormalizeDoubleDates -NormalizeMode keys -NormalizeKeys "keyA,keyB"
```

## Logging behavior

- The build utility now writes a single consolidated log file (`build.log` by default)
  with the same command output shown in the console.
- Default log mode is overwrite (each run rewrites `build.log`).
  Use `-AppendLog` to keep previous runs in the same file.
- Exit codes from `pandoc` and `xelatex` are checked explicitly; non-zero exits fail the build.
- XeLaTeX engine transcript logs (`<output>.log`) are removed by default to avoid duplicate logs.
  Use `-KeepXeLaTeXLog` to preserve them.

## Build preflight checks

Before the pipeline starts, the builder validates required tools in `PATH`:

- `pandoc`
- `xelatex`
- `pandoc-crossref`

The builder also validates path/name input strings early (before metadata parsing
and `pandoc`) for `IssueDir`, `InputMd`, and `OutputName`.

Filesystem naming contract:

- only a single ASCII hyphen-minus `-` is allowed as a dash separator;
- double hyphen `--` is forbidden;
- typographic dash symbols are forbidden (`‐`, `‑`, `‒`, `–`, `—`, `−`);
- leading/trailing spaces are forbidden;
- consecutive spaces are forbidden.

This is an intentional strict contract for predictable builds. If violated, the
builder exits with an explicit error and asks to fix the provided path/name.

## Pandoc template naming

- `template/ZGtemplate_pandoc.tex` is the canonical template file name.
- Legacy name `template/ZGtemplate_pandoc321.tex` is considered deprecated and only used as fallback for compatibility.

## ZG metadata keys

Supported primary keys in YAML metadata:

- `zg_title`
- `zg_short_title`
- `zg_authorlist`
- `zg_volume`
- `zg_issue`
- `zg_year`
- `zg_doi`
- `zg_abstract`
- `zg_keywords`
- `zg_author0_name`
- `zg_author0_affiliation`
- `zg_author0_email`
- `zg_author0_orcid`
- `zg_unicode_font_groups` (list of raw LaTeX lines for Unicode group/font bindings)
- `zg_unicode_fallback_template` (file name from `template/fallback/` to include per article)

Brand-level keys (recommended in a separate brand YAML file):

- `zg_brand_journal_name`
- `zg_brand_issn`
- `zg_brand_eissn`
- `zg_brand_url`
- `zg_brand_logo`
- `zg_brand_required_asset_files` (list of asset files validated by builder)
- `zg_brand_primary_color` (HEX without `#`)
- `zg_brand_abstract_bg_gray` (gray scalar in `[0, 1]`)
- `zg_brand_font_sans` (optional typography token)
- `zg_brand_font_serif` (optional typography token)

### Unicode fallback metadata example

```yaml
---
zg_unicode_font_groups:
  - "\\newfontfamily\\zgGreekRareFont[Script=Greek,Scale=MatchLowercase]{Gentium}"
zg_unicode_fallback_template: "unicode-greek-rare-placeholder.tex"
---
```

### Unicode fallback contract

- Use `zg_unicode_font_groups` when you only need to declare additional font-family bindings.
- `zg_unicode_font_groups` intentionally uses standard `\newfontfamily` declarations (name-based resolution), so referenced font family names must be available to XeLaTeX/fontspec at compile time.
- The core class (`ZGCoreArticle_2026.cls`) uses file-based font loading from `template/Fonts/...`; this is a separate but supported model from article-level name-based declarations.
- Use `zg_unicode_fallback_template` when you need article-specific fallback mappings (for example with `\newunicodechar`).
- `zg_unicode_font_groups` is validated by the builder: each entry must start with `\newfontfamily`.
- `zg_unicode_fallback_template` must be a file name (not a path) that exists in `template/fallback/`.
- Required font files must be present in `template/Fonts/`; fallback templates do not auto-install fonts.
- `\newunicodechar` is optional and only required if specific codepoints must be remapped explicitly.

See `issues/examples/unicode-fallback-example.md` for a metadata-only Unicode override example.

See:

- `template/branding/default/brand.default.yml` — default fallback branding.
- `template/branding/README.md` — branding profiles directory layout.

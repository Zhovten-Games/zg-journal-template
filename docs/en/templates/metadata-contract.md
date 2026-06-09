# Metadata contract

## 1. Key article-level fields

- `zg_title`, `zg_short_title`
- `zg_authors` (preferred): list of author objects with `name`, optional `affiliation`, `email`, `orcid`, `doi`
- `zg_author0_name`, `zg_author0_affiliation`, `zg_author0_email`, `zg_author0_orcid`
- compatibility key: `zg_author_orcid`
- `zg_doi` (primary), fallback: `doi`, then `DOI`
- `zg_abstract` (preferred), fallback: `abstract`; a non-empty abstract is required
- `zg_keywords`
- `zg_license_text`
- `zg_unicode_font_groups`
- `zg_unicode_fallback_template`

## 2. Brand-level fields

Usually in brand config:

- `zg_brand_journal_name`
- `zg_brand_issn`, `zg_brand_eissn`, `zg_brand_url`
- `zg_brand_logo`
- `zg_brand_primary_color`
- `zg_brand_abstract_bg_gray`
- `zg_brand_code_bg_gray`
- `zg_brand_quote_bg_gray`
- `zg_brand_quote_frame_gray`
- `zg_brand_header_left_text` (custom running-header text on odd pages)
- `zg_brand_required_asset_files`

## 3. Bibliography fields

- `bibliography` — global source list for citeproc.
- `zg_bibliography_sections` — declaration for sectioned rendering (title + bibliography + optional level).

## 4. Compatibility contracts

- New articles should use `zg_doi` as canonical key.
- New articles should use `zg_abstract` as the canonical abstract key. The generic `abstract` key remains available as a compatibility fallback.
- A non-empty abstract is mandatory and is validated before Pandoc or XeLaTeX execution.
- New articles should use `zg_authors` in `authors.yml` / `authors.yaml` next to the article directory for unlimited authors.
- `doi` and `DOI` are retained for legacy compatibility only.
- `zg_authorlist` / `authorlist` are retained as legacy metadata channels, but odd-page running headers are now controlled only by `zg_brand_header_left_text`.
- Metadata schema changes without migration policy are prohibited.

## 5. Where to find live examples

- Sectioned metadata: `issues/example-sectioned-bibliography-canon-horror/01-Язык как заражение - медиальная коммуникация как механизм поражения/01-Язык как заражение - медиальная коммуникация как механизм поражения.md`
- Global metadata: `issues/example-global-bibliography-minimal/article.md`

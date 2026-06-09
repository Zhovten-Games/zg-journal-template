# Контракт метаданных

## 1. Ключевые article-level ключи

- `zg_title`, `zg_short_title`
- `zg_authors` (предпочтительно): список авторов с `name`, optional `affiliation`, `email`, `orcid`, `doi`
- `zg_author0_name`, `zg_author0_affiliation`, `zg_author0_email`, `zg_author0_orcid`
- совместимость: `zg_author_orcid`
- `zg_doi` (primary), fallback: `doi`, затем `DOI`
- `zg_abstract` (предпочтительно), fallback: `abstract`; непустая аннотация обязательна
- `zg_keywords`
- `zg_license_text`
- `zg_unicode_font_groups`
- `zg_unicode_fallback_template`

## 2. Brand-level ключи

Обычно в brand config:

- `zg_brand_journal_name`
- `zg_brand_issn`, `zg_brand_eissn`, `zg_brand_url`
- `zg_brand_logo`
- `zg_brand_primary_color`
- `zg_brand_abstract_bg_gray`
- `zg_brand_code_bg_gray`
- `zg_brand_quote_bg_gray`
- `zg_brand_quote_frame_gray`
- `zg_brand_header_left_text` (кастомный текст в running header на нечётных страницах)
- `zg_brand_required_asset_files`

## 3. Bibliography keys

- `bibliography` — глобальный список источников для citeproc.
- `zg_bibliography_sections` — декларация секционного рендера (title + bibliography + optional level).

## 4. Контракты совместимости

- Новые статьи должны использовать `zg_doi` как canonical key.
- Новые статьи должны использовать `zg_abstract` как канонический ключ аннотации. Универсальный ключ `abstract` сохраняется как fallback для совместимости.
- Непустая аннотация обязательна и валидируется до запуска Pandoc или XeLaTeX.
- Новые статьи должны использовать `zg_authors` в `authors.yml` / `authors.yaml` рядом с директорией статьи для неограниченного числа авторов.
- `doi` и `DOI` сохраняются только для legacy compatibility.
- `zg_authorlist` / `authorlist` оставлены как legacy metadata channels, но running header на нечётных страницах теперь управляется только через `zg_brand_header_left_text`.
- Изменение схемы metadata без миграционной политики запрещено.

## 5. Где смотреть живые примеры

- Sectioned metadata: `issues/example-sectioned-bibliography-canon-horror/01-Язык как заражение - медиальная коммуникация как механизм поражения/01-Язык как заражение - медиальная коммуникация как механизм поражения.md`
- Global metadata: `issues/example-global-bibliography-minimal/article.md`

# Контракт метаданих

## 1. Основні поля статті

- `zg_title`, `zg_short_title`.
- `zg_authors` — бажаний список авторів із `name` і необов'язковими `affiliation`, `email`, `orcid`, `doi`.
- `zg_author0_name`, `zg_author0_affiliation`, `zg_author0_email`, `zg_author0_orcid`.
- Сумісний ключ `zg_author_orcid`.
- `zg_doi` — основний, резервні `doi`, потім `DOI`.
- `zg_abstract` — бажаний, резервний `abstract`; непорожня анотація обов'язкова.
- `zg_keywords`.
- `zg_license_text`.
- `zg_unicode_font_groups`.
- `zg_unicode_fallback_template`.

## 2. Брендові поля

Зазвичай у конфігурації бренду:

- `zg_brand_journal_name`.
- `zg_brand_issn`, `zg_brand_eissn`, `zg_brand_url`.
- `zg_brand_logo`.
- `zg_brand_primary_color`.
- `zg_brand_abstract_bg_gray`.
- `zg_brand_code_bg_gray`.
- `zg_brand_quote_bg_gray`.
- `zg_brand_quote_frame_gray`.
- `zg_brand_header_left_text` — власний колонтитул непарних сторінок.
- `zg_brand_required_asset_files`.

## 3. Бібліографічні поля

- `bibliography` — загальний список джерел citeproc.
- `zg_bibliography_sections` — оголошення посекційного відображення: назва, бібліографія, необов'язковий рівень.

## 4. Контракти сумісності

- Нові статті використовують канонічні `zg_doi` і `zg_abstract`; `abstract` зберігається як резервний ключ.
- Непорожня анотація перевіряється до запуску Pandoc або XeLaTeX.
- Для необмеженої кількості авторів використовується `zg_authors` в `authors.yml` / `authors.yaml` поруч із каталогом статті.
- `doi` і `DOI` зберігаються лише для старого вмісту.
- `zg_authorlist` / `authorlist` зберігаються як історичні канали, але колонтитулом непарних сторінок керує лише `zg_brand_header_left_text`.
- Зміни схеми метаданих без політики міграції заборонені.

## 5. Чинні приклади

- Посекційні метадані: `issues/example-sectioned-bibliography-canon-horror/01-Язык как заражение - медиальная коммуникация как механизм поражения/01-Язык как заражение - медиальная коммуникация как механизм поражения.md`.
- Загальні метадані: `issues/example-global-bibliography-minimal/article.md`.

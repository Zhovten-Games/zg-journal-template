# Кантракт метаданых

## 1. Асноўныя палі артыкула

- `zg_title`, `zg_short_title`.
- `zg_authors` — пераважны спіс аўтараў з `name` і неабавязковымі `affiliation`, `email`, `orcid`, `doi`.
- `zg_author0_name`, `zg_author0_affiliation`, `zg_author0_email`, `zg_author0_orcid`.
- Сумяшчальны ключ `zg_author_orcid`.
- `zg_doi` — асноўны, запасныя `doi`, затым `DOI`.
- `zg_abstract` — пераважны, запасны `abstract`; непустая анатацыя абавязковая.
- `zg_keywords`.
- `zg_license_text`.
- `zg_unicode_font_groups`.
- `zg_unicode_fallback_template`.

## 2. Брэндавыя палі

Звычайна ў канфігурацыі брэнда:

- `zg_brand_journal_name`.
- `zg_brand_issn`, `zg_brand_eissn`, `zg_brand_url`.
- `zg_brand_logo`.
- `zg_brand_primary_color`.
- `zg_brand_abstract_bg_gray`.
- `zg_brand_code_bg_gray`.
- `zg_brand_quote_bg_gray`.
- `zg_brand_quote_frame_gray`.
- `zg_brand_header_left_text` — уласны калантытул няцотных старонак.
- `zg_brand_required_asset_files`.

## 3. Бібліяграфічныя палі

- `bibliography` — агульны спіс крыніц citeproc.
- `zg_bibliography_sections` — абвяшчэнне пасекцыйнага адлюстравання: назва, бібліяграфія, неабавязковы ўзровень.

## 4. Кантракты сумяшчальнасці

- Новыя артыкулы выкарыстоўваюць кананічныя `zg_doi` і `zg_abstract`; `abstract` захоўваецца як запасны ключ.
- Непустая анатацыя правяраецца да запуску Pandoc або XeLaTeX.
- Для неабмежаванай колькасці аўтараў выкарыстоўваецца `zg_authors` у `authors.yml` / `authors.yaml` побач з каталогам артыкула.
- `doi` і `DOI` захоўваюцца толькі для старога змесціва.
- `zg_authorlist` / `authorlist` захоўваюцца як гістарычныя каналы, але калантытулам няцотных старонак кіруе толькі `zg_brand_header_left_text`.
- Змены схемы метаданых без палітыкі міграцыі забароненыя.

## 5. Дзейныя прыклады

- Пасекцыйныя метаданыя: `issues/example-sectioned-bibliography-canon-horror/01-Язык как заражение - медиальная коммуникация как механизм поражения/01-Язык как заражение - медиальная коммуникация как механизм поражения.md`.
- Агульныя метаданыя: `issues/example-global-bibliography-minimal/article.md`.

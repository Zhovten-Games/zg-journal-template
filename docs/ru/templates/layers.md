# Шаблоны и TeX-слои

## 1. Почему слои разделены

Разделение `core / journal wrapper / brand layer / pandoc template` введено для контроля изменений:

- типографическое ядро можно стабилизировать отдельно;
- branding можно менять без переписывания core layout;
- metadata mapping из YAML не смешивается с orchestration builder.

## 2. `ZGCoreArticle_2026.cls`

Роль:

- базовый класс типографики (геометрия, шрифты, секции, таблицы, header/footer, caption rules);
- файловая загрузка project-local fonts;
- fallback-поведение при неполной установке шрифтов.

Критичные места:

- font setup и fallback-ветки;
- размеры страницы/отступы;
- определения макросов, которые ожидаются wrapper-слоем.

## 3. `ZGJournalArticle_2026.cls`

Роль:

- thin wrapper, наследуется от `ZGCoreArticle_2026`;
- подключает `ZGBrandLayer` как composition layer.

Критичные места:

- сам факт наследования и pass-through options.

## 4. `ZGBrandLayer.sty`

Роль:

- брендинговые переменные (название журнала, ISSN, logo, colors);
- style token для текста running header на нечётных страницах (`zg_brand_header_left_text`);
- alias-команды `zg*` для маппинга метаданных;
- DOI normalization logic (с поддержкой URL и bare DOI).

Критичные места:

- DOI normalization precedence/поведение;
- `\graphicspath` при `\setzgbrandassetsdir`;
- default license и brand defaults.

## 5. `template/ZGtemplate_pandoc.tex`

Роль:

- связывает metadata (`zg_*`) с командами классов;
- содержит citeproc/CSL definitions;
- определяет поведение bibliography-потока в TeX;
- подключает optional Unicode fallback template.

Критичные места:

- окружения `CSLReferences` и связанный рендер;
- условные блоки DOI fallback (`zg_doi`, `doi`, `DOI`);
- ветки author metadata (`zg_authors` list + legacy fallback);
- legacy `zg_authorlist` / `authorlist` сохранены для совместимости, но больше не управляют running header;
- включение `fallback/$zg_unicode_fallback_template$`.

## 6. Граница с builder

- Builder выбирает и валидирует файлы/данные.
- Template + class/style рендерят уже валидированные данные.

См. также: `metadata-contract.md`, `../architecture/layers-and-boundaries.md`.

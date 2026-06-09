# Контракты и инварианты утилиты сборки

## 1. Внешние контракты CLI

- `-IssueDir`, `-InputMd`, `-OutputName` проходят строгую path naming validation.
- Наличие `pandoc`, `xelatex`, `pandoc-crossref` в `PATH` обязательно.
- В случае ошибки любой внешней команды сборка завершается fail-fast.
- Для LaTeX-сборки обязателен `utilities/journal-builder/filters/zg-breakable-inline-paths.lua`: builder проверяет наличие фильтра и явно передаёт его Pandoc.

## 2. Metadata contracts

- Минимально необходимы валидный авторский блок и непустая аннотация.
- Author metadata может задаваться inline в Markdown статьи или в `<IssueDir>/authors.yml|authors.yaml` (либо через `-AuthorsConfig`).
- Аннотация может задаваться через `zg_abstract` (предпочтительно) или `abstract` (fallback для совместимости).
- Отсутствующие или пустые обязательные метаданные должны отклоняться на этапе preflight до запуска Pandoc или XeLaTeX.
- `zg_unicode_font_groups` допускает только строки, начинающиеся с `\newfontfamily`.
- `zg_unicode_fallback_template` — только имя файла из `template/fallback/`.
- Для sectioned-режима `zg_bibliography_sections[*].bibliography` обязан входить в `bibliography:`.

## 3. Bibliography contracts

- В global mode bibliography рендерится стандартным citeproc.
- В sectioned mode глобальный bibliography блок сначала генерируется, затем заменяется.
- Замена выполняется по последнему блоку `CSLReferences`.

## 4. Branding contracts

Приоритет источника brand config (от более приоритетного к менее):

1. `-BrandConfig`
2. `<IssueDir>/brand.yaml|brand.yml`
3. `<BrandProfileDir>/brand.yaml|brand.yml`
4. `template/branding/default/brand.default.yml`

Assets path также имеет фиксированную цепочку разрешения и считается частью контракта.

## 5. Инварианты сопровождения

При любом изменении builder обязательно проверить:

1. `issues/example-global-bibliography-minimal/`
2. `issues/example-sectioned-bibliography-canon-horror/`
3. `issues/regression/citation-links/`
4. `issues/regression/doi-metadata-fallback/`
5. `issues/regression/pandoc-compatibility-smoke/`

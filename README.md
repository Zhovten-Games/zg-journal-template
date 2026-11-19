# ZG Journal Template

Language versions: **EN** | [RU](docs/ru/README.md) | [UK](docs/uk/README.md) | [BE](docs/be/README.md)

The repository contains a reproducible open-source pipeline that builds articles from Markdown + YAML into a typography-controlled PDF through `Pandoc -> XeLaTeX`, including both global and sectioned bibliography modes.

The project is developed as an independent engineering system. The author has worked with academic/scientific layout for institutions, and this repository formalizes and evolves a reproducible publishing workflow.

## Purpose

- Build articles from Markdown + YAML metadata into typographically stable PDF.
- Split responsibilities between layers:
  - LaTeX classes and styles;
  - Pandoc template;
  - build utility (orchestration, preflight, post-processing).
- Support both global and sectioned bibliography scenarios.

## Recommended software versions

Short summary (details: `docs/en/operations/software-versions.md`):

- `pandoc`: **3.1.x** (pin the minor branch)
- `pandoc-crossref`: **0.3.16.x**
- `XeLaTeX` (TeX Live): **2024+**
- PowerShell: **7.4+**

## Quick structure

- `utilities/journal-builder/` — build orchestration and post-processing.
- `template/` — Pandoc template, CSL, fallback fragments, brand profiles.
- `ZGCoreArticle_2026.cls` / `ZGJournalArticle_2026.cls` / `ZGBrandLayer.sty` — LaTeX layers.
- `issues/` — working and regression examples used in documentation.
- `docs/en/` — primary English engineering documentation.
- `docs/ru/`, `docs/uk/`, `docs/be/` — Russian, Ukrainian and Belarusian documentation mirrors.

## Documentation navigation

- Start: `docs/en/README.md` (RU: `docs/ru/README.md`; UK: `docs/uk/README.md`; BE: `docs/be/README.md`)
- Architecture: `docs/en/architecture/overview.md`
- Build: `docs/en/build/README.md`
- Builder internals: `docs/en/builder/internal-architecture.md`
- Templates and LaTeX layers: `docs/en/templates/layers.md`
- Design rationale: `docs/en/narrative/`
- Risks and fragile zones: `docs/en/architecture/risks-and-fragility.md`
- Versions and environment: `docs/en/operations/software-versions.md`

<details>
<summary><strong>Русский</strong></summary>

Репозиторий содержит воспроизводимый open source пайплайн, который собирает статьи из Markdown + YAML в типографически контролируемый PDF через `Pandoc -> XeLaTeX`, включая обычный и секционный режимы библиографии.

Проект развивается как независимая инженерная система: автор работал с академической и научной вёрсткой для институтов, а в этом репозитории формализует и развивает собственный воспроизводимый издательский контур.

### Назначение

- Собирать статьи из Markdown + YAML метаданных в типографически стабильный PDF.
- Разделять ответственность между слоями:
  - LaTeX-классы и стили;
  - Pandoc template;
  - build-утилита (orchestration, preflight, post-processing).
- Поддерживать обычный и секционный сценарии библиографии.

### Рекомендуемые версии ПО

Короткая выжимка (подробности: `docs/ru/operations/software-versions.md`):

- `pandoc`: **3.1.x** (рекомендовано фиксировать минорную ветку)
- `pandoc-crossref`: **0.3.16.x**
- `XeLaTeX` (TeX Live): **2024+**
- PowerShell: **7.4+**

### Краткая структура

- `utilities/journal-builder/` — build orchestration и post-processing.
- `template/` — Pandoc template, CSL, fallback-фрагменты, брендинг-профили.
- `ZGCoreArticle_2026.cls` / `ZGJournalArticle_2026.cls` / `ZGBrandLayer.sty` — LaTeX слои.
- `issues/` — рабочие и регрессионные примеры, используемые в документации.
- `docs/en/` — основная инженерная документация на английском.
- `docs/ru/` — русская версия документации.

### Навигация по документации

- Стартовая точка: `docs/ru/README.md` (EN версия: `docs/en/README.md`)
- Архитектура: `docs/ru/architecture/overview.md`
- Сборка: `docs/ru/build/README.md`
- Внутреннее устройство builder: `docs/ru/builder/internal-architecture.md`
- Шаблоны и LaTeX-слои: `docs/ru/templates/layers.md`
- Идеология и проектные решения: `docs/ru/narrative/`
- Риски и хрупкие зоны: `docs/ru/architecture/risks-and-fragility.md`
- Версии и окружение: `docs/ru/operations/software-versions.md`

</details>

<details>
<summary>Українська</summary>

Репозиторій містить відтворюваний конвеєр із відкритим кодом, який збирає статті з Markdown + YAML у PDF із контрольованою типографікою через `Pandoc -> XeLaTeX`, зокрема із загальною та посекційною бібліографією.

Проєкт розвивається як самостійна інженерна система. Автор працював з академічною та науковою версткою для установ; цей репозиторій формалізує й розвиває відтворюваний видавничий процес.

## Призначення

- Збирати статті з Markdown і метаданих YAML у типографічно стабільний PDF.
- Розділяти відповідальність між шарами: класи та стилі LaTeX, шаблон Pandoc, утиліта складання з оркестрацією, попередньою перевіркою та післяобробкою.
- Підтримувати загальну та посекційну бібліографію.

## Рекомендовані версії програм

Стислий перелік; подробиці: `docs/uk/operations/software-versions.md`.

- `pandoc`: **3.1.x** із зафіксованою мінорною гілкою.
- `pandoc-crossref`: **0.3.16.x**.
- `XeLaTeX` (TeX Live): **2024+**.
- PowerShell: **7.4+**.

## Стисла структура

- `utilities/journal-builder/` — оркестрація складання та післяобробка.
- `template/` — шаблон Pandoc, CSL, резервні фрагменти та брендові профілі.
- `ZGCoreArticle_2026.cls` / `ZGJournalArticle_2026.cls` / `ZGBrandLayer.sty` — шари LaTeX.
- `issues/` — робочі та регресійні приклади, використані в документації.
- `docs/en/` — основна англійська інженерна документація.
- `docs/ru/`, `docs/uk/`, `docs/be/` — російська, українська та білоруська версії.

## Навігація документацією

- Початок: `docs/uk/README.md`.
- Архітектура: `docs/uk/architecture/overview.md`.
- Складання: `docs/uk/build/README.md`.
- Внутрішня будова складача: `docs/uk/builder/internal-architecture.md`.
- Шаблони та шари LaTeX: `docs/uk/templates/layers.md`.
- Обґрунтування проєктування: `docs/uk/narrative/`.
- Ризики та крихкі місця: `docs/uk/architecture/risks-and-fragility.md`.
- Версії та середовище: `docs/uk/operations/software-versions.md`.

</details>

<details>
<summary>Беларуская</summary>

Рэпазіторый змяшчае ўзнаўляльны канвеер з адкрытым кодам, які збірае артыкулы з Markdown + YAML у PDF з кантраляванай тыпаграфікай праз `Pandoc -> XeLaTeX`, у тым ліку з агульнай і пасекцыйнай бібліяграфіяй.

Праект развіваецца як самастойная інжынерная сістэма. Аўтар працаваў з акадэмічнай і навуковай вёрсткай для ўстаноў; гэты рэпазіторый фармалізуе і развівае ўзнаўляльны выдавецкі працэс.

## Прызначэнне

- Збіраць артыкулы з Markdown і метаданых YAML у тыпаграфічна стабільны PDF.
- Раздзяляць адказнасць паміж пластамі: класы і стылі LaTeX, шаблон Pandoc, утыліта зборкі з аркестрацыяй, папярэдняй праверкай і пасляапрацоўкай.
- Падтрымліваць агульную і пасекцыйную бібліяграфію.

## Рэкамендаваныя версіі праграм

Кароткі пералік; падрабязнасці: `docs/be/operations/software-versions.md`.

- `pandoc`: **3.1.x** з замацаванай мінорнай галіной.
- `pandoc-crossref`: **0.3.16.x**.
- `XeLaTeX` (TeX Live): **2024+**.
- PowerShell: **7.4+**.

## Кароткая структура

- `utilities/journal-builder/` — аркестрацыя зборкі і пасляапрацоўка.
- `template/` — шаблон Pandoc, CSL, запасныя фрагменты і брэндавыя профілі.
- `ZGCoreArticle_2026.cls` / `ZGJournalArticle_2026.cls` / `ZGBrandLayer.sty` — пласты LaTeX.
- `issues/` — працоўныя і рэгрэсійныя прыклады, выкарыстаныя ў дакументацыі.
- `docs/en/` — асноўная англійская інжынерная дакументацыя.
- `docs/ru/`, `docs/uk/`, `docs/be/` — руская, украінская і беларуская версіі.

## Навігацыя па дакументацыі

- Пачатак: `docs/be/README.md`.
- Архітэктура: `docs/be/architecture/overview.md`.
- Зборка: `docs/be/build/README.md`.
- Унутранае ўладкаванне зборшчыка: `docs/be/builder/internal-architecture.md`.
- Шаблоны і пласты LaTeX: `docs/be/templates/layers.md`.
- Абгрунтаванне праектавання: `docs/be/narrative/`.
- Рызыкі і крохкія месцы: `docs/be/architecture/risks-and-fragility.md`.
- Версіі і асяроддзе: `docs/be/operations/software-versions.md`.

</details>

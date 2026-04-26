# ZG Journal Template

Language versions: **EN** | [RU](docs/ru/README.md)

<details open>
<summary><strong>English</strong></summary>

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
- `docs/ru/` — Russian documentation mirror.

## Documentation navigation

- Start: `docs/en/README.md` (RU mirror: `docs/ru/README.md`)
- Architecture: `docs/en/architecture/overview.md`
- Build: `docs/en/build/README.md`
- Builder internals: `docs/en/builder/internal-architecture.md`
- Templates and LaTeX layers: `docs/en/templates/layers.md`
- Design rationale: `docs/en/narrative/`
- Risks and fragile zones: `docs/en/architecture/risks-and-fragility.md`
- Versions and environment: `docs/en/operations/software-versions.md`

</details>

<details>
<summary><strong>Русский</strong></summary>

## 🇷🇺 Русский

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

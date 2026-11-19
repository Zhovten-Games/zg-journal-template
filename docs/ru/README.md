# Документация пайплайна (RU)

Language versions: [EN](../en/README.md) | **RU** | [UK](../uk/README.md) | [BE](../be/README.md)

Этот каталог содержит основную инженерную документацию по репозиторию.

## 1. Вводная и архитектура

- `architecture/overview.md` — назначение, границы применения, верхнеуровневая схема и общий поток.
- `architecture/layers-and-boundaries.md` — границы между слоем builder и LaTeX-слоем.
- `architecture/risks-and-fragility.md` — хрупкие зоны, инварианты, симптомы нарушения контрактов.

## 2. Сборка

- `build/README.md` — карта документов по билду.
- `build/build-flow.md` — полная последовательность сборки и промежуточные артефакты.
- `build/bibliography-modes.md` — обычная и секционная библиография, post-processing.
- `build/failure-modes.md` — типовые точки отказа и диагностика.

## 3. Утилита сборки

- `builder/internal-architecture.md` — классы, методы, оркестрация и контракты.
- `builder/contracts-and-invariants.md` — что нельзя ломать при изменениях.

## 4. Шаблоны и TeX-слои

- `templates/layers.md` — зачем разделены `core / journal wrapper / brand layer / pandoc template`.
- `templates/metadata-contract.md` — ключи метаданных и граница ответственности.

## 5. Идеология и мотивы решений

- `narrative/why-this-pipeline.md` — почему архитектура именно такая.
- `narrative/bibliography-philosophy.md` — концепция библиографии и секционирования.
- `narrative/fonts-philosophy.md` — философия шрифтов и воспроизводимости.
- `narrative/metadata-philosophy.md` — почему метаданные и контракты устроены так.

## 6. Эксплуатация

- `operations/software-versions.md` — зафиксированные и рекомендуемые версии ПО, риски обновления.

## 7. Разработка

- `development/source-style.md` — правила организации исходников, комментариев и пустых строк для файлов `.tex`, `.cls` и `.sty`.

## 8. Референс-примеры

- `issues/example-sectioned-bibliography-canon-horror/` — основной пример **секционной** библиографии.
- `issues/example-global-bibliography-minimal/` — основной пример **обычной** (глобальной) библиографии.
- `issues/regression/citation-links/` — фикстуры регрессии для ссылок в библиографии.
- `issues/regression/doi-metadata-fallback/` — фикстуры регрессии для fallback DOI-метаданных.
- `issues/regression/pandoc-compatibility-smoke/` — smoke fixture для Pandoc code blocks, captionless tables и task lists.

# Архитектурный обзор

## Назначение

Пайплайн собирает научно-ориентированные статьи из Markdown в PDF с предсказуемой типографикой и контролируемыми метаданными.

Цель системы — сделать сборку воспроизводимой и достаточно формализованной, чтобы:

- повторяемо получать одинаковый результат на разных машинах;
- не смешивать задачи верстки, брендинга и orchestration;
- управлять сложным библиографическим сценарием (включая секционную библиографию) без ручного редактирования финального TeX.

## Границы применения

Система предназначена для:

- статей формата journal-article;
- входа в виде Markdown + YAML front matter + bibliographic sources (`.bib`/`.json` CSL);
- сборки через `pandoc`, `pandoc-crossref`, `xelatex`.

Система **не** предназначена для:

- произвольной DTP-верстки книг/журналов с иной сеткой;
- автоматической нормализации любого “грязного” источника библиографии без контрактов;
- WYSIWYG-редактирования.

## Верхнеуровневая схема

1. **Builder layer** (`utilities/journal-builder/builder.ps1`):
   - валидации и preflight;
   - чтение метаданных;
   - запуск Pandoc/XeLaTeX;
   - post-processing для секционной библиографии.
2. **Template layer** (`template/ZGtemplate_pandoc.tex`):
   - mapping metadata -> LaTeX команд;
   - интеграция citeproc/CSL-окружений;
   - подключение fallback-правил для Unicode.
3. **Class/style layer** (`ZGCoreArticle_2026.cls`, `ZGJournalArticle_2026.cls`, `ZGBrandLayer.sty`):
   - типографическое ядро;
   - journal wrapper;
   - brand и alias-слой метаданных.

См. также: `layers-and-boundaries.md`.

## Общий flow сборки

1. Preflight инструментов и входных путей.
2. Metadata parsing/validation.
3. Подготовка brand config и asset paths.
4. Pandoc-pass для TeX.
5. При необходимости: секционная обработка библиографии и замена глобального блока.
6. XeLaTeX x2.
7. Очистка временных артефактов.

Подробно: `../build/build-flow.md`.

## Технологии и обязательные внешние зависимости

- `pandoc` — конверсия Markdown -> LaTeX и citeproc.
- `pandoc-crossref` — поддержка кросс-ссылок/нумерации.
- `xelatex` — финальная компиляция PDF.
- CSL (`template/zg_nocontextualvolume_rev2026.csl`) — правила оформления ссылок.
- PowerShell-скрипт builder — оркестрация пайплайна.

Подробно по версиям: `../operations/software-versions.md`.

## Почему версии важно фиксировать явно

Система чувствительна к:

- HTML/TeX-форме блока `CSLReferences` от Pandoc citeproc;
- деталям поведения `xelatex` + `fontspec` + локального font runtime;
- форматным деталям crossref/citeproc на границе Pandoc версий.

Поэтому обновления без контроля могут сломать контракты post-processing и типографические инварианты.

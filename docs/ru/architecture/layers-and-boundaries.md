# Слои и границы ответственности

## 1. Builder layer

Файл: `utilities/journal-builder/builder.ps1`.

Отвечает за:

- orchestration шагов сборки;
- валидацию инпутов/метаданных;
- выбор template/brand config;
- запуск внешних команд;
- пост-обработку секционной библиографии;
- журналирование и контроль exit codes.

Builder **не должен** брать на себя задачу низкоуровневой верстки контента.

## 2. Template layer

Файл: `template/ZGtemplate_pandoc.tex`.

Отвечает за:

- преобразование YAML metadata в вызовы TeX-команд;
- обработку optional metadata веток (`zg_*` ключи);
- поддержку citeproc-окружений (`CSLReferences`) в финальном TeX;
- включение fallback-шаблонов Unicode.

Template не должен реализовывать orchestration/FS policy/checking.

## 3. LaTeX class/style layer

- `ZGCoreArticle_2026.cls` — типографическое и пакетное ядро.
- `ZGJournalArticle_2026.cls` — wrapper-наследник над core.
- `ZGBrandLayer.sty` — слой бренда и metadata aliases.

Этот слой отвечает за визуальный контракт, но не за парсинг YAML и не за логику выбора файлов.

## 4. Граница builder-layer vs LaTeX-layer

- Builder решает **что** и в каком порядке запускать.
- LaTeX/template решают **как** типографически рендерить уже собранные данные.

Практическое правило:

- Если изменение касается валидаций, выбора источников, оркестрации и post-processing — это builder.
- Если изменение касается макросов, гарнитур, геометрии, титульного блока и визуальной семантики — это LaTeX/template.

## 5. Reference examples

- Секционный сценарий: `issues/example-sectioned-bibliography-canon-horror/`.
- Обычный сценарий: `issues/example-global-bibliography-minimal/`.

Эти примеры используются как базовые сценарии проверки границ слоёв.

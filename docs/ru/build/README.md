# Build Documentation Map (RU)

Language versions: [EN](../../en/build/README.md) | **RU** | [UK](../../uk/build/README.md) | [BE](../../be/build/README.md)

Этот раздел объясняет, как пайплайн формирует PDF-артефакт из входного Markdown, метаданных и TeX-слоёв.

## Состав раздела

- `build-flow.md` — пошаговый сценарий сборки: входы, промежуточные артефакты и финальный PDF.
- `bibliography-modes.md` — два режима библиографии (глобальный и секционный) и их влияние на пост-обработку.
- `failure-modes.md` — типовые отказы, симптомы, порядок диагностики и failure modes совместимости с Pandoc.

## Быстрый маршрут чтения

1. Сначала прочитайте `build-flow.md`, чтобы увидеть полный оркестрационный поток.
2. Затем `bibliography-modes.md`, если меняете ссылки, секции или стиль цитирования.
3. Держите `failure-modes.md` как оперативный справочник при инцидентах.

## Связанные документы

- `../architecture/overview.md` — верхнеуровневая схема и границы ответственности.
- `../builder/internal-architecture.md` — внутренняя реализация утилиты сборки.
- `../templates/layers.md` — роли TeX-слоёв и точек расширения.

## Regression smoke fixtures

- `../../issues/regression/pandoc-compatibility-smoke/` — проверяет fenced code blocks, перенос длинных строк кода, path-like inline code, Markdown blockquotes, captionless tables и task-list checkboxes, если доступны Pandoc и XeLaTeX.

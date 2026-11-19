# Документація конвеєра (UK)

Мовні версії: [EN](../en/README.md) | [RU](../ru/README.md) | **UK** | [BE](../be/README.md)

Каталог містить основну інженерну документацію репозиторію.

## 1. Вступ та архітектура

- `architecture/overview.md` — призначення, область, загальна будова й потік.
- `architecture/layers-and-boundaries.md` — межі складача та шару LaTeX.
- `architecture/risks-and-fragility.md` — крихкі місця, інваріанти та ознаки порушення контрактів.

## 2. Складання

- `build/README.md` — карта документації складання.
- `build/build-flow.md` — повна послідовність і проміжні артефакти.
- `build/bibliography-modes.md` — загальна та посекційна бібліографія, післяобробка.
- `build/failure-modes.md` — поширені відмови й діагностика.

## 3. Утиліта складання

- `builder/internal-architecture.md` — класи, методи, оркестрація та контракти.
- `builder/contracts-and-invariants.md` — обмеження, які не можна порушувати.

## 4. Шаблони й шари TeX

- `templates/layers.md` — поділ `core / journal wrapper / brand layer / pandoc template`.
- `templates/metadata-contract.md` — ключі метаданих і межі відповідальності.

## 5. Обґрунтування проєктування

- `narrative/why-this-pipeline.md` — причини вибору архітектури.
- `narrative/bibliography-philosophy.md` — бібліографія та поділ на секції.
- `narrative/fonts-philosophy.md` — шрифти й відтворюваність.
- `narrative/metadata-philosophy.md` — метадані й контракти.

## 6. Експлуатація

- `operations/software-versions.md` — закріплені й рекомендовані версії, ризики оновлення.

## 7. Розробка

- `development/source-style.md` — організація джерел, коментарів і порожніх рядків `.tex`, `.cls` та `.sty`.

## 8. Опорні приклади

- `issues/example-sectioned-bibliography-canon-horror/` — основний приклад **посекційної** бібліографії.
- `issues/example-global-bibliography-minimal/` — основний приклад **загальної** бібліографії.
- `issues/regression/citation-links/` — регресійні фікстури бібліографічних посилань.
- `issues/regression/doi-metadata-fallback/` — фікстури резервних ключів DOI.
- `issues/regression/pandoc-compatibility-smoke/` — smoke-фікстура блоків коду, таблиць без підпису та списків завдань Pandoc.

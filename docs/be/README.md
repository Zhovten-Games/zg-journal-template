# Дакументацыя канвеера (BE)

Моўныя версіі: [EN](../en/README.md) | [RU](../ru/README.md) | [UK](../uk/README.md) | **BE**

Каталог змяшчае асноўную інжынерную дакументацыю рэпазіторыя.

## 1. Уступ і архітэктура

- `architecture/overview.md` — прызначэнне, вобласць, агульнае ўладкаванне і паток.
- `architecture/layers-and-boundaries.md` — межы зборшчыка і пласта LaTeX.
- `architecture/risks-and-fragility.md` — крохкія месцы, інварыянты і прыкметы парушэння кантрактаў.

## 2. Зборка

- `build/README.md` — карта дакументацыі зборкі.
- `build/build-flow.md` — поўная паслядоўнасць і прамежкавыя артэфакты.
- `build/bibliography-modes.md` — агульная і пасекцыйная бібліяграфія, пасляапрацоўка.
- `build/failure-modes.md` — распаўсюджаныя адмовы і дыягностыка.

## 3. Утыліта зборкі

- `builder/internal-architecture.md` — класы, метады, аркестрацыя і кантракты.
- `builder/contracts-and-invariants.md` — абмежаванні, якія нельга парушаць.

## 4. Шаблоны і пласты TeX

- `templates/layers.md` — падзел `core / journal wrapper / brand layer / pandoc template`.
- `templates/metadata-contract.md` — ключы метаданых і межы адказнасці.

## 5. Абгрунтаванне праектавання

- `narrative/why-this-pipeline.md` — прычыны выбару архітэктуры.
- `narrative/bibliography-philosophy.md` — бібліяграфія і падзел на секцыі.
- `narrative/fonts-philosophy.md` — шрыфты і ўзнаўляльнасць.
- `narrative/metadata-philosophy.md` — метаданыя і кантракты.

## 6. Эксплуатацыя

- `operations/software-versions.md` — замацаваныя і рэкамендаваныя версіі, рызыкі абнаўлення.

## 7. Распрацоўка

- `development/source-style.md` — арганізацыя зыходнікаў, каментарыяў і пустых радкоў `.tex`, `.cls` і `.sty`.

## 8. Апорныя прыклады

- `issues/example-sectioned-bibliography-canon-horror/` — асноўны прыклад **пасекцыйнай** бібліяграфіі.
- `issues/example-global-bibliography-minimal/` — асноўны прыклад **агульнай** бібліяграфіі.
- `issues/regression/citation-links/` — рэгрэсійныя фікстуры спасылак бібліяграфіі.
- `issues/regression/doi-metadata-fallback/` — фікстуры запасных ключоў DOI.
- `issues/regression/pandoc-compatibility-smoke/` — smoke-фікстура блокаў кода, табліц без подпісу і спісаў задач Pandoc.

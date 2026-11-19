# Кантракты і інварыянты зборшчыка

## 1. Знешнія кантракты CLI

- `-IssueDir`, `-InputMd`, `-OutputName` праходзяць строгую валідацыю назваў шляхоў.
- `pandoc`, `xelatex`, `pandoc-crossref` даступныя ў `PATH`.
- Любая памылка знешняй каманды неадкладна спыняе працу.
- LaTeX-зборкі патрабуюць `utilities/journal-builder/filters/zg-breakable-inline-paths.lua`; зборшчык правярае яго і яўна перадае Pandoc.

## 2. Кантракты метаданых

- Мінімум — сапраўдны блок аўтара і непустая анатацыя.
- Аўтары задаюцца ў Markdown або `<IssueDir>/authors.yml|authors.yaml`, альбо праз `-AuthorsConfig`.
- Анатацыя — `zg_abstract`, запасны сумяшчальны ключ — `abstract`.
- Адсутныя або пустыя абавязковыя метаданыя адхіляюцца да Pandoc і XeLaTeX.
- `zg_unicode_font_groups` прымае толькі радкі, якія пачынаюцца з `\newfontfamily`.
- `zg_unicode_fallback_template` — імя файла з `template/fallback/`.
- У пасекцыйным рэжыме `zg_bibliography_sections[*].bibliography` уваходзіць у `bibliography:`.

## 3. Бібліяграфічныя кантракты

Агульны рэжым выкарыстоўвае стандартны citeproc. Пасекцыйны найперш стварае агульны блок, затым замяняе яго. Мэта замены — апошні `CSLReferences`.

## 4. Брэндавыя кантракты

Прыярытэт канфігурацыі ад вышэйшага да ніжэйшага:

1. `-BrandConfig`.
2. `<IssueDir>/brand.yaml|brand.yml`.
3. `<BrandProfileDir>/brand.yaml|brand.yml`.
4. `template/branding/default/brand.default.yml`.

Развязанне шляхоў актываў таксама мае фіксаваны ланцуг і ўваходзіць у кантракт.

## 5. Інварыянты суправаджэння

Пасля любой змены зборшчыка правярайце:

1. `issues/example-global-bibliography-minimal/`.
2. `issues/example-sectioned-bibliography-canon-horror/`.
3. `issues/regression/citation-links/`.
4. `issues/regression/doi-metadata-fallback/`.
5. `issues/regression/pandoc-compatibility-smoke/`.

# Контракти й інваріанти складача

## 1. Зовнішні контракти CLI

- `-IssueDir`, `-InputMd`, `-OutputName` проходять строгу валідацію назв шляхів.
- `pandoc`, `xelatex`, `pandoc-crossref` доступні в `PATH`.
- Будь-яка помилка зовнішньої команди негайно зупиняє роботу.
- LaTeX-складання потребують `utilities/journal-builder/filters/zg-breakable-inline-paths.lua`; складач перевіряє його й явно передає Pandoc.

## 2. Контракти метаданих

- Мінімум — чинний блок автора й непорожня анотація.
- Автори задаються в Markdown або `<IssueDir>/authors.yml|authors.yaml`, або через `-AuthorsConfig`.
- Анотація — `zg_abstract`, резервний сумісний ключ — `abstract`.
- Відсутні чи порожні обов'язкові метадані відхиляються до Pandoc і XeLaTeX.
- `zg_unicode_font_groups` приймає лише рядки, що починаються з `\newfontfamily`.
- `zg_unicode_fallback_template` — ім'я файла з `template/fallback/`.
- У посекційному режимі `zg_bibliography_sections[*].bibliography` входить до `bibliography:`.

## 3. Бібліографічні контракти

Загальний режим використовує стандартний citeproc. Посекційний спочатку створює загальний блок, потім замінює його. Мета заміни — останній `CSLReferences`.

## 4. Брендові контракти

Пріоритет конфігурації від найвищого до найнижчого:

1. `-BrandConfig`.
2. `<IssueDir>/brand.yaml|brand.yml`.
3. `<BrandProfileDir>/brand.yaml|brand.yml`.
4. `template/branding/default/brand.default.yml`.

Розв'язання шляхів активів також має фіксований ланцюг і входить до контракту.

## 5. Інваріанти супроводу

Після будь-якої зміни складача перевіряйте:

1. `issues/example-global-bibliography-minimal/`.
2. `issues/example-sectioned-bibliography-canon-horror/`.
3. `issues/regression/citation-links/`.
4. `issues/regression/doi-metadata-fallback/`.
5. `issues/regression/pandoc-compatibility-smoke/`.

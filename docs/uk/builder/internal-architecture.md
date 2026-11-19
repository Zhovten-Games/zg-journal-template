# Внутрішня архітектура утиліти складання

Реалізація: `utilities/journal-builder/builder.ps1`.

## 1. Основні області

- **Оркестрація:** порядок, зовнішні команди, очищення.
- **Валідація метаданих:** автори, бібліографія, Unicode.
- **Підключення AST-фільтра Pandoc:** перевіряє й передає обов'язковий фільтр шляхів до отримання TeX.
- **Бібліографічна обробка:** посекційний рендеринг і заміна загального CSL-блока.
- **Післяобробка:** заміна бібліографії в TeX та очищення тимчасових артефактів.
- **Налаштування середовища:** шрифтове середовище XeLaTeX.

## 2. Класи й відповідальність

### 2.1. Журнал і команди

- `BuildLogger` — єдиний журнал файла й консолі.
- `ExternalCommandRunner` — зовнішні команди із захопленням виводу й строгими кодами виходу.

### 2.2. Попередня перевірка й політики

- `ToolchainPreflightChecker` — обов'язкові CLI-інструменти.
- `FilesystemPathNamingPolicyValidator` — строга політика шляхів і назв.
- `TemplateLayoutChecker` — обов'язкова будова шаблону.
- `TemplateFileResolver` — канонічний `ZGtemplate_pandoc.tex` і резервні шаблони.

### 2.3. Метадані й бібліографія

- `PandocMetadataReader` — читання метаданих Markdown.
- `MetadataPreflightValidator` — автори, секції та контракт Unicode.
- `BibliographyConfigResolver` — вибір конфігурації нормалізації.
- `BibliographyDateNormalizer` — нормалізація сезонних частин дат CSL JSON.

### 2.4. Контракт бренду

- `BrandConfigurationResolver` — вибір конфігурації й каталогу активів за пріоритетом.
- `BrandContractValidator` — обов'язкові активи та відповідність контракту.

### 2.5. Посекційна бібліографія й післяобробка

`SectionedBibliographyRenderer` відображає бібліографію секцій у LaTeX, очищує тимчасові файли й замінює загальний блок у `.tex`.

### 2.6. Середовище XeLaTeX

`XeLatexRuntimeConfigurator` налаштовує `OSFONTDIR`/fontconfig для локальних шрифтів і відновлює середовище.

### 2.7. AST-фільтри Pandoc

`utilities/journal-builder/filters/zg-breakable-inline-paths.lua` розпізнає шляхоподібний внутрішньорядковий код і створює переносний LaTeX-шлях. Складач перевіряє наявність фільтра й явно передає його Pandoc. Звичайний внутрішньорядковий код залишається незмінним.

## 3. Методи публічних меж

- `BuildLogger`: `Info`, `Warning`, `Error`, `CommandOutput`.
- `ExternalCommandRunner`: `Run`, `RunAndCapture`.
- `ToolchainPreflightChecker`: `ValidateRequiredCommands`.
- `FilesystemPathNamingPolicyValidator`: `ValidatePathNamingPolicy`.
- `XeLatexRuntimeConfigurator`: `Prepare`, `Restore`.
- `BibliographyDateNormalizer`: `NormalizeFile`.
- `PandocMetadataReader`: `Read`.
- `SectionedBibliographyRenderer`: `RenderSectionedBibliographyLatex`, `ReplaceGlobalBibliographyBlockInTex`, `CleanupTemporaryFiles`.
- `MetadataPreflightValidator`: `ValidateUnicodeFontGroups`, `ValidateRequiredAuthor`, `ValidateFallbackTemplate`, `ValidateBibliographySectionsAgainstBibliographyList`.
- `BibliographyConfigResolver`: `Resolve`.
- `TemplateLayoutChecker`: `Validate`.
- `TemplateFileResolver`: `ResolvePandocTemplate`.
- `BrandConfigurationResolver`: `Resolve`.
- `BrandContractValidator`: `Validate`.

## 4. Найчутливіші частини

1. `ReplaceGlobalBibliographyBlockInTex` ламається за зміни структури CSL.
2. Контракт `zg_bibliography_sections` і `bibliography:`: порушення псує секції.
3. Шрифтове середовище `OSFONTDIR` та ізольований fontconfig може створювати машинозалежний результат.
4. Зміна пріоритету брендового вибору може змінити брендинг PDF.

## 5. Непорушні контракти

Строго обробляти коди виходу; не пригнічувати загальний бібліографічний блок до заміни; список секцій повинен бути підмножиною загальної `bibliography`; імена шаблонів і резервних файлів розв'язуються в передбачуваному корені шаблону.

Див. `contracts-and-invariants.md`.

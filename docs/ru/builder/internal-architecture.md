# Утилита сборки: внутренняя архитектура

Файл реализации: `utilities/journal-builder/builder.ps1`.

## 1. Роли крупных блоков

- **Orchestration**: последовательность сборки, запуск внешних команд, cleanup.
- **Metadata validation**: проверка author/bibliography/unicode metadata.
- **Подключение Pandoc AST compatibility filters**: валидация и передача обязательного inline-path-фильтра до генерации TeX.
- **Bibliography processing**: sectioned rendering + замена глобального CSL блока.
- **Post-processing**: замена bibliography в TeX и удаление временных артефактов.
- **Environment/runtime setup**: настройка font runtime для XeLaTeX.

## 2. Классы и назначение

### 2.1 Логирование и запуск команд

- `BuildLogger` — единый лог в файл + консоль.
- `ExternalCommandRunner` — запуск внешних команд с capture output и strict exit-code.

### 2.2 Preflight и policy

- `ToolchainPreflightChecker` — проверка обязательных CLI инструментов.
- `FilesystemPathNamingPolicyValidator` — строгая policy для путей/имён.
- `TemplateLayoutChecker` — проверка обязательной структуры template layout.
- `TemplateFileResolver` — резолв канонического template (`ZGtemplate_pandoc.tex`) и fallback.

### 2.3 Metadata/Bibliography

- `PandocMetadataReader` — чтение metadata из markdown.
- `MetadataPreflightValidator` — валидации метаданных (author, sections, unicode contract).
- `BibliographyConfigResolver` — выбор bibliography config для normalization режима.
- `BibliographyDateNormalizer` — нормализация season-based date-parts в CSL JSON.

### 2.4 Brand contract

- `BrandConfigurationResolver` — выбирает brand config и brand assets dir по цепочке приоритетов.
- `BrandContractValidator` — проверяет required asset files и contract соблюдение.

### 2.5 Sectioned bibliography/post-process

- `SectionedBibliographyRenderer`:
  - рендер section bibliography LaTeX;
  - очистка временных файлов;
  - замена глобального bibliography block в `.tex`.

### 2.6 Runtime for XeLaTeX

- `XeLatexRuntimeConfigurator` — настраивает `OSFONTDIR`/fontconfig на project-local fonts и восстанавливает окружение.

### 2.7 Pandoc AST compatibility filters

- `utilities/journal-builder/filters/zg-breakable-inline-paths.lua` распознаёт path-like inline code и формирует переносимый LaTeX-рендер путей.
- Builder проверяет наличие фильтра и явно передаёт его Pandoc.
- Обычный inline code остаётся без изменений.

## 3. Методы (публичные контуры)

Ключевые методы классов:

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

## 4. Наиболее чувствительные части

1. `ReplaceGlobalBibliographyBlockInTex` — ломается при дрейфе структуры CSL блока.
2. Contract `zg_bibliography_sections` vs `bibliography:` — нарушение приводит к неверному section output.
3. Font runtime (`OSFONTDIR` + isolated fontconfig) — может вести к machine-dependent rendering.
4. Brand resolver precedence — невинная перестановка приоритетов меняет итоговый бренд в PDF.

## 5. Контракты, которые нельзя нарушать

- Strict exit-code policy внешних команд.
- Нельзя отключать глобальный bibliography block до section replacement.
- Список section bibliography обязан быть подмножеством глобального `bibliography`.
- Шаблон и fallback имена должны резолвиться в предсказуемой структуре template root.

См. также: `contracts-and-invariants.md`.

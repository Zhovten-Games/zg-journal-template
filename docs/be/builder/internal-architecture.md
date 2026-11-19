# Унутраная архітэктура ўтыліты зборкі

Рэалізацыя: `utilities/journal-builder/builder.ps1`.

## 1. Асноўныя вобласці

- **Аркестрацыя:** парадак, знешнія каманды, ачыстка.
- **Валідацыя метаданых:** аўтары, бібліяграфія, Unicode.
- **Падключэнне AST-фільтра Pandoc:** правярае і перадае абавязковы фільтр шляхоў да атрымання TeX.
- **Бібліяграфічная апрацоўка:** пасекцыйны рэндэрынг і замена агульнага CSL-блока.
- **Пасляапрацоўка:** замена бібліяграфіі ў TeX і ачыстка часовых артэфактаў.
- **Наладжванне асяроддзя:** шрыфтавае асяроддзе XeLaTeX.

## 2. Класы і адказнасць

### 2.1. Журнал і каманды

- `BuildLogger` — адзіны журнал файла і кансолі.
- `ExternalCommandRunner` — знешнія каманды з захопам вываду і строгімі кодамі выхаду.

### 2.2. Папярэдняя праверка і палітыкі

- `ToolchainPreflightChecker` — абавязковыя CLI-інструменты.
- `FilesystemPathNamingPolicyValidator` — строгая палітыка шляхоў і назваў.
- `TemplateLayoutChecker` — абавязковае ўладкаванне шаблону.
- `TemplateFileResolver` — кананічны `ZGtemplate_pandoc.tex` і запасныя шаблоны.

### 2.3. Метаданыя і бібліяграфія

- `PandocMetadataReader` — чытанне метаданых Markdown.
- `MetadataPreflightValidator` — аўтары, секцыі і кантракт Unicode.
- `BibliographyConfigResolver` — выбар канфігурацыі нармалізацыі.
- `BibliographyDateNormalizer` — нармалізацыя сезонных частак дат CSL JSON.

### 2.4. Кантракт брэнда

- `BrandConfigurationResolver` — выбар канфігурацыі і каталога актываў паводле прыярытэту.
- `BrandContractValidator` — абавязковыя актывы і адпаведнасць кантракту.

### 2.5. Пасекцыйная бібліяграфія і пасляапрацоўка

`SectionedBibliographyRenderer` адлюстроўвае бібліяграфію секцый у LaTeX, ачышчае часовыя файлы і замяняе агульны блок у `.tex`.

### 2.6. Асяроддзе XeLaTeX

`XeLatexRuntimeConfigurator` наладжвае `OSFONTDIR`/fontconfig для лакальных шрыфтоў і аднаўляе асяроддзе.

### 2.7. AST-фільтры Pandoc

`utilities/journal-builder/filters/zg-breakable-inline-paths.lua` распазнае шляхападобны ўнутрырадковы код і стварае пераносны LaTeX-шлях. Зборшчык правярае існаванне фільтра і яўна перадае яго Pandoc. Звычайны ўнутрырадковы код застаецца нязменным.

## 3. Метады публічных межаў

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

## 4. Найбольш адчувальныя часткі

1. `ReplaceGlobalBibliographyBlockInTex` ламаецца пры змене структуры CSL.
2. Кантракт `zg_bibliography_sections` і `bibliography:`: парушэнне псуе секцыі.
3. Шрыфтавае асяроддзе `OSFONTDIR` і ізаляваны fontconfig можа ствараць машыназалежны вынік.
4. Змена прыярытэту брэндавага выбару можа змяніць брэндынг PDF.

## 5. Непарушныя кантракты

Строга апрацоўваць коды выхаду; не падаўляць агульны бібліяграфічны блок да замены; спіс секцый павінен быць падмноствам агульнай `bibliography`; імёны шаблонаў і запасных файлаў развязваюцца ў прадказальным корані шаблону.

Гл. `contracts-and-invariants.md`.

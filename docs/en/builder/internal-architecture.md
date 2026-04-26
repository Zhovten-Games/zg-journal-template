# Build utility: internal architecture

Implementation file: `utilities/journal-builder/builder.ps1`.

## 1. Major block roles

- **Orchestration**: build order, external command execution, cleanup.
- **Metadata validation**: validation of author/bibliography/unicode metadata.
- **Bibliography processing**: sectioned rendering + global CSL block replacement.
- **Post-processing**: bibliography replacement in TeX and temporary artifact cleanup.
- **Environment/runtime setup**: font runtime setup for XeLaTeX.

## 2. Classes and responsibilities

### 2.1 Logging and command execution

- `BuildLogger` — unified logging to file + console.
- `ExternalCommandRunner` — external command execution with output capture and strict exit-code handling.

### 2.2 Preflight and policy

- `ToolchainPreflightChecker` — required CLI tool checks.
- `FilesystemPathNamingPolicyValidator` — strict path/name policy.
- `TemplateLayoutChecker` — required template layout checks.
- `TemplateFileResolver` — canonical template (`ZGtemplate_pandoc.tex`) and fallback resolution.

### 2.3 Metadata/Bibliography

- `PandocMetadataReader` — reads metadata from markdown.
- `MetadataPreflightValidator` — metadata validations (author, sections, unicode contract).
- `BibliographyConfigResolver` — bibliography config selection for normalization mode.
- `BibliographyDateNormalizer` — season-based date-part normalization in CSL JSON.

### 2.4 Brand contract

- `BrandConfigurationResolver` — selects brand config and brand assets directory by priority chain.
- `BrandContractValidator` — validates required asset files and contract compliance.

### 2.5 Sectioned bibliography/post-process

- `SectionedBibliographyRenderer`:
  - renders section bibliography LaTeX;
  - cleans temporary files;
  - replaces global bibliography block in `.tex`.

### 2.6 Runtime for XeLaTeX

- `XeLatexRuntimeConfigurator` — configures `OSFONTDIR`/fontconfig for project-local fonts and restores environment.

## 3. Methods (public contours)

Key class methods:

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

## 4. Most sensitive parts

1. `ReplaceGlobalBibliographyBlockInTex` — breaks if CSL block structure drifts.
2. Contract between `zg_bibliography_sections` and `bibliography:` — violations cause invalid section output.
3. Font runtime (`OSFONTDIR` + isolated fontconfig) — can cause machine-dependent rendering.
4. Brand resolver priority — harmless-looking order changes can alter final PDF branding.

## 5. Non-breakable contracts

- Strict exit-code policy for external commands.
- Do not suppress global bibliography block before section replacement.
- Section bibliography list must be a subset of global `bibliography`.
- Template and fallback names must resolve within predictable template-root structure.

See also: `contracts-and-invariants.md`.

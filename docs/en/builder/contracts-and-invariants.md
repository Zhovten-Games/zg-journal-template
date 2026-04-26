# Build utility contracts and invariants

## 1. External CLI contracts

- `-IssueDir`, `-InputMd`, `-OutputName` pass strict path-naming validation.
- `pandoc`, `xelatex`, `pandoc-crossref` must be available in `PATH`.
- Any external command error triggers fail-fast termination.

## 2. Metadata contracts

- At minimum, a valid author block is required.
- Author metadata can be provided inline in article Markdown or in `<IssueDir>/authors.yml|authors.yaml` (or `-AuthorsConfig`).
- `zg_unicode_font_groups` accepts only strings starting with `\newfontfamily`.
- `zg_unicode_fallback_template` must be a file name from `template/fallback/`.
- In sectioned mode, `zg_bibliography_sections[*].bibliography` must be included in `bibliography:`.

## 3. Bibliography contracts

- In global mode, bibliography is rendered by standard citeproc flow.
- In sectioned mode, a global bibliography block is generated first and replaced later.
- Replacement targets the last `CSLReferences` block.

## 4. Branding contracts

Brand config source priority (highest -> lowest):

1. `-BrandConfig`
2. `<IssueDir>/brand.yaml|brand.yml`
3. `<BrandProfileDir>/brand.yaml|brand.yml`
4. `template/branding/default/brand.default.yml`

Asset-path resolution also follows a fixed chain and is part of the contract.

## 5. Maintenance invariants

For any builder change, always validate:

1. `issues/example-global-bibliography-minimal/`
2. `issues/example-sectioned-bibliography-canon-horror/`
3. `issues/regression/citation-links/`
4. `issues/regression/doi-metadata-fallback/`

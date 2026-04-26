# Metadata: philosophy and contracts

## 1. Why metadata is a contract

In this project, YAML front matter is not free-form notes but a formal contract between:

- markdown author;
- builder;
- template/TeX layers.

## 2. Why `zg_*` namespace exists

`zg_*` keys separate the project-specific model from generic Pandoc keys.

This provides:

- explicit responsibility boundaries;
- predictable schema evolution;
- backward compatibility (through limited fallback keys).

## 3. Why legacy fallback keys remain

Example: `zg_doi > doi > DOI`.

This is a compromise between:

- the new canonical schema;
- already existing content.

Important: fallback remains for compatibility, but future evolution should go through `zg_*`.

## 4. Why metadata validation is strict

Loose metadata quickly causes silent failures: PDF is generated, but semantic blocks are lost.

Strict validation is required to surface errors before final compilation.

## 5. Practical references

- sectioned metadata case: `issues/example-sectioned-bibliography-canon-horror/01-Язык как заражение - медиальная коммуникация как механизм поражения/01-Язык как заражение - медиальная коммуникация как механизм поражения.md`
- global metadata case: `issues/example-global-bibliography-minimal/article.md`

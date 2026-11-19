# Pipeline Documentation (EN)

Language versions: **EN** | [RU](../ru/README.md) | [UK](../uk/README.md) | [BE](../be/README.md)

This directory contains the main engineering documentation for the repository.

## 1. Introduction and architecture

- `architecture/overview.md` — purpose, scope, high-level layout, and overall flow.
- `architecture/layers-and-boundaries.md` — boundaries between the builder layer and the LaTeX layer.
- `architecture/risks-and-fragility.md` — fragile areas, invariants, and contract-break symptoms.

## 2. Build

- `build/README.md` — build documentation map.
- `build/build-flow.md` — full build sequence and intermediate artifacts.
- `build/bibliography-modes.md` — global vs sectioned bibliography and post-processing.
- `build/failure-modes.md` — common failure points and diagnostics.

## 3. Build utility

- `builder/internal-architecture.md` — classes, methods, orchestration, and contracts.
- `builder/contracts-and-invariants.md` — constraints that must not be broken.

## 4. Templates and TeX layers

- `templates/layers.md` — why `core / journal wrapper / brand layer / pandoc template` are separated.
- `templates/metadata-contract.md` — metadata keys and responsibility boundaries.

## 5. Design rationale

- `narrative/why-this-pipeline.md` — why this architecture is structured this way.
- `narrative/bibliography-philosophy.md` — bibliography and sectioning philosophy.
- `narrative/fonts-philosophy.md` — font and reproducibility philosophy.
- `narrative/metadata-philosophy.md` — metadata and contract philosophy.

## 6. Operations

- `operations/software-versions.md` — pinned/recommended software versions and upgrade risks.

## 7. Development

- `development/source-style.md` — source organization and comment/blank-line rules for `.tex`, `.cls`, and `.sty` files.

## 8. Reference examples

- `issues/example-sectioned-bibliography-canon-horror/` — primary **sectioned** bibliography example.
- `issues/example-global-bibliography-minimal/` — primary **global** bibliography example.
- `issues/regression/citation-links/` — regression fixtures for bibliography links.
- `issues/regression/doi-metadata-fallback/` — regression fixtures for DOI metadata fallback.
- `issues/regression/pandoc-compatibility-smoke/` — smoke fixture for Pandoc code blocks, captionless tables, and task lists.

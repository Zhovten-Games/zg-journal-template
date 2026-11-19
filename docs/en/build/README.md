# Build Documentation Map (EN)

Language versions: **EN** | [RU](../../ru/build/README.md) | [UK](../../uk/build/README.md) | [BE](../../be/build/README.md)

This section explains how the pipeline produces a PDF artifact from Markdown input, metadata, and TeX layers.

## Section contents

- `build-flow.md` — step-by-step build scenario: inputs, intermediate artifacts, and final PDF.
- `bibliography-modes.md` — two bibliography modes (global and sectioned) and their post-processing implications.
- `failure-modes.md` — typical failures, symptoms, diagnosis order, and Pandoc compatibility failure modes.

## Quick reading path

1. Start with `build-flow.md` to understand the orchestration sequence.
2. Continue with `bibliography-modes.md` when working with citations or section logic.
3. Keep `failure-modes.md` as an operational troubleshooting playbook.

## Related documents

- `../architecture/overview.md` — high-level layout and responsibility boundaries.
- `../builder/internal-architecture.md` — internal implementation of the build utility.
- `../templates/layers.md` — TeX layer roles and extension points.

## Regression smoke fixtures

- `../../issues/regression/pandoc-compatibility-smoke/` — validates fenced code blocks, long code-line wrapping, path-like inline code, Markdown blockquotes, captionless tables, and task-list checkboxes when Pandoc and XeLaTeX are available.

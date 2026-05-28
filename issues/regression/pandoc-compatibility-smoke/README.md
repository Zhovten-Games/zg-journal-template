# Pandoc compatibility smoke fixture

This fixture covers template-owned compatibility for ordinary Pandoc output:

- fenced Markdown code blocks and Pandoc highlighting macros;
- captionless Markdown tables converted to `longtable`;
- GitHub-style task-list checkboxes.

## Run

```bash
./validate_pandoc_compatibility_smoke.sh
```

The script builds into a temporary directory and does not vendor generated artifacts into the repository.

## Acceptance checks

- no `Environment Shaded undefined`;
- no `No counter 'none' defined`;
- no `Undefined control sequence \boxtimes`;
- PDF output is produced when Pandoc and XeLaTeX are available.

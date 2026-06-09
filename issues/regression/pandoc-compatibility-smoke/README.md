# Pandoc compatibility smoke fixture

This fixture covers template-owned compatibility for ordinary Pandoc output:

* fenced Markdown code blocks and Pandoc highlighting macros;
* controlled wrapping of long fenced-code lines;
* breakable rendering of path-like inline code through the journal-builder Lua filter;
* preservation of ordinary inline code;
* distinct brand-level rendering for Markdown blockquotes;
* captionless Markdown tables converted to `longtable`;
* GitHub-style task-list checkboxes.

## Run

```bash
./validate_pandoc_compatibility_smoke.sh
```

The script builds into a temporary directory and does not vendor generated artifacts into the repository.

## Acceptance checks

* no `Environment Shaded undefined`;
* no `No counter 'none' defined`;
* no `Undefined control sequence`;
* no `Overfull \hbox`;
* PDF output is produced when Pandoc and XeLaTeX are available.

## Visual checks

Open the generated PDF when content-block rendering changes:

* path-like inline code wraps within the available text width;
* long fenced-code lines remain inside the shaded code-block container;
* ordinary inline code remains visually distinct and is not treated as a path;
* Markdown blockquotes remain visually distinct from fenced code blocks.

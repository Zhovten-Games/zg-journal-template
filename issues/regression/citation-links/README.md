# Citation links regression fixture

This fixture validates clickable author-year citation links for both bibliography modes:

1. Global bibliography (`bibliography` only)
2. Sectioned bibliography (`zg_bibliography_sections` + marker insertion)

## Run

```bash
./validate_citation_links.sh
```

## What is validated

- With `link-citations: true`, inline citations emit `\hyperlink{ref-...}` in TeX.
- Bibliography entries emit item-level `\hypertarget{ref-...}{}` anchors.
- Sectioned mode keeps citation hyperlinks and record-level anchors.
- Sectioned mode with `link-citations: false` does not emit citation hyperlinks.
- Sectioned mode does not rely on a single `\label{refs}` target.
- A document without citations still renders successfully.

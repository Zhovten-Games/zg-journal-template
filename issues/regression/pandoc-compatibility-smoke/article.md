---
title: "Pandoc Compatibility Smoke Test"
shortertitle: "Pandoc Smoke"
zg_authors:
  - name: "Zhovten Games"
    affiliation: "Template Test"
abstract: |
  Smoke test for Pandoc code blocks, path-like inline code, blockquotes, tables, and task lists.
keywords: "template, pandoc, code blocks, paths, blockquotes, tables, task lists"
---

# Pandoc compatibility smoke test

## Ordinary code block

```powershell
Get-ChildItem .\template
```

## Breakable inline path

The following path-like inline-code fragment must remain monospaced but wrap within the available text width:

`02-Literate-Companion-Implementations/methodology/extensions/primes-example/generated/artifacts/reproducible-build-output/`

## Long fenced-code line

The following fenced-code line must remain inside the shaded code-block container without extending beyond the right margin:

```text
This intentionally long code-block line validates controlled wrapping inside the shaded container without overflowing beyond the available text width of the PDF page.
```

## Markdown blockquote

The following quotation must use the quotation style rather than the fenced-code style:

> This blockquote validates the distinct brand-level quotation style: serif italic text, a light background, and a subdued neutral left rule.

## Ordinary inline code

The following fragment must remain ordinary inline code rather than being treated as a filesystem path:

`std::vector<int>`

## Captionless table

| name  | declaration line | initial value | mutation lines | read lines | status            |
| ----- | ---------------: | ------------- | -------------- | ---------- | ----------------- |
| left  |                1 | false         | 62             | 53, 56     | declared-and-used |
| right |                2 | false         | 100            | 53, 57     | declared-and-used |

## Task list

* [x] checked item
* [ ] unchecked item

---
title: "Pandoc Compatibility Smoke Test"
shortertitle: "Pandoc Smoke"
zg_authors:
  - name: "Zhovten Games"
    affiliation: "Template Test"
abstract: |
  Smoke test for Pandoc code blocks, tables, and task lists.
keywords: "template, pandoc, code blocks, tables, task lists"
---

# Pandoc compatibility smoke test

## Code block

```powershell
Get-ChildItem .\template
```

## Captionless table

| name  | declaration line | initial value | mutation lines | read lines | status            |
| ----- | ---------------: | ------------- | -------------- | ---------- | ----------------- |
| left  |                1 | false         | 62             | 53, 56     | declared-and-used |
| right |                2 | false         | 100            | 53, 57     | declared-and-used |

## Task list

* [x] checked item
* [ ] unchecked item

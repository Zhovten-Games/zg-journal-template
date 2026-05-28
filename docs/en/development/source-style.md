# Source Style for TeX Template Files

This guide documents the preferred source organization for `.tex`, `.cls`, and `.sty` files in this repository.

## 1. Section banners

Use major section banners for large responsibility zones:

```tex
%----------------------------------------------------------------------------------------
%   PANDOC COMPATIBILITY
%----------------------------------------------------------------------------------------
```

A banner is appropriate when a reader can treat the following block as a distinct layer or responsibility, such as class configuration, article metadata mapping, Pandoc compatibility, typography setup, optional CJK support, or branding defaults. Do not add banners just to split a short sequence of closely related commands.

## 2. Local comments

Use compact local comments for small logical groups inside a section:

```tex
% Pandoc tables
% Pandoc task lists
% Brand metadata aliases
```

Keep comments close to the code they explain. Compatibility comments should name the Pandoc or LaTeX behavior being handled and, when practical, the failure mode that the block prevents.

## 3. Blank lines

- Use one blank line between related micro-blocks.
- Use two blank lines before major section banners.
- Do not use more than two blank lines in a row.
- Keep `\makeatletter` / `\makeatother` blocks tight and local to the commands that require internal LaTeX names.

## 4. Responsibility boundaries

- Pandoc-specific compatibility belongs in `template/ZGtemplate_pandoc.tex`.
- Generic LaTeX class behavior belongs in `.cls` files, especially `ZGCoreArticle_2026.cls`.
- The journal wrapper should remain thin in `ZGJournalArticle_2026.cls`.
- Reusable package and branding behavior belongs in `.sty` files, especially `ZGBrandLayer.sty`.
- `.cls` and `.sty` files should use the same section-banner, local-comment, and blank-line conventions as the Pandoc template.

Do not move Pandoc-generated-output fixes into the class or brand layer unless a fix becomes genuinely generic template infrastructure. Ordinary Pandoc output should not require downstream article-specific workarounds for standard fenced code blocks, captionless tables, task lists, citations, or image scaling.

## 5. Compatibility documentation rule

When adding a compatibility fix, document the failure mode near the code and in build documentation. For example, a Pandoc code-highlighting fix should state that it prevents `Environment Shaded undefined`, and a captionless longtable fix should state that it prevents `No counter 'none' defined`.

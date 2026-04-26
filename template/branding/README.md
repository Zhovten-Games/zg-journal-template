# Branding profiles layout

This directory defines a clear place for journal visual styles.

## Structure

- `default/brand.default.yml` — fallback branding metadata used automatically.
- `default/LogoZG.png` — default logo asset referenced by fallback brand config.

## Recommended article-local layout

For each article (issue directory), copy
`template/branding/default/brand.default.yml` to:

- `<IssueDir>/brand.yml`

Optional assets for that article:

- `<IssueDir>/brand/assets/`

Builder lookup order is documented in the main `README.md`.

Practical contract:

1. Normal: article-local `brand.yml` (+ `brand/assets` if needed).
2. Override: CLI flags when a non-standard build is required.
3. Fallback: `default/brand.default.yml`.

Brand contract note:

- `zg_brand_required_asset_files` in each brand config is validated by builder
  against the resolved assets directory.
- `zg_brand_header_left_text` controls odd-page running header text and is not
  coupled to article author metadata.

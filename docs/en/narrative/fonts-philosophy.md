# Fonts and reproducibility

## 1. Why fonts are stored in the repository

The pipeline is reproducibility-oriented. Font dependence on host OS is treated as a risk.

Therefore the core class uses project-local font files, and builder configures runtime (`OSFONTDIR`, isolated fontconfig).

## 2. Why fallback modes exist

Real environments do not always include the full font set. Instead of hard failure in every incomplete installation, controlled fallback branches are used (for example for Gentium bold).

This increases build resilience, but it remains a visual QA attention point.

## 3. What is considered safe to change

Safe:

- add new fallback templates for dedicated scenarios;
- add fonts without breaking existing file-path contracts.

Unsafe without full validation cycle:

- changing base font names/paths in the core class;
- moving from file-based loading to host-name-based loading without impact analysis.

See also:

- `../templates/layers.md`
- `../architecture/risks-and-fragility.md`

## 4. CJK (Chinese/Japanese/Korean) glyph coverage

Default serif/sans fonts in this repository do not provide full CJK coverage.

The core class supports a profile-based project-local CJK setup:

- `legacy` — `BabelStoneHan.ttf` with optional `HanaMinB` fallback;
- `jp`, `sc`, `tc`, `kr` — language-prioritized `Noto Sans CJK` primary font with legacy fallback preserved;
- `auto` — selects the first available installed profile in fixed priority order (`jp -> sc -> tc -> kr`), then falls back to `legacy`;
- `off` — disables CJK setup.

Default profile is `legacy`. The CJK setup is executed at begin-document time, so `header-includes` overrides are applied before font selection.

To install project-local Noto CJK fonts, use one of:

```bash
./template/Fonts/install_cjk_font.sh jp
./template/Fonts/install_cjk_font.sh sc
./template/Fonts/install_cjk_font.sh tc
./template/Fonts/install_cjk_font.sh kr
./template/Fonts/install_cjk_font.sh all
```

Without an argument, installer defaults to `jp`.

Important:

- `NotoSansCJKsc-Regular.otf` is not a universal typographic substitute for Japanese or Korean text;
- for Japanese-heavy documents, prefer the `jp` profile;
- the legacy path is preserved because it may still help with broader rare-glyph coverage.

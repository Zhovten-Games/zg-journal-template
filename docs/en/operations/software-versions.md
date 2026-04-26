# Software versions and upgrade policy

## Operational version matrix

| Component | Supported range | Recommended baseline | Actually tested baseline | Known upgrade risk |
|---|---|---|---|---|
| Pandoc | 3.1.x | 3.1.12+ | Must be verified in the working environment before release | Potential citeproc/TeX output drift, including `CSLReferences` |
| pandoc-crossref | 0.3.16.x | 0.3.16.0+ | Must be verified in the working environment before release | Potential cross-reference behavior changes |
| XeLaTeX (TeX Live) | 2024+ | TeX Live 2024/2025 | Must be verified in the working environment before release | Potential font-rendering and package-compatibility drift |
| PowerShell | 7.4+ | 7.4.x | Must be verified in the working environment before release | Differences from Windows PowerShell 5.1 |

## Verification status formalization

- **Supported range**: boundaries for which pipeline contracts are designed.
- **Recommended baseline**: version to pin in daily work.
- **Actually tested baseline**: version confirmed in a concrete environment by running builds.

If "Actually tested baseline" does not contain an explicit version number, extra verification is required before production runs.

## Minimal upgrade protocol

1. Upgrade one component per step.
2. Record exact versions before and after the change.
3. Run reference examples:
   - `issues/example-global-bibliography-minimal/`
   - `issues/example-sectioned-bibliography-canon-horror/`
4. Run regression fixtures:
   - `issues/regression/citation-links/`
   - `issues/regression/doi-metadata-fallback/`
5. If TeX/post-processing contracts break, rollback and document the reason.

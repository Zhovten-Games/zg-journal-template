# DOI metadata fallback regression fixture

This fixture validates DOI key resolution in the Pandoc template and verifies
that class-layer title DOI rendering remains bound to canonical `\zgarticledoi`.

## Covered metadata variants

1. `zg_doi` only
2. `doi` only
3. `DOI` only
4. all keys together (`zg_doi`, `doi`, `DOI`) to verify precedence
5. `doi` + `DOI` without `zg_doi` to verify secondary precedence
6. no DOI keys to verify empty DOI mapping (`\zgdoi{}`)

Expected precedence: `zg_doi` > `doi` > `DOI`.

## Run

```bash
./validate_doi_fallback.sh
```

## What is validated

- Generated `.tex` contains exactly one `\zgdoi{...}` call per fixture.
- `\zgdoi{...}` contains the expected resolved DOI value for each precedence case.
- For the no-DOI fixture, generated `.tex` contains `\zgdoi{}` and no non-empty DOI substitution.
- Core class prints DOI from canonical `\zgarticledoi` and not from legacy `\DOI` macro state.
- Branding layer still calls legacy `\DOI{...}` for backward compatibility.

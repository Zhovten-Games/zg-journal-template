# Bibliography: architectural philosophy

## 1. Concept

Bibliography is treated as a standalone publishing-logic layer, not as a side effect of citeproc.

Two modes are valid:

- global bibliography;
- sectioned bibliography.

Both modes must stay reproducible and testable.

## 2. Why sectioning is implemented as post-processing

The goal is to preserve compatibility with the Pandoc/citeproc model and avoid breaking baseline citation mechanics.

A two-step approach is used:

1. Generate a global bibliography block in the standard way.
2. Perform controlled replacement with a sectioned structure.

This keeps cite resolution predictable and minimizes diverging behavior risk.

## 3. Why suppress-bibliography is disallowed in sectioned scenarios

If the global bibliography block is removed too early, post-processing loses its replacement anchor. Section flow then becomes unreliable.

In other words, suppress behavior conflicts with sectioned-mechanics contracts.

## 4. Why replacement targets the last CSLReferences block

Real-world TeX configurations may contain more than one similar block. Replacing the first match is risky and may hit an intermediate/foreign block.

Replacing the last block reduces false-match risk under the current template contract.

## 5. Global vs sectioned bibliography

- **Global**: simpler, more stable, preferred as baseline.
- **Sectioned**: more complex, but provides editorial control by thematic groups.

Sectioned mode is not "better"; it solves a different publishing scenario.

## 6. Reference examples

- Sectioned reference: `issues/example-sectioned-bibliography-canon-horror/`
- Global reference: `issues/example-global-bibliography-minimal/`

See also:

- `../build/bibliography-modes.md`
- `../build/build-flow.md`
- `../architecture/risks-and-fragility.md`

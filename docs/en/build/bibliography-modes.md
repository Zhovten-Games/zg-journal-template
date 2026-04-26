# Bibliography Modes

The pipeline supports two logical bibliography rendering modes.

## 1) Global bibliography mode

A single bibliography list for the entire article.

### When to use

- Small and medium-size papers.
- No requirement to group sources by section.
- Simpler behavior and minimal post-processing are preferred.

### Characteristics

- One reference scope and one numbering/order model.
- Lower risk of section-level desynchronization.
- Easier citation-error diagnostics.

## 2) Sectioned bibliography mode

References are aggregated by section (or other logical partitions), when required by publication format.

### When to use

- Journal format requires separate reference lists by article parts.
- Semantic isolation of references across major sections is needed.

### Characteristics

- More complex orchestration and additional post-processing checks.
- Sensitive to section boundaries and citation anchor integrity.
- Stronger regression coverage needed for link integrity.

## 3) Practical recommendations

- Use global mode by default unless sectioning is a formal requirement.
- When switching to sectioned mode, always run regression fixtures for bibliography links.
- Do not mix modes inside one publication without an explicit documented contract.

## 4) Diagnostic signals

- Repeated or missing references in PDF often indicate mismatch between selected mode and template expectations.
- Different output across identical builds usually indicates unstable post-processing.

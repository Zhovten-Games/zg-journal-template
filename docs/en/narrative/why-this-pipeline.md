# Why this pipeline is structured this way

## 1. Core motivation

The pipeline is designed as a reproducible publishing system, not a set of one-off scripts.

Key decisions follow from that:

- explicit contracts between layers;
- strict preflight/checking stages;
- constrained but transparent metadata flexibility;
- fixed fallback mechanisms.

## 2. Why a dedicated builder exists

Without a builder, the process quickly degrades into manual ad-hoc steps and machine-specific instructions.

Builder enforces:

- execution order;
- error policy;
- unified logging;
- stable post-processing contour.

## 3. Why separate TeX layers exist

`core -> wrapper -> brand` reduces cascading break risks:

- typography changes should not break brand metadata;
- brand changes should not alter base geometry and font framework;
- metadata mapping should stay concentrated in predictable places (template + brand layer).

## 4. Why strict contracts exist in this project

An overly flexible pipeline is convenient locally but hard to maintain and reproduce.

This project chooses the opposite: slightly stricter inputs for more predictable outputs.

See also:

- `bibliography-philosophy.md`
- `metadata-philosophy.md`
- `../architecture/risks-and-fragility.md`

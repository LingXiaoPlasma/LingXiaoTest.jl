```@raw html
---
layout: home

hero:
  name: "LingXiaoTest.jl"
  text: "Plasma Suite Test & Verification Utilities"
  tagline: "Shared hygiene, numerical verification, dispersion references, SWMF I/O checks, and cross-model benchmark contracts for LingXiaoPlasma."
  image:
    src: /logo.svg
    alt: LingXiaoPlasma logo
  actions:
    - theme: brand
      text: Getting Started
      link: /getting_started
    - theme: alt
      text: Hygiene & Verification
      link: /hygiene_verification
    - theme: alt
      text: Dispersion & Benchmarks
      link: /dispersion_benchmarks
    - theme: alt
      text: API Reference
      link: /api

features:
  - title: Package Hygiene & Docs
    details: Standardized Aqua.jl and ExplicitImports.jl checks, exported API docstring and doc-page coverage, SHA-256 figure hash checks, and LingXiaoBase interface assertions.
  - title: Numerical & GPU Verification
    details: Method-of-manufactured-solutions convergence rates, conservation drift checks, zero-allocation assertions, CPU/GPU parity, and scalar-indexing guards.
  - title: Dispersion & SWMF .out
    details: Linear kinetic dispersion helpers backed by PlasmaBO.jl and PlasmaPopulations.jl alongside Batsrus.jl round-trip verification for SWMF .out files.
  - title: Benchmark Contracts
    details: Analytic and kinetic reference theory evaluators, signal/field extractors, tiered physics contracts, and cross-algorithm parity checks.
---
```

# Overview

**LingXiaoTest.jl** is the test-only helper package of the **LingXiaoPlasma** (**灵鸮 / 凌霄**, *Língxiāo*) simulation suite. Downstream packages declare it under `[extras]` and `[targets] test` (never `[deps]`) to share consistent quality gates, numerical checks, and validation contracts across fluid, kinetic, Lattice Boltzmann, I/O, and coupling repositories.

Optional heavy integrations (`AMReX`, `Documenter`, `GPUArraysCore`, `JET`, and `MPI`) live in `[weakdeps]` and activate automatically through Julia package extensions only when imported.

## Quick Example

```jldoctest index_quick
julia> using LingXiaoTest, LingXiaoBase

julia> hs = [0.5, 0.25, 0.125, 0.0625];

julia> errs = 0.2 .* hs .^ 2;

julia> verify_convergence_order(hs, errs; expected_order = 2.0).passed
true

julia> check_conservation([1.0, 1.0 + 1.0e-8, 1.0 - 2.0e-8]; rtol = 1.0e-6).passed
true

julia> spec = WhistlerWaveSpec(; k_di = 1.0, handedness = 1);

julia> round(alfven_whistler_theory(spec, HallMHDTier()).omega_r; digits = 4)
1.618
```

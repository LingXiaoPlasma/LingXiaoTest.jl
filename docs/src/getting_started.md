# Getting Started

## Purpose & Architecture

`LingXiaoTest.jl` is a **test-only** utility package for the **LingXiaoPlasma** ecosystem. Downstream solver, I/O, and coupling packages consume it exclusively through `[extras]` and `[targets] test`—never `[deps]`—so production environments avoid pulling in test and dispersion-analysis dependencies.

### Component Overview

| Component | Key Functions | Role |
|---|---|---|
| Hygiene & docs | [`run_hygiene_checks`](@ref), [`verify_api_coverage`](@ref), [`verify_figure_hashes`](@ref), [`verify_simulation_interface`](@ref) | Standard `Aqua.jl` / `ExplicitImports.jl` gates, docstring/manual checks, checksum locks, and `LingXiaoBase` simulation getter checks |
| Numerical & GPU checks | [`mms_convergence_rate`](@ref), [`verify_convergence_order`](@ref), [`check_conservation`](@ref), [`@test_zero_alloc`](@ref), [`verify_ka_cpu_parity`](@ref), [`check_alloc_regression`](@ref) | Empirical convergence orders, conservation drift bounds, allocation regression guards, and CPU/GPU numerical parity |
| Parallel test runner | [`run_grouped_tests`](@ref) | Affinity-grouped serial or subprocess-parallel execution with filter support and coverage flag propagation |
| Dispersion references | [`maxwellian_em_dispersion`](@ref), [`bohh_growth_rate`](@ref), [`product_bikappa_dispersion`](@ref), [`bopbk_growth_rate`](@ref) | Linear kinetic dispersion problem builders and growth-rate solvers via `PlasmaBO.jl` and `PlasmaPopulations.jl` |
| SWMF `.out` verification | [`verify_batsrus_out`](@ref) | Round-trip reader and metadata/finiteness assertions via `Batsrus.jl` |
| Benchmark contracts | `*_theory`, `extract_*`, [`evaluate_contract`](@ref), [`evaluate_parity`](@ref) | Tiered physics expectations and cross-algorithm parity validation |
| Optional extensions | `AMReX`, `Documenter`, `GPUArraysCore`, `JET`, `MPI` | Heavy analysis, doctest, scalar-indexing, and MPI test launchers loaded via `[weakdeps]` |

## Installation

`LingXiaoTest.jl` requires Julia `1.13` or newer. In a downstream package's `Project.toml`, add it under `[extras]`, `[targets]`, and `[compat]`:

```toml
[extras]
LingXiaoTest = "f7ba2add-ffdd-4721-8c66-500d843b2f9f"
Test = "8dfed614-e22c-5e08-85e1-65c5234f0b40"

[targets]
test = ["Test", "LingXiaoTest"]

[compat]
LingXiaoTest = "0.1"
```

To add it directly to a standalone test environment:

```julia
using Pkg
Pkg.add("LingXiaoTest")
```

For local development inside the `LingXiaoPlasma` workspace:

```julia
using Pkg
Pkg.develop(path = "/path/to/LingXiaoTest.jl")
```

## Minimal Downstream `test/runtests.jl`

```julia
using Test
using LingXiaoTest
using MyPackage

@testset "MyPackage.jl" begin
    run_hygiene_checks(
        MyPackage;
        ambiguities = false,
        check_explicit_imports = true,
        skip_implicit = (Base, Core),
    )

    @testset "Convergence & Conservation" begin
        hs = [0.5, 0.25, 0.125, 0.0625]
        errs = 0.2 .* hs .^ 2
        @test verify_convergence_order(hs, errs; expected_order = 2.0).passed
        @test check_conservation([1.0, 1.0 + 1.0e-8, 1.0 - 2.0e-8]; rtol = 1.0e-6).passed
    end
end
```

## Quick Start

```jldoctest getting_started_quick
julia> using LingXiaoTest

julia> hs = [0.5, 0.25, 0.125, 0.0625];

julia> errs = 0.2 .* hs .^ 2;

julia> conv = verify_convergence_order(hs, errs; expected_order = 2.0, atol = 1.0e-6);

julia> (conv.passed, round(conv.rate; digits = 6))
(true, 2.0)

julia> cons = check_conservation([10.0, 10.0 + 1.0e-6, 10.0 - 2.0e-6]; rtol = 1.0e-5);

julia> cons.passed
true

julia> parity = verify_ka_cpu_parity([1.0, 2.0], [1.0, 2.0 + 1.0e-13]);

julia> parity.passed
true
```

## Running the Test Suite

Run the full `LingXiaoTest.jl` test suite (including `Aqua.jl`, `ExplicitImports.jl`, dispersion helpers, `verify_batsrus_out`, API coverage, figure hashes, `run_grouped_tests`, GPU helpers, and benchmark contracts):

```bash
julia --project=LingXiaoTest.jl -e 'using Pkg; Pkg.test()'
```

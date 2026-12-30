<img align="right" src="docs/src/assets/logo.svg" alt="LingXiaoPlasma logo" width="110">

# LingXiaoTest.jl

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://lingxiaoplasma.github.io/LingXiaoTest.jl/stable)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://lingxiaoplasma.github.io/LingXiaoTest.jl/dev)
[![CI](https://github.com/LingXiaoPlasma/LingXiaoTest.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/LingXiaoPlasma/LingXiaoTest.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/LingXiaoPlasma/LingXiaoTest.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/LingXiaoPlasma/LingXiaoTest.jl)
[![Aqua QA](https://raw.githubusercontent.com/JuliaTesting/Aqua.jl/master/badge.svg)](https://github.com/JuliaTesting/Aqua.jl)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Shared testing, verification, code-hygiene, dispersion-relation reference, and SWMF `.out` round-trip utilities for the **LingXiaoPlasma** (**灵鸮 / 凌霄**, *Língxiāo*) ecosystem.

## Purpose & Scope

`LingXiaoTest.jl` is a test-only package (consumed via `[extras]` and `[targets] test` in downstream packages, never `[deps]`) providing reusable checks across the `LingXiaoPlasma` suite:

- **Package Hygiene & Documentation Checks**: Standardized `Aqua.test_all` and `ExplicitImports` assertions (`run_hygiene_checks`), API docstring/doc-page coverage checks (`verify_api_coverage`), figure hash checks (`verify_figure_hashes`), and `LingXiaoBase` simulation interface checks (`verify_simulation_interface`).
- **Linear Plasma Dispersion References**: Kinetic and warm-fluid dispersion helpers (`bohh_growth_rate`, `bopbk_growth_rate`, `maxwellian_em_dispersion`, `product_bikappa_dispersion`) backed by `PlasmaPopulations.jl` (`v0.2`–`0.3`) and `PlasmaBO.jl` (`v0.3`).
- **SWMF / BATSRUS `.out` Verification**: Round-trip reader and metadata/array assertions via `Batsrus.jl` (`verify_batsrus_out`).
- **Numerical & GPU Verification Helpers**: MMS convergence rate checks (`mms_convergence_rate`, `verify_convergence_order`), conservation checks (`check_conservation`), allocation guards (`@test_zero_alloc`, `check_alloc_regression`), and KernelAbstractions CPU/GPU parity (`verify_ka_cpu_parity`).
- **Cross-Model Benchmark Contracts**: Reference theory helpers and validation contract evaluators (`evaluate_contract`, `evaluate_parity`, `CheckResult`, metric extractors, and canonical benchmark theory functions).
- **Grouped Parallel Test Runner**: `run_grouped_tests` for running filtered or worker-parallel test groups across downstream suites.

### Optional Package Extensions

Heavy analysis, documentation, GPU, and parallel launchers live in `[weakdeps]` and activate automatically when loaded:

| Extension | Trigger Package | Functions Enabled |
|---|---|---|
| `LingXiaoTestAMReXExt` | `AMReX` | `run_amrex_mpi_test`, `amrex_mpi_isroot` |
| `LingXiaoTestDocumenterExt` | `Documenter` | `run_doctests` |
| `LingXiaoTestGPUArraysCoreExt` | `GPUArraysCore` | `verify_allowscalar_free` |
| `LingXiaoTestJETExt` | `JET` | `run_advisory_jet` |
| `LingXiaoTestMPIExt` | `MPI` | `run_mpi_test` |

## Installation

`LingXiaoTest.jl` requires Julia `1.13` or newer. Downstream packages should declare it under `[extras]` and `[targets] test` (with `LingXiaoTest = "0.1"` in `[compat]`), or add it to a standalone test environment:

```julia
using Pkg
Pkg.add("LingXiaoTest")
```

## Usage

In a downstream package's `test/runtests.jl`:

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

## Documentation

Guides, doctested examples, extension details, and the API reference are available in the [documentation](https://lingxiaoplasma.github.io/LingXiaoTest.jl/dev).

## License

`LingXiaoTest.jl` is licensed under the [MIT License](LICENSE).

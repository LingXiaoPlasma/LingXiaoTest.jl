<img align="right" src="https://raw.githubusercontent.com/LingXiaoPlasma/.github/main/assets/logo.svg" alt="LingXiaoPlasma logo" width="110">

# LingXiaoTest.jl

Shared testing, verification, code-hygiene, dispersion-relation reference, and SWMF `.out` round-trip utilities for the **LingXiaoPlasma** (**灵鸮 / 凌霄**, *Língxiāo*) ecosystem.

## Features

- `run_hygiene_checks(mod)`: Standardized `Aqua.test_all` and `ExplicitImports` hygiene assertions.
- `run_advisory_jet(mod)`: Advisory `JET` static-analysis runner via the `JET` package extension.
- `verify_batsrus_out(path)`: Reads ASCII/binary SWMF `.out` files via `Batsrus.jl` and asserts metadata/array validity.
- Kinetic & warm-fluid linear dispersion helpers backed by `PlasmaPopulations.jl` (`v0.2`) and `PlasmaBO.jl` (`v0.3`).
- `Documenter` API-coverage/doctest helpers (`LingXiaoTestDocumenterExt`) and `MPI` multi-rank subprocess runners (`LingXiaoTestMPIExt`).

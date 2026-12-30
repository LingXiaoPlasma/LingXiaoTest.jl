# Optional Extensions

`LingXiaoTest.jl` keeps heavy analysis, documentation, GPU, and parallel launcher dependencies under `[weakdeps]` so core test environments remain fast to load. Each package extension in `ext/` activates automatically when its trigger package is imported.

| Extension | Trigger Package | Functions Enabled |
|---|---|---|
| `LingXiaoTestAMReXExt` | `AMReX` | [`run_amrex_mpi_test`](@ref), [`amrex_mpi_isroot`](@ref) |
| `LingXiaoTestDocumenterExt` | `Documenter` | [`run_doctests`](@ref) |
| `LingXiaoTestGPUArraysCoreExt` | `GPUArraysCore` | [`verify_allowscalar_free`](@ref) |
| `LingXiaoTestJETExt` | `JET` | [`run_advisory_jet`](@ref) |
| `LingXiaoTestMPIExt` | `MPI` | [`run_mpi_test`](@ref) |

## `AMReX` Extension (`LingXiaoTestAMReXExt`)

Enables [`amrex_mpi_isroot`](@ref) and [`run_amrex_mpi_test`](@ref), which resolves `mpiexec` from `AMReX`'s active `jlamrex_jll` / `MPIPreferences` configuration, strips `LD_LIBRARY_PATH` on Linux, and clamps `OMP_NUM_THREADS` / `OPENBLAS_NUM_THREADS` to `1`:

```julia
using AMReX
using LingXiaoTest

if amrex_mpi_isroot()
    println("Running on AMReX I/O root rank")
end

run_amrex_mpi_test("test_amrex_mpi.jl"; ranks = 2)
```

## `Documenter` Extension (`LingXiaoTestDocumenterExt`)

Enables [`run_doctests`](@ref) to execute `Documenter.doctest(mod; manual = false, kwargs...)` from a package's test suite:

```julia
using Documenter
using LingXiaoTest
using MyPackage

run_doctests(MyPackage; manual = false)
```

## `GPUArraysCore` Extension (`LingXiaoTestGPUArraysCoreExt`)

Enables [`verify_allowscalar_free`](@ref), which runs a callable under `GPUArraysCore.ScalarDisallowed` task-local storage and restores the previous policy on exit:

```jldoctest gpuarrays_ext_demo
julia> using LingXiaoTest, GPUArraysCore, Test

julia> GPUArraysCore.allowscalar() do
           val = verify_allowscalar_free() do
               @test_throws ErrorException GPUArraysCore.assertscalar("disallowed")
               return 42
           end
           @test GPUArraysCore.assertscalar("restored") === nothing
           val
       end
42
```

## `JET` Extension (`LingXiaoTestJETExt`)

Enables [`run_advisory_jet`](@ref), which calls `JET.report_package(mod; kwargs...)`, prints any findings, and returns the report. By default it is advisory (`strict = false`); pass `strict = true` to error when reports are non-empty:

```julia
using JET
using LingXiaoTest
using MyPackage

run_advisory_jet(MyPackage; strict = false)
```

## `MPI` Extension (`LingXiaoTestMPIExt`)

Enables [`run_mpi_test`](@ref), launching an MPI Julia script with `MPI.mpiexec()`:

```julia
using MPI
using LingXiaoTest

run_mpi_test("test_mpi.jl"; ranks = 2)
```

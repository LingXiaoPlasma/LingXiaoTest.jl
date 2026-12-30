# Hygiene, Verification & Runners

## Package Hygiene & Documentation Checks

Use these helpers in downstream `test/runtests.jl` files to enforce consistent code quality, documentation coverage, and interface contracts across `LingXiaoPlasma`:

- [`run_hygiene_checks`](@ref): Runs `Aqua.test_all` and (by default) `ExplicitImports.check_no_implicit_imports` / `check_no_stale_explicit_imports`. Keyword arguments forward cleanly to `Aqua.test_all`, and `skip_implicit` / `ignore_stale` control package-specific exceptions.
- [`verify_api_coverage`](@ref): Checks that every exported symbol of a module has a docstring in `Base.Docs.meta` and appears in at least one `.md` file under `docs_dir`. Returns `(; missing_docstrings, undocumented_in_docs)`.
- [`verify_figure_hashes`](@ref): Verifies SHA-256 digests stored in a TOML manifest (top-level keys, `[hashes]`, or `[files]`) against files on disk, asserting each file exists and matches its recorded hash.
- [`verify_simulation_interface`](@ref): Asserts that a `LingXiaoBase.AbstractPlasmaSimulation` subtype provides finite `simulation_time`, non-negative `simulation_step`, and non-`nothing` `grid` and `units`.

```jldoctest api_coverage_demo
julia> using LingXiaoTest

julia> docs_dir = joinpath(pkgdir(LingXiaoTest), "docs", "src");

julia> cov = verify_api_coverage(LingXiaoTest, docs_dir);

julia> (isempty(cov.missing_docstrings), isempty(cov.undocumented_in_docs))
(true, true)
```

## Numerical Verification Helpers

The verification helpers in `src/verification.jl` provide reusable checks for convergence studies, conservation invariants, and zero-allocation hot paths:

- [`mms_convergence_rate`](@ref): Ordinary least-squares slope of `log.(errs)` versus `log.(hs)`. Throws `DimensionMismatch` on unequal lengths and `ArgumentError` for fewer than two distinct positive finite points.
- [`verify_convergence_order`](@ref): Compares [`mms_convergence_rate`](@ref) against `expected_order` within `atol`, returning `(; passed, rate, expected_order)`.
- [`check_conservation`](@ref): Computes `max_abs_drift` and `max_rel_drift` relative to `first(vals)`, returning `(; passed, max_abs_drift, max_rel_drift)`.
- [`@test_zero_alloc`](@ref): Warms up an expression once inside a closure and asserts `@test (@allocated _f()) == 0`.

```jldoctest verification_demo
julia> using LingXiaoTest, Test

julia> hs = [0.5, 0.25, 0.125, 0.0625];

julia> errs = 0.5 .* hs .^ 2;

julia> round(mms_convergence_rate(hs, errs); digits = 6)
2.0

julia> res = verify_convergence_order(hs, errs; expected_order = 2.0, atol = 1.0e-6);

julia> res.passed
true

julia> c = check_conservation([10.0, 10.0 + 1.0e-7, 10.0 - 2.0e-7]; rtol = 1.0e-6);

julia> (c.passed, c.max_abs_drift <= 2.1e-7)
(true, true)

julia> add_pair(x, y) = x + y;

julia> @test_zero_alloc add_pair(1.5, 2.5);
```

## GPU Parity & Allocation Regression Helpers

The helpers in `src/gpu_helpers.jl` support CPU/GPU validation without requiring a live GPU driver (see also [`verify_allowscalar_free`](@ref) in [Optional Extensions](@ref)):

- [`verify_ka_cpu_parity`](@ref): Recursively compares `AbstractArray`, `Number`, `Tuple`, and `NamedTuple` values, copying non-host arrays to CPU memory first. Defaults to `rtol = 1e-5, atol = 1e-5` for `Float32`/`ComplexF32` and `rtol = 1e-12, atol = 1e-12` otherwise.
- [`check_alloc_regression`](@ref): Asserts `actual_bytes <= baseline_bytes + max_extra_bytes`, returning `(; passed, actual_bytes, baseline_bytes, delta_bytes)`.

```jldoctest gpu_helpers_demo
julia> using LingXiaoTest

julia> a32 = Float32[1.0, 2.0, 3.0];

julia> b32 = Float32[1.0, 2.0 + 1.0f-6, 3.0 - 1.0f-6];

julia> verify_ka_cpu_parity(a32, b32).passed
true

julia> nt = verify_ka_cpu_parity((; x = a32, s = 1.0f0), (; x = b32, s = 1.0f0));

julia> nt.passed
true

julia> reg = check_alloc_regression(64, 0; max_extra_bytes = 64);

julia> (reg.passed, reg.delta_bytes)
(true, 64)
```

## Grouped Parallel Test Runner

[`run_grouped_tests`](@ref) executes named test groups (`name => [files...]`) relative to `test_dir`:

- When `JULIA_TEST_WORKERS=1` or only one group matches, groups run serially in the current process.
- Otherwise, matched groups run across worker subprocesses spawned with `Base.julia_cmd()` and the active project so flags like `--code-coverage` and `--depwarn` propagate cleanly.
- Passing substring filter arguments via `args` (defaulting to `ARGS`) matches group names or individual file names case-insensitively.

```julia
using LingXiaoTest

groups = [
    "Core" => ["test_types.jl", "test_operators.jl"],
    "Physics" => ["test_waves.jl", "test_conservation.jl"],
]

run_grouped_tests(@__DIR__, groups; pkg_name = "MyPackage", max_workers = 4)
```

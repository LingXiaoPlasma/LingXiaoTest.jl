# Dispersion, SWMF & Benchmarks

## Linear Plasma Dispersion References

`LingXiaoTest.jl` wraps `PlasmaPopulations.jl` (`v0.2`–`0.3`) and `PlasmaBO.jl` (`v0.3`) to construct reference linear electromagnetic kinetic dispersion problems and extract the leading mode:

- [`maxwellian_em_dispersion`](@ref): Builds a proton-electron `BiMaxwellian` `DispersionProblem` and returns `(prob, di)` where `di` is the proton inertial length.
- [`bohh_growth_rate`](@ref): Solves a `DispersionProblem` with `PlasmaBO.BOHH(; N, J)` and returns `(; omega_real, gamma, solution)`.
- [`product_bikappa_dispersion`](@ref): Builds a proton-electron `ProductBiKappa` `DispersionProblem` compatible with `PlasmaBO.BOPBK()`.
- [`bopbk_growth_rate`](@ref): Solves a `ProductBiKappa` `DispersionProblem` with `PlasmaBO.BOPBK(; N)` and returns `(; omega_real, gamma, solution)`.

```julia
using LingXiaoTest, PlasmaPopulations

n = 1.0e7
B0 = [0.0, 0.0, 1.0e-8]
_, di = maxwellian_em_dispersion(0.0, 1.0e-5; n = n, B0 = B0)
kpara = (2 * pi / 10.5) / di

prob, _ = maxwellian_em_dispersion(0.0, kpara; n = n, B0 = B0)
res = bohh_growth_rate(prob)

prob_pbk = product_bikappa_dispersion(0.0, kpara; n = n, B0 = B0)
res_pbk = bopbk_growth_rate(prob_pbk; N = 8)
```

## SWMF / BATSRUS `.out` Verification

[`verify_batsrus_out`](@ref) loads an ASCII or binary SWMF/BATSRUS `.out` file via `Batsrus.load`, asserts that the file exists and all `x` and `w` arrays are finite, and optionally checks `expected_ndim`, `expected_it`, `expected_time`, `expected_wnames` (case-insensitive), and `expected_dims`. It returns the loaded `BATS` dataset so callers can add solver-specific value assertions.

```julia
using Test, LingXiaoTest

bd = verify_batsrus_out(
    "sample.out";
    expected_ndim = 2,
    expected_it = 0,
    expected_time = 0.0,
    expected_wnames = ["rho", "p"],
    expected_dims = (4, 1),
)
@test bd.head.nw == 2
```

## Cross-Model Benchmark Theory Evaluators

Each canonical benchmark specification in `LingXiaoBase.jl` has a matching theory evaluator dispatched on `AbstractModelTier`:

| Benchmark | Theory Evaluator | Summary |
|---|---|---|
| Circular Alfvén / Whistler wave | [`alfven_whistler_theory`](@ref) | Ideal MHD, Hall MHD, cold two-fluid, or `PlasmaBO` kinetic dispersion frequency and phase speed |
| Ion-acoustic / Landau damping | [`iaw_theory`](@ref) | Fluid acoustic sound speed or kinetic dispersion root |
| Proton cyclotron anisotropy instability | [`pcai_theory`](@ref) | Marginal anisotropy threshold and isotropic/fluid/kinetic growth rate |
| Brio–Wu shock tube | [`brio_wu_theory`](@ref) | Rankine–Hugoniot density bands and Hall-dispersion flag |
| GEM magnetic reconnection | [`gem_reconnection_theory`](@ref) | Tier-appropriate reconnection rate bounds and quadrupolar Hall `Bz` expectation |
| Force-free current-sheet reconnection | [`forcefree_reconnection_theory`](@ref) | Reconnection rate bounds, `B_total_sq`, and Hall `δBz` expectation |
| 2D scaled magnetosphere | [`magnetosphere_theory`](@ref) | Bow-shock/magnetopause standoff bounds and inner-shell field expectations |
| 2D Orszag–Tang vortex | [`orszag_tang_theory`](@ref) | Characteristic sound/Mach numbers, `jz0_max`, and invariant tolerances |
| 1D Landau damping | [`landau_damping_theory`](@ref) | Exact 1D1V Vlasov–Poisson root or fluid Bohm–Gross frequency |
| 1D two-stream instability | [`two_stream_theory`](@ref) | Symmetric counter-streaming bi-Maxwellian Vlasov–Poisson growth rate |
| 2D lunar wake | [`lunar_wake_theory`](@ref) | Acoustic/fast Mach cone angles and wake depletion/diamagnetic bounds |

## Signal Extractors, Contracts & Parity

Simulation outputs stored as `LingXiaoBase.BenchmarkResult` are analyzed with standardized extractors and evaluated into [`CheckResult`](@ref) vectors:

- **Signal & wave fitting**: [`fit_exponential_mode`](@ref), [`extract_wave_frequency`](@ref)
- **Benchmark metric extractors**: [`extract_magnetosphere_metrics`](@ref), [`extract_gem_metrics`](@ref), [`extract_forcefree_metrics`](@ref), [`extract_orszag_tang_metrics`](@ref), [`extract_landau_metrics`](@ref), [`extract_two_stream_metrics`](@ref), [`extract_lunar_wake_metrics`](@ref)
- **Contract & parity evaluators**: [`evaluate_contract`](@ref) (single run vs. universal invariants and model-tier theory) and [`evaluate_parity`](@ref) (two runs from the same physical tier)

```jldoctest benchmark_contract_demo
julia> using LingXiaoTest, LingXiaoBase

julia> spec = WhistlerWaveSpec(; profile = :physics, k_di = 1.0);

julia> th = alfven_whistler_theory(spec, HallMHDTier());

julia> t = collect(range(0.0, 10.0; length = 101));

julia> w = extract_wave_frequency(t, cos.(th.omega_r .* t), sin.(th.omega_r .* t));

julia> isapprox(w.omega_r, th.omega_r; atol = 1.0e-4)
true

julia> res = BenchmarkResult(;
           case_id = :whistler_dispersive_1d,
           profile = :physics,
           solver = "DemoSolver",
           model = "mhd_hall",
           tier = :HallMHDTier,
           timeseries = Dict(
               "t" => t,
               "B_k1_re" => cos.(th.omega_r .* t),
               "B_k1_im" => sin.(th.omega_r .* t),
               "total_energy" => fill(1.0, length(t)),
           ),
       );

julia> all(c -> c.status === :pass, evaluate_contract(spec, res))
true

julia> all(c -> c.status === :pass, evaluate_parity(spec, res, res))
true
```

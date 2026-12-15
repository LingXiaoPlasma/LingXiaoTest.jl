module LingXiaoTestAMReXExt

using AMReX: AMReX
using LingXiaoTest: LingXiaoTest

_amrex_mpi_isroot() = AMReX.parallel_ioprocessor()

function _find_amrex_mpiexec()
    if isdefined(AMReX, :jlamrex_jll)
        jll_sym = Symbol(AMReX.jlamrex_jll.MPIPreferences.binary)
        if isdefined(AMReX.jlamrex_jll, jll_sym)
            mpi_jll = getfield(AMReX.jlamrex_jll, jll_sym)
            if isdefined(mpi_jll, :mpiexec)
                return mpi_jll.mpiexec()
            end
        end
    end
    return Cmd([get(ENV, "JULIA_MPIEXEC", "mpiexec")])
end

function _run_amrex_mpi_test(
        script::AbstractString;
        ranks::Integer = 2,
        project::AbstractString = Base.active_project(),
        env::Dict{String, String} = Dict{String, String}(),
    )
    isfile(script) || throw(ArgumentError("AMReX MPI test script not found: $script"))
    mpiexec = _find_amrex_mpiexec()
    env_map = Dict{String, String}(k => v for (k, v) in ENV)
    if Sys.isunix()
        ld_key = Sys.isapple() ? "DYLD_FALLBACK_LIBRARY_PATH" : "LD_LIBRARY_PATH"
        Sys.isapple() || delete!(env_map, ld_key)
    end
    env_map["OMP_NUM_THREADS"] = get(env_map, "OMP_NUM_THREADS", "1")
    env_map["OPENBLAS_NUM_THREADS"] = get(env_map, "OPENBLAS_NUM_THREADS", "1")
    for (k, v) in env
        env_map[k] = v
    end
    cmd = setenv(
        `$mpiexec -n $ranks $(Base.julia_cmd()) --startup-file=no --project=$project $script`,
        env_map,
    )
    run(cmd)
    return nothing
end

end # module LingXiaoTestAMReXExt

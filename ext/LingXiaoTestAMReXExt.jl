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
    mpiexec_env = mpiexec.env === nothing ? Dict{String, String}(k => v for (k, v) in ENV) :
        Dict{String, String}(first(split(kv, '='; limit = 2)) => last(split(kv, '='; limit = 2)) for kv in mpiexec.env if occursin('=', kv))
    mpiexec_env["OMP_NUM_THREADS"] = get(mpiexec_env, "OMP_NUM_THREADS", "1")
    mpiexec_env["OPENBLAS_NUM_THREADS"] = get(mpiexec_env, "OPENBLAS_NUM_THREADS", "1")
    for (k, v) in env
        mpiexec_env[k] = v
    end
    julia_cmd = if Sys.isunix() && !Sys.isapple()
        `env -u LD_LIBRARY_PATH $(Base.julia_cmd()) --startup-file=no --project=$project $script`
    else
        `$(Base.julia_cmd()) --startup-file=no --project=$project $script`
    end
    cmd = setenv(
        `$(mpiexec.exec) -n $ranks $julia_cmd`,
        mpiexec_env,
    )
    run(cmd)
    return nothing
end

end # module LingXiaoTestAMReXExt

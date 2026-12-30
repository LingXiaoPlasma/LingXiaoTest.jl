using Documenter
using DocumenterVitepress
using LingXiaoTest

DocMeta.setdocmeta!(
    LingXiaoTest,
    :DocTestSetup,
    :(using LingXiaoTest, LingXiaoBase, Test);
    recursive = true,
)

makedocs(;
    modules = [LingXiaoTest],
    authors = "Hongyang Zhou <hyzhou@umich.edu> and contributors",
    repo = Remotes.GitHub("LingXiaoPlasma", "LingXiaoTest.jl"),
    sitename = "LingXiaoTest.jl",
    format = DocumenterVitepress.MarkdownVitepress(;
        repo = "github.com/LingXiaoPlasma/LingXiaoTest.jl",
        devbranch = "main",
        devurl = "dev",
        build_vitepress = get(ENV, "BUILD_VITEPRESS", "true") == "true",
    ),
    pages = [
        "Home" => "index.md",
        "Manual" => [
            "Getting Started" => "getting_started.md",
            "Hygiene, Verification & Runners" => "hygiene_verification.md",
            "Dispersion, SWMF & Benchmarks" => "dispersion_benchmarks.md",
            "Optional Extensions" => "extensions.md",
        ],
        "API Reference" => "api.md",
    ],
    checkdocs = :exports,
    warnonly = false,
)

DocumenterVitepress.deploydocs(;
    repo = "github.com/LingXiaoPlasma/LingXiaoTest.jl",
    target = joinpath(@__DIR__, "build"),
    branch = "gh-pages",
    devbranch = "main",
    push_preview = true,
)

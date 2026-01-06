using StaticWord
using Documenter

DocMeta.setdocmeta!(StaticWord, :DocTestSetup, :(using StaticWord); recursive=true)

makedocs(;
    modules=[StaticWord],
    authors="exaclior <yushengzhao2020@outlook.com> and contributors",
    sitename="StaticWord.jl",
    format=Documenter.HTML(;
        canonical="https://exaclior.github.io/StaticWord.jl",
        edit_link="main",
        assets=String[],
    ),
    pages=[
        "Home" => "index.md",
        "API Reference" => "api.md",
    ],
    warnonly=[:missing_docs],
)

deploydocs(;
    repo="github.com/exaclior/StaticWord.jl",
    devbranch="main",
)

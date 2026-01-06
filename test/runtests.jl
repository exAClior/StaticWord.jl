using StaticWord
using Test

@testset "StaticWord.jl" begin
    include("test_constructors.jl")
    include("test_indexing.jl")
end

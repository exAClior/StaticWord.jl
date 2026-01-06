using StaticWord
using Test

@testset "StaticWord.jl" begin
    include("test_constructors.jl")
    include("test_indexing.jl")
    include("test_comparison.jl")
    include("test_operations.jl")
    include("test_edgecases.jl")
end

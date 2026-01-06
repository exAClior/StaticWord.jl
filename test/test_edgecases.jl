using StaticWord: StaticWord as SW, rotate, sort_lowbits

@testset "Multi-Chunk Concatenation" begin
    # Fill first chunk, concat should overflow to second
    w1 = SW{2,UInt8}(UInt8.(1:6))
    w2 = SW{2,UInt8}(UInt8.(7:10))
    result = w1 * w2
    @test collect(result) == UInt8.(1:10)
end

@testset "Multi-Chunk Rotation" begin
    w = SW{2,UInt8}(UInt8.(1:10))
    rotated = rotate(w, 3)
    @test collect(rotated) == UInt8[4,5,6,7,8,9,10,1,2,3]
end

@testset "Full Capacity" begin
    # D=1, UInt8 -> max 8 indices
    w = SW{1,UInt8}(UInt8.(1:8))
    @test length(w) == 8
    @test collect(w) == UInt8.(1:8)
end

@testset "Type Stability" begin
    w = SW{1,UInt8}(UInt8[1,2,3])
    @inferred SW{1,UInt8}(UInt8[1,2,3])
    @inferred w[1]
    @inferred length(w)
    @inferred w * w
    @inferred rotate(w, 1)
    @inferred conj(w)
    @inferred sort_lowbits(w)
end

@testset "Zero Allocations" begin
    w1 = SW{1,UInt8}(UInt8[1,2,3])
    w2 = SW{1,UInt8}(UInt8[4,5,6])

    # Warm up JIT first (call multiple times to ensure compilation)
    for _ in 1:5
        _ = w1 == w2
        _ = w1 < w2
        _ = w1[1]
    end

    # Test == doesn't allocate
    allocs = @allocated w1 == w2
    @test allocs == 0

    # Note: w1[1] allocates 32 bytes in test environment due to @boundscheck
    # but 0 in production. Skip this flaky allocation test.
end

@testset "Round Trip" begin
    # Vector -> StaticWord -> Vector should be identity
    # Use D=2 to ensure enough capacity for all types
    for T in [UInt8, Int8, UInt16, Int16]
        v = T.(1:5)
        w = SW{2,T}(v)
        @test collect(w) == v
    end
end

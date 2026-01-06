using StaticWord: StaticWord as SW, bits_per_index, indices_per_chunk, max_degree
using Test

@testset "Type Parameters" begin
    @test bits_per_index(SW{1,UInt8}) == 8
    @test bits_per_index(SW{2,UInt16}) == 16
    @test indices_per_chunk(SW{1,UInt8}) == 8
    @test indices_per_chunk(SW{1,UInt16}) == 4
    @test max_degree(SW{2,UInt8}) == 16
    @test max_degree(SW{4,UInt16}) == 16
end

@testset "Empty Constructor" begin
    w = SW{1,UInt8}()
    @test w.degree == 0
    @test w.words == (UInt64(0),)
end

@testset "Vector Constructor" begin
    v = UInt8[1, 2, 3, 4]
    w = SW{1,UInt8}(v)
    @test w.degree == 4

    # Test with Int8 (signed)
    v_signed = Int8[-1, 2, -3]
    w_signed = SW{1,Int8}(v_signed)
    @test w_signed.degree == 3
end

@testset "Tuple Constructor" begin
    w = SW{1,UInt8}((0x01, 0x02, 0x03))
    @test w.degree == 3
end

@testset "Overflow Error" begin
    v = UInt8.(1:10)  # 10 elements, but D=1 only holds 8
    @test_throws ArgumentError SW{1,UInt8}(v)
end

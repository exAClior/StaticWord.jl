using StaticWord: StaticWord as SW, bits_per_index, indices_per_chunk, max_degree

@testset "Type Parameters" begin
    @test bits_per_index(SW{1,UInt8}) == 8
    @test bits_per_index(SW{2,UInt16}) == 16
    @test indices_per_chunk(SW{1,UInt8}) == 8
    @test indices_per_chunk(SW{1,UInt16}) == 4
    @test max_degree(SW{2,UInt8}) == 16
    @test max_degree(SW{4,UInt16}) == 16
end

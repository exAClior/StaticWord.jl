using StaticWord: StaticWord as SW

@testset "Length" begin
    @test length(SW{1,UInt8}()) == 0
    @test length(SW{1,UInt8}(UInt8[1,2,3])) == 3
end

@testset "Getindex" begin
    w = SW{1,UInt8}(UInt8[10, 20, 30, 40])
    @test w[1] == 0x0a
    @test w[2] == 0x14
    @test w[3] == 0x1e
    @test w[4] == 0x28
    @test_throws BoundsError w[0]
    @test_throws BoundsError w[5]
end

@testset "Getindex Signed" begin
    w = SW{1,Int8}(Int8[-1, 2, -128, 127])
    @test w[1] == Int8(-1)
    @test w[2] == Int8(2)
    @test w[3] == Int8(-128)
    @test w[4] == Int8(127)
end

@testset "Getindex Multi-Chunk" begin
    # 10 indices requires D=2 for UInt8
    v = UInt8.(1:10)
    w = SW{2,UInt8}(v)
    for i in 1:10
        @test w[i] == UInt8(i)
    end
end

@testset "Iteration" begin
    v = UInt8[5, 10, 15, 20]
    w = SW{1,UInt8}(v)
    @test collect(w) == v
    @test eltype(w) == UInt8
end

@testset "Iteration Empty" begin
    w = SW{1,UInt8}()
    @test collect(w) == UInt8[]
    @test isempty(collect(w))
end

@testset "Iteration Signed" begin
    v = Int8[-1, 0, 1, -128, 127]
    w = SW{1,Int8}(v)
    @test collect(w) == v
end

@testset "For Loop" begin
    w = SW{1,UInt8}(UInt8[1,2,3])
    result = UInt8[]
    for x in w
        push!(result, x)
    end
    @test result == UInt8[1,2,3]
end

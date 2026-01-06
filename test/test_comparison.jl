using StaticWord: StaticWord as SW

@testset "Equality" begin
    w1 = SW{1,UInt8}(UInt8[1,2,3])
    w2 = SW{1,UInt8}(UInt8[1,2,3])
    w3 = SW{1,UInt8}(UInt8[1,2,4])
    w4 = SW{1,UInt8}(UInt8[1,2])

    @test w1 == w2
    @test w1 != w3
    @test w1 != w4  # Different degree
end

@testset "Equality Empty" begin
    e1 = SW{1,UInt8}()
    e2 = SW{1,UInt8}()
    @test e1 == e2
end

@testset "Hash Consistency" begin
    w1 = SW{1,UInt8}(UInt8[1,2,3])
    w2 = SW{1,UInt8}(UInt8[1,2,3])
    @test hash(w1) == hash(w2)
end

@testset "Hash Dict Usage" begin
    d = Dict{SW{1,UInt8}, Int}()
    w1 = SW{1,UInt8}(UInt8[1,2,3])
    w2 = SW{1,UInt8}(UInt8[4,5,6])
    d[w1] = 100
    d[w2] = 200
    @test d[w1] == 100
    @test d[w2] == 200
    @test length(d) == 2
end

@testset "Hash Set Usage" begin
    s = Set{SW{1,UInt8}}()
    push!(s, SW{1,UInt8}(UInt8[1,2,3]))
    push!(s, SW{1,UInt8}(UInt8[1,2,3]))  # duplicate
    push!(s, SW{1,UInt8}(UInt8[4,5,6]))
    @test length(s) == 2
end

@testset "Lexicographic Order" begin
    w1 = SW{1,UInt8}(UInt8[1,2,3])
    w2 = SW{1,UInt8}(UInt8[1,2,4])
    w3 = SW{1,UInt8}(UInt8[1,3,3])
    w4 = SW{1,UInt8}(UInt8[2,1,1])

    @test w1 < w2  # [1,2,3] < [1,2,4]
    @test w1 < w3  # [1,2,3] < [1,3,3]
    @test w1 < w4  # [1,2,3] < [2,1,1]
    @test !(w2 < w1)
end

@testset "Comparison Different Lengths" begin
    w1 = SW{1,UInt8}(UInt8[1,2])
    w2 = SW{1,UInt8}(UInt8[1,2,3])

    @test w1 < w2  # Shorter is smaller (prefix)
end

@testset "Comparison Empty" begin
    empty = SW{1,UInt8}()
    w = SW{1,UInt8}(UInt8[1])

    @test empty < w
    @test !(empty < empty)
end

@testset "Sorting" begin
    words = [
        SW{1,UInt8}(UInt8[2,1]),
        SW{1,UInt8}(UInt8[1,2]),
        SW{1,UInt8}(UInt8[1,1]),
    ]
    sorted = sort(words)
    @test sorted[1] == SW{1,UInt8}(UInt8[1,1])
    @test sorted[2] == SW{1,UInt8}(UInt8[1,2])
    @test sorted[3] == SW{1,UInt8}(UInt8[2,1])
end

@testset "Hash Inequality" begin
    w1 = SW{1,UInt8}(UInt8[1,2,3])
    w2 = SW{1,UInt8}(UInt8[1,2,4])
    w3 = SW{1,UInt8}(UInt8[1,2])
    empty = SW{1,UInt8}()

    # Different values should (usually) hash differently
    @test hash(w1) != hash(w2)
    @test hash(w1) != hash(w3)  # Different degree
    @test hash(w1) != hash(empty)

    # Collect hashes to verify uniqueness
    hashes = [hash(SW{1,UInt8}(UInt8[i])) for i in 1:10]
    @test length(unique(hashes)) == 10
end

@testset "Multi-Chunk Comparison" begin
    # Words spanning both chunks (>8 indices for UInt8)
    w1 = SW{2,UInt8}(UInt8.(1:10))
    w2 = SW{2,UInt8}(UInt8.(1:10))
    w3 = SW{2,UInt8}(UInt8[1,2,3,4,5,6,7,8,9,11])  # Differs in chunk 2

    @test w1 == w2
    @test w1 != w3
    @test w1 < w3  # 10 < 11 at position 10

    # Difference in first chunk affects ordering
    w4 = SW{2,UInt8}(UInt8[1,2,3,4,5,6,7,9,9,10])  # pos 8: 9 vs 8
    @test w1 < w4
end

@testset "Signed Type Comparison" begin
    # Negative values
    w1 = SW{1,Int8}(Int8[-3, -2, -1])
    w2 = SW{1,Int8}(Int8[-3, -2, -1])
    @test w1 == w2

    # Signed ordering: -3 < -1
    w3 = SW{1,Int8}(Int8[-3, -1, -1])
    @test w1 < w3  # -2 < -1 at position 2

    # Mixed positive/negative
    w4 = SW{1,Int8}(Int8[-1, 1, 2])
    w5 = SW{1,Int8}(Int8[1, 1, 2])
    @test w4 < w5  # -1 < 1

    # Sorting with signed
    words = [
        SW{1,Int8}(Int8[2]),
        SW{1,Int8}(Int8[-1]),
        SW{1,Int8}(Int8[1]),
    ]
    sorted = sort(words)
    @test sorted[1] == SW{1,Int8}(Int8[-1])
    @test sorted[2] == SW{1,Int8}(Int8[1])
    @test sorted[3] == SW{1,Int8}(Int8[2])
end

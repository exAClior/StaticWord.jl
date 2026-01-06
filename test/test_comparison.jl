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

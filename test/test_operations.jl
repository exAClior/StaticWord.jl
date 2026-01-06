using StaticWord: StaticWord as SW, rotate, sort_lowbits

@testset "Concatenation" begin
    w1 = SW{2,UInt8}(UInt8[1,2,3])
    w2 = SW{2,UInt8}(UInt8[4,5])
    result = w1 * w2

    @test collect(result) == UInt8[1,2,3,4,5]
    @test length(result) == 5
end

@testset "Concatenation Identity" begin
    w = SW{1,UInt8}(UInt8[1,2,3])
    e = SW{1,UInt8}()

    @test w * e == w
    @test e * w == w
    @test e * e == e
end

@testset "Concatenation Overflow" begin
    w1 = SW{1,UInt8}(UInt8[1,2,3,4,5])
    w2 = SW{1,UInt8}(UInt8[6,7,8,9])  # Total 9 > 8

    @test_throws ArgumentError w1 * w2
end

@testset "Concatenation Associativity" begin
    a = SW{2,UInt8}(UInt8[1,2])
    b = SW{2,UInt8}(UInt8[3,4])
    c = SW{2,UInt8}(UInt8[5,6])

    @test (a * b) * c == a * (b * c)
end

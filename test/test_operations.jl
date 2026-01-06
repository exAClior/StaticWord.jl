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

@testset "Rotate" begin
    w = SW{1,UInt8}(UInt8[1,2,3,4])

    @test collect(rotate(w, 1)) == UInt8[2,3,4,1]
    @test collect(rotate(w, 2)) == UInt8[3,4,1,2]
    @test collect(rotate(w, 3)) == UInt8[4,1,2,3]
    @test collect(rotate(w, 4)) == UInt8[1,2,3,4]  # Full rotation
end

@testset "Rotate Negative" begin
    w = SW{1,UInt8}(UInt8[1,2,3,4])

    @test collect(rotate(w, -1)) == UInt8[4,1,2,3]
    @test collect(rotate(w, -2)) == UInt8[3,4,1,2]
end

@testset "Rotate Overflow K" begin
    w = SW{1,UInt8}(UInt8[1,2,3])

    @test rotate(w, 5) == rotate(w, 2)   # 5 mod 3 = 2
    @test rotate(w, -4) == rotate(w, -1) # -4 mod 3 = -1
end

@testset "Rotate Empty" begin
    e = SW{1,UInt8}()
    @test rotate(e, 5) == e
end

@testset "Rotate Single" begin
    w = SW{1,UInt8}(UInt8[42])
    @test rotate(w, 1) == w
    @test rotate(w, -1) == w
end

@testset "Conj Unsigned" begin
    w = SW{1,UInt8}(UInt8[1,2,3,4])
    @test collect(conj(w)) == UInt8[4,3,2,1]
end

@testset "Conj Signed" begin
    w = SW{1,Int8}(Int8[1,2,3])
    @test collect(conj(w)) == Int8[-3,-2,-1]
end

@testset "Conj Empty" begin
    e_unsigned = SW{1,UInt8}()
    e_signed = SW{1,Int8}()
    @test conj(e_unsigned) == e_unsigned
    @test conj(e_signed) == e_signed
end

@testset "Conj Involution" begin
    # conj(conj(w)) == w for unsigned
    w = SW{1,UInt8}(UInt8[1,2,3])
    @test conj(conj(w)) == w
end

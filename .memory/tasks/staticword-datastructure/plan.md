# Implementation Plan: StaticWord{D,T}

## Approach
Strict TDD: write failing tests first, then implement minimum code to pass. Each step is one commit.

## File Structure

```
src/
  StaticWord.jl          # Module definition, exports
  types.jl               # Struct definition, type aliases
  constructors.jl        # Constructors, validation
  indexing.jl            # getindex, length, iterate
  comparison.jl          # ==, hash, <, isless
  operations.jl          # *, rotate, conj, sort_lowbits
  utils.jl               # Internal helpers (pack/unpack bits)

test/
  runtests.jl            # Test runner
  test_constructors.jl   # Construction tests
  test_indexing.jl       # Indexing/iteration tests
  test_comparison.jl     # Comparison tests
  test_operations.jl     # Operation tests
  test_edgecases.jl      # Edge case tests
```

---

## Implementation Steps

### Step 1: Project Setup & Type Definition
- [ ] Create `src/types.jl` with `StaticWord{D,T}` struct
- [ ] Create `src/utils.jl` with compile-time constants:
  - `bits_per_index(::Type{StaticWord{D,T}})`
  - `indices_per_chunk(::Type{StaticWord{D,T}})`
  - `max_degree(::Type{StaticWord{D,T}})`
- [ ] Update `src/StaticWord.jl` module with includes/exports

**Tests to write:**
```julia
# test/test_constructors.jl
@testset "Type Parameters" begin
    @test bits_per_index(StaticWord{1,UInt8}) == 8
    @test bits_per_index(StaticWord{2,UInt16}) == 16
    @test indices_per_chunk(StaticWord{1,UInt8}) == 8
    @test indices_per_chunk(StaticWord{1,UInt16}) == 4
    @test max_degree(StaticWord{2,UInt8}) == 16
    @test max_degree(StaticWord{4,UInt16}) == 16
end
```

---

### Step 2: Constructors
- [ ] Implement `StaticWord{D,T}()` - empty word constructor
- [ ] Implement `StaticWord{D,T}(v::Vector{T})` - from vector
- [ ] Implement `StaticWord{D,T}(v::NTuple{N,T})` - from tuple
- [ ] Add bounds checking (degree ≤ max_degree)

**Tests to write:**
```julia
# test/test_constructors.jl
@testset "Empty Constructor" begin
    w = StaticWord{1,UInt8}()
    @test w.degree == 0
    @test w.words == (UInt64(0),)
end

@testset "Vector Constructor" begin
    v = UInt8[1, 2, 3, 4]
    w = StaticWord{1,UInt8}(v)
    @test w.degree == 4

    # Test with Int8 (signed)
    v_signed = Int8[-1, 2, -3]
    w_signed = StaticWord{1,Int8}(v_signed)
    @test w_signed.degree == 3
end

@testset "Tuple Constructor" begin
    w = StaticWord{1,UInt8}((0x01, 0x02, 0x03))
    @test w.degree == 3
end

@testset "Overflow Error" begin
    v = UInt8.(1:10)  # 10 elements, but D=1 only holds 8
    @test_throws ArgumentError StaticWord{1,UInt8}(v)
end
```

---

### Step 3: Indexing & Length
- [ ] Implement `Base.length(w::StaticWord)` → degree
- [ ] Implement `Base.getindex(w::StaticWord, i::Int)` → T
- [ ] Add bounds checking for getindex

**Tests to write:**
```julia
# test/test_indexing.jl
@testset "Length" begin
    @test length(StaticWord{1,UInt8}()) == 0
    @test length(StaticWord{1,UInt8}(UInt8[1,2,3])) == 3
end

@testset "Getindex" begin
    w = StaticWord{1,UInt8}(UInt8[10, 20, 30, 40])
    @test w[1] == 0x0a
    @test w[2] == 0x14
    @test w[3] == 0x1e
    @test w[4] == 0x28
    @test_throws BoundsError w[0]
    @test_throws BoundsError w[5]
end

@testset "Getindex Signed" begin
    w = StaticWord{1,Int8}(Int8[-1, 2, -128, 127])
    @test w[1] == Int8(-1)
    @test w[2] == Int8(2)
    @test w[3] == Int8(-128)
    @test w[4] == Int8(127)
end

@testset "Getindex Multi-Chunk" begin
    # 10 indices requires D=2 for UInt8
    v = UInt8.(1:10)
    w = StaticWord{2,UInt8}(v)
    for i in 1:10
        @test w[i] == UInt8(i)
    end
end
```

---

### Step 4: Iteration Protocol
- [ ] Implement `Base.iterate(w::StaticWord)`
- [ ] Implement `Base.iterate(w::StaticWord, state)`
- [ ] Implement `Base.eltype(::Type{StaticWord{D,T}})`

**Tests to write:**
```julia
# test/test_indexing.jl
@testset "Iteration" begin
    v = UInt8[5, 10, 15, 20]
    w = StaticWord{1,UInt8}(v)
    @test collect(w) == v
    @test eltype(w) == UInt8
end

@testset "Iteration Empty" begin
    w = StaticWord{1,UInt8}()
    @test collect(w) == UInt8[]
    @test isempty(collect(w))
end

@testset "Iteration Signed" begin
    v = Int8[-1, 0, 1, -128, 127]
    w = StaticWord{1,Int8}(v)
    @test collect(w) == v
end

@testset "For Loop" begin
    w = StaticWord{1,UInt8}(UInt8[1,2,3])
    result = UInt8[]
    for x in w
        push!(result, x)
    end
    @test result == UInt8[1,2,3]
end
```

---

### Step 5: Equality & Hashing
- [ ] Implement `Base.:(==)(a::StaticWord{D,T}, b::StaticWord{D,T})`
- [ ] Implement `Base.hash(w::StaticWord, h::UInt)`

**Tests to write:**
```julia
# test/test_comparison.jl
@testset "Equality" begin
    w1 = StaticWord{1,UInt8}(UInt8[1,2,3])
    w2 = StaticWord{1,UInt8}(UInt8[1,2,3])
    w3 = StaticWord{1,UInt8}(UInt8[1,2,4])
    w4 = StaticWord{1,UInt8}(UInt8[1,2])

    @test w1 == w2
    @test w1 != w3
    @test w1 != w4  # Different degree
end

@testset "Equality Empty" begin
    e1 = StaticWord{1,UInt8}()
    e2 = StaticWord{1,UInt8}()
    @test e1 == e2
end

@testset "Hash Consistency" begin
    w1 = StaticWord{1,UInt8}(UInt8[1,2,3])
    w2 = StaticWord{1,UInt8}(UInt8[1,2,3])
    @test hash(w1) == hash(w2)
end

@testset "Hash Dict Usage" begin
    d = Dict{StaticWord{1,UInt8}, Int}()
    w1 = StaticWord{1,UInt8}(UInt8[1,2,3])
    w2 = StaticWord{1,UInt8}(UInt8[4,5,6])
    d[w1] = 100
    d[w2] = 200
    @test d[w1] == 100
    @test d[w2] == 200
    @test length(d) == 2
end

@testset "Hash Set Usage" begin
    s = Set{StaticWord{1,UInt8}}()
    push!(s, StaticWord{1,UInt8}(UInt8[1,2,3]))
    push!(s, StaticWord{1,UInt8}(UInt8[1,2,3]))  # duplicate
    push!(s, StaticWord{1,UInt8}(UInt8[4,5,6]))
    @test length(s) == 2
end
```

---

### Step 6: Lexicographic Comparison
- [ ] Implement `Base.isless(a::StaticWord{D,T}, b::StaticWord{D,T})`
- [ ] Implement `Base.:(<)(a::StaticWord{D,T}, b::StaticWord{D,T})`

**Tests to write:**
```julia
# test/test_comparison.jl
@testset "Lexicographic Order" begin
    w1 = StaticWord{1,UInt8}(UInt8[1,2,3])
    w2 = StaticWord{1,UInt8}(UInt8[1,2,4])
    w3 = StaticWord{1,UInt8}(UInt8[1,3,3])
    w4 = StaticWord{1,UInt8}(UInt8[2,1,1])

    @test w1 < w2  # [1,2,3] < [1,2,4]
    @test w1 < w3  # [1,2,3] < [1,3,3]
    @test w1 < w4  # [1,2,3] < [2,1,1]
    @test !(w2 < w1)
end

@testset "Comparison Different Lengths" begin
    w1 = StaticWord{1,UInt8}(UInt8[1,2])
    w2 = StaticWord{1,UInt8}(UInt8[1,2,3])

    @test w1 < w2  # Shorter is smaller (prefix)
end

@testset "Comparison Empty" begin
    empty = StaticWord{1,UInt8}()
    w = StaticWord{1,UInt8}(UInt8[1])

    @test empty < w
    @test !(empty < empty)
end

@testset "Sorting" begin
    words = [
        StaticWord{1,UInt8}(UInt8[2,1]),
        StaticWord{1,UInt8}(UInt8[1,2]),
        StaticWord{1,UInt8}(UInt8[1,1]),
    ]
    sorted = sort(words)
    @test sorted[1] == StaticWord{1,UInt8}(UInt8[1,1])
    @test sorted[2] == StaticWord{1,UInt8}(UInt8[1,2])
    @test sorted[3] == StaticWord{1,UInt8}(UInt8[2,1])
end
```

---

### Step 7: Concatenation (Multiplication)
- [ ] Implement `Base.:(*)(a::StaticWord{D,T}, b::StaticWord{D,T})`
- [ ] Add overflow checking

**Tests to write:**
```julia
# test/test_operations.jl
@testset "Concatenation" begin
    w1 = StaticWord{2,UInt8}(UInt8[1,2,3])
    w2 = StaticWord{2,UInt8}(UInt8[4,5])
    result = w1 * w2

    @test collect(result) == UInt8[1,2,3,4,5]
    @test length(result) == 5
end

@testset "Concatenation Identity" begin
    w = StaticWord{1,UInt8}(UInt8[1,2,3])
    e = StaticWord{1,UInt8}()

    @test w * e == w
    @test e * w == w
    @test e * e == e
end

@testset "Concatenation Overflow" begin
    w1 = StaticWord{1,UInt8}(UInt8[1,2,3,4,5])
    w2 = StaticWord{1,UInt8}(UInt8[6,7,8,9])  # Total 9 > 8

    @test_throws ArgumentError w1 * w2
end

@testset "Concatenation Associativity" begin
    a = StaticWord{2,UInt8}(UInt8[1,2])
    b = StaticWord{2,UInt8}(UInt8[3,4])
    c = StaticWord{2,UInt8}(UInt8[5,6])

    @test (a * b) * c == a * (b * c)
end
```

---

### Step 8: Cyclic Rotation
- [ ] Implement `rotate(w::StaticWord{D,T}, k::Int)`
- [ ] Handle negative k (rotate other direction)
- [ ] Handle k > degree (mod by degree)

**Tests to write:**
```julia
# test/test_operations.jl
@testset "Rotate" begin
    w = StaticWord{1,UInt8}(UInt8[1,2,3,4])

    @test collect(rotate(w, 1)) == UInt8[2,3,4,1]
    @test collect(rotate(w, 2)) == UInt8[3,4,1,2]
    @test collect(rotate(w, 3)) == UInt8[4,1,2,3]
    @test collect(rotate(w, 4)) == UInt8[1,2,3,4]  # Full rotation
end

@testset "Rotate Negative" begin
    w = StaticWord{1,UInt8}(UInt8[1,2,3,4])

    @test collect(rotate(w, -1)) == UInt8[4,1,2,3]
    @test collect(rotate(w, -2)) == UInt8[3,4,1,2]
end

@testset "Rotate Overflow K" begin
    w = StaticWord{1,UInt8}(UInt8[1,2,3])

    @test rotate(w, 5) == rotate(w, 2)   # 5 mod 3 = 2
    @test rotate(w, -4) == rotate(w, -1) # -4 mod 3 = -1
end

@testset "Rotate Empty" begin
    e = StaticWord{1,UInt8}()
    @test rotate(e, 5) == e
end

@testset "Rotate Single" begin
    w = StaticWord{1,UInt8}(UInt8[42])
    @test rotate(w, 1) == w
    @test rotate(w, -1) == w
end
```

---

### Step 9: Conjugation
- [ ] Implement `Base.conj(w::StaticWord{D,T})` for unsigned T (reverse only)
- [ ] Implement `Base.conj(w::StaticWord{D,T})` for signed T (reverse + negate)

**Tests to write:**
```julia
# test/test_operations.jl
@testset "Conj Unsigned" begin
    w = StaticWord{1,UInt8}(UInt8[1,2,3,4])
    @test collect(conj(w)) == UInt8[4,3,2,1]
end

@testset "Conj Signed" begin
    w = StaticWord{1,Int8}(Int8[1,2,3])
    @test collect(conj(w)) == Int8[-3,-2,-1]
end

@testset "Conj Signed Edge Cases" begin
    # Test with -128 (Int8 min, negation overflows)
    w = StaticWord{1,Int8}(Int8[-128, 0, 127])
    result = collect(conj(w))
    @test result[1] == Int8(-127)  # or handle overflow appropriately
    @test result[2] == Int8(0)
    @test result[3] == Int8(128)   # This will overflow - need to decide behavior
end

@testset "Conj Empty" begin
    e_unsigned = StaticWord{1,UInt8}()
    e_signed = StaticWord{1,Int8}()
    @test conj(e_unsigned) == e_unsigned
    @test conj(e_signed) == e_signed
end

@testset "Conj Involution" begin
    # conj(conj(w)) == w for unsigned
    w = StaticWord{1,UInt8}(UInt8[1,2,3])
    @test conj(conj(w)) == w
end
```

---

### Step 10: Sort by Low Bits
- [ ] Implement `sort_lowbits(w::StaticWord{D,T})`
- [ ] Stable sort by low `sizeof(T)*2` bits (quarter of total bits)

**Tests to write:**
```julia
# test/test_operations.jl
@testset "Sort Lowbits UInt8" begin
    # For UInt8: low 2 bits (quarter of 8)
    # 0b00001001 (9) has low bits 01
    # 0b00000110 (6) has low bits 10
    # 0b00001000 (8) has low bits 00
    # 0b00000111 (7) has low bits 11
    # Sorted by low 2 bits: 8 (00), 9 (01), 6 (10), 7 (11)

    w = StaticWord{1,UInt8}(UInt8[9, 6, 8, 7])
    result = collect(sort_lowbits(w))
    @test result == UInt8[8, 9, 6, 7]
end

@testset "Sort Lowbits Stability" begin
    # Same low bits should preserve original order
    # 4 = 0b100, 8 = 0b1000, 12 = 0b1100 all have low 2 bits = 00
    w = StaticWord{1,UInt8}(UInt8[4, 8, 12])
    result = collect(sort_lowbits(w))
    @test result == UInt8[4, 8, 12]  # Order preserved
end

@testset "Sort Lowbits UInt16" begin
    # For UInt16: low 4 bits (quarter of 16)
    w = StaticWord{1,UInt16}(UInt16[0x0021, 0x0010, 0x0032])
    # low 4 bits: 1, 0, 2
    result = collect(sort_lowbits(w))
    @test result == UInt16[0x0010, 0x0021, 0x0032]
end

@testset "Sort Lowbits Empty" begin
    e = StaticWord{1,UInt8}()
    @test sort_lowbits(e) == e
end

@testset "Sort Lowbits Single" begin
    w = StaticWord{1,UInt8}(UInt8[42])
    @test sort_lowbits(w) == w
end
```

---

### Step 11: Edge Cases & Integration Tests
- [ ] Multi-chunk operations (D > 1)
- [ ] Boundary conditions
- [ ] Type stability tests
- [ ] Allocation tests

**Tests to write:**
```julia
# test/test_edgecases.jl
@testset "Multi-Chunk Concatenation" begin
    # Fill first chunk, concat should overflow to second
    w1 = StaticWord{2,UInt8}(UInt8.(1:6))
    w2 = StaticWord{2,UInt8}(UInt8.(7:10))
    result = w1 * w2
    @test collect(result) == UInt8.(1:10)
end

@testset "Multi-Chunk Rotation" begin
    w = StaticWord{2,UInt8}(UInt8.(1:10))
    rotated = rotate(w, 3)
    @test collect(rotated) == UInt8[4,5,6,7,8,9,10,1,2,3]
end

@testset "Full Capacity" begin
    # D=1, UInt8 -> max 8 indices
    w = StaticWord{1,UInt8}(UInt8.(1:8))
    @test length(w) == 8
    @test collect(w) == UInt8.(1:8)
end

@testset "Type Stability" begin
    w = StaticWord{1,UInt8}(UInt8[1,2,3])
    @inferred StaticWord{1,UInt8}(UInt8[1,2,3])
    @inferred w[1]
    @inferred length(w)
    @inferred w * w
    @inferred rotate(w, 1)
    @inferred conj(w)
    @inferred sort_lowbits(w)
end

@testset "Zero Allocations" begin
    w1 = StaticWord{1,UInt8}(UInt8[1,2,3])
    w2 = StaticWord{1,UInt8}(UInt8[4,5,6])

    # These should not allocate
    allocs = @allocated w1 == w2
    @test allocs == 0

    allocs = @allocated w1 < w2
    @test allocs == 0

    allocs = @allocated w1[1]
    @test allocs == 0
end

@testset "Round Trip" begin
    # Vector -> StaticWord -> Vector should be identity
    for T in [UInt8, Int8, UInt16, Int16]
        v = T.(1:5)
        w = StaticWord{1,T}(v)
        @test collect(w) == v
    end
end
```

---

## Test Count Summary

| Step | Test File | # Testsets | # Tests (approx) |
|------|-----------|------------|------------------|
| 1 | test_constructors.jl | 1 | 6 |
| 2 | test_constructors.jl | 4 | 8 |
| 3 | test_indexing.jl | 4 | 15 |
| 4 | test_indexing.jl | 4 | 8 |
| 5 | test_comparison.jl | 5 | 12 |
| 6 | test_comparison.jl | 4 | 10 |
| 7 | test_operations.jl | 4 | 8 |
| 8 | test_operations.jl | 5 | 10 |
| 9 | test_operations.jl | 5 | 10 |
| 10 | test_operations.jl | 5 | 8 |
| 11 | test_edgecases.jl | 6 | 15 |

**Total: ~47 testsets, ~100 individual tests**

---

## Commit Strategy

Each step = 1 commit with message format:
```
feat(staticword): <step description>

- Implement <feature>
- Add tests for <feature>
```

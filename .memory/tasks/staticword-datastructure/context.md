# StaticWord{D,T} Data Structure

## Request
Develop a compact bit-packed data structure `StaticWord{D,T}` for representing sequences of variable indices. Primary use case: symbolic algebra and Gröbner basis computations where memory efficiency and fast comparison are critical.

## Problem Statement
In symbolic algebra, we frequently manipulate "words" - sequences of variable indices like `[1, 2, 1, 3]`. Storing these as `Vector{T}` is inefficient:
- Heap allocation per word
- Poor cache locality
- Slow comparison (element-by-element)

`StaticWord` solves this by packing indices into fixed-size `NTuple{D,UInt64}`, enabling:
- Stack allocation (no GC pressure)
- Cache-friendly memory layout
- Fast bitwise comparison

## Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| T parameter | Input index type (UInt8, Int8, UInt16, Int16, etc.) | Natural Julia type semantics, user controls precision |
| D parameter | Number of UInt64 chunks | User controls max capacity at compile time |
| Bit layout | LSB-first, index 1 in low bits of `words[1]` | Matches "rightmost bit" description, natural iteration |
| Signed support | Yes, both signed and unsigned T | Conjugation requires negation for signed types |
| Empty word | Allowed (degree=0) | Required as multiplicative identity |
| Concatenation | Same D,T only | Simplicity, avoids type parameter explosion |
| Sort key | Low quarter of T's bits | User requirement for group-based sorting |
| Degree storage | UInt8 | Max 255 indices sufficient for most applications |

## Type Definition

```julia
struct StaticWord{D,T}
    words::NTuple{D,UInt64}  # Packed bit storage
    degree::UInt8            # Number of indices stored (0-255)
end
```

## Bit Layout Diagram

For `T = UInt8` (8 bits per index), each UInt64 holds 8 indices:

```
words[1]: |idx8|idx7|idx6|idx5|idx4|idx3|idx2|idx1|
          63                                      0
          MSB                                   LSB

words[2]: |idx16|idx15|idx14|idx13|idx12|idx11|idx10|idx9|
          63                                          0
```

## Capacity Formula

```
bits_per_index = sizeof(T) * 8
indices_per_chunk = 64 ÷ bits_per_index
max_degree = D × indices_per_chunk
```

| T | bits | indices/chunk | D=1 max | D=2 max | D=4 max |
|---|------|---------------|---------|---------|---------|
| UInt8/Int8 | 8 | 8 | 8 | 16 | 32 |
| UInt16/Int16 | 16 | 4 | 4 | 8 | 16 |
| UInt32/Int32 | 32 | 2 | 2 | 4 | 8 |

## Required Operations

| Operation | Signature | Description |
|-----------|-----------|-------------|
| Construct | `StaticWord{D,T}(v::Vector{T})` | Pack vector into bits |
| Construct | `StaticWord{D,T}()` | Empty word (identity) |
| Index | `word[i]::T` | Extract i-th index (1-based) |
| Length | `length(word)::Int` | Returns degree |
| Iterate | `iterate(word)` | For `collect`, `for` loops |
| Equality | `==(a, b)::Bool` | Bitwise equality |
| Hash | `hash(word)::UInt` | For Dict/Set |
| Compare | `<(a, b)::Bool` | Lexicographic ordering |
| Concat | `*(a, b)::StaticWord{D,T}` | Concatenate indices |
| Rotate | `rotate(word, k)::StaticWord{D,T}` | Cyclic rotation by k |
| Conjugate | `conj(word)::StaticWord{D,T}` | Reverse; negate if signed |
| Sort | `sort_lowbits(word)::StaticWord{D,T}` | Stable sort by low ¼ bits |

## Edge Cases to Handle

1. **Empty word**: degree=0, all operations must handle gracefully
2. **Overflow**: concatenation exceeding max_degree should error
3. **Negative rotation**: `rotate(word, -k)` should rotate other direction
4. **Single element**: all operations work with degree=1
5. **Full capacity**: operations at max_degree boundary

## Success Criteria

1. All tests pass
2. Type-stable (no runtime dispatch)
3. Zero allocations for basic operations
4. Correct handling of signed/unsigned types
5. Lexicographic comparison matches `Vector{T}` comparison

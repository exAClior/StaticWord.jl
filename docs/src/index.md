```@meta
CurrentModule = StaticWord
```

# StaticWord.jl

A bit-packed, stack-allocated word type for efficient storage and manipulation of index sequences.

## Features

- **Bit-packed storage**: Indices are packed into `NTuple{D,UInt64}` chunks
- **Stack-allocated**: No heap allocation, no GC pressure
- **Zero-allocation operations**: `rotate`, `conj`, `*` (concatenation) use direct bit manipulation
- **Fast hashing & equality**: O(D) instead of O(n), ideal for Dict/Set keys

## Installation

```julia
using Pkg
Pkg.add("StaticWord")
```

## Quick Start

```julia
using StaticWord

# Create a StaticWord with 4 chunks, storing Int8 indices
# Max capacity: 4 chunks × 8 indices/chunk = 32 indices
w = StaticWord{4,Int8}([1, 2, 3, 4, 5])

# Access indices
w[1]  # 1
w[3]  # 3
length(w)  # 5

# Operations
w2 = rotate(w, 2)      # Rotate left by 2: [3,4,5,1,2]
w3 = conj(w)           # Conjugate (reverse + negate for signed): [-5,-4,-3,-2,-1]
w4 = w * w             # Concatenation: [1,2,3,4,5,1,2,3,4,5]

# Use as Dict key (fast hashing)
d = Dict(w => "value")
```

## Type Parameters

`StaticWord{D,T}` has two type parameters:

- `D`: Number of `UInt64` chunks for storage
- `T`: Index type (`Int8`, `UInt8`, `Int16`, `UInt16`, etc.)

The maximum number of indices is `D × (64 ÷ sizeof(T) × 8)`:

| Type | Bits | Indices per chunk | Max indices (D=4) |
|------|------|-------------------|-------------------|
| Int8/UInt8 | 8 | 8 | 32 |
| Int16/UInt16 | 16 | 4 | 16 |
| Int32/UInt32 | 32 | 2 | 8 |

## Performance

### Small Words (n=8, Int8)

| Operation | Time | Allocations |
|-----------|------|-------------|
| Construction | 8 ns | 0 |
| Indexing | 2 ns | 0 |
| Equality | 2 ns | 0 |
| Hash | 2 ns | 0 |
| Concatenation | 3 ns | 0 |
| Rotation | 22 ns | 0 |

### StaticWord vs Vector (n=100, Int16)

| Operation | StaticWord | Vector | Winner |
|-----------|------------|--------|--------|
| Hash | 21 ns | 75 ns | SW 3.5x |
| Equality | 5 ns | 6 ns | SW 1.2x |
| Concatenation | 10 ns | 16 ns | SW 1.6x |

### GC Advantage

| Metric | StaticWord | Vector |
|--------|------------|--------|
| Allocations (2M ops) | 0 bytes | 10.7 MB |
| GC pauses | 0 | 4 |
| Timing jitter | 5.1% | 262.3% |

## When to Use StaticWord

**Use StaticWord when:**
- Words are used as Dict/Set keys
- You need predictable latency (no GC jitter)
- Words are small to medium sized (n < 64)

**Use Vector when:**
- Words are very large (n > 100)
- Heavy use of rotation on large words
- Construction performance is critical

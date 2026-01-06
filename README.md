# StaticWord.jl

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://exaclior.github.io/StaticWord.jl/stable/)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://exaclior.github.io/StaticWord.jl/dev/)
[![Build Status](https://github.com/exaclior/StaticWord.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/exaclior/StaticWord.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/exaclior/StaticWord.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/exaclior/StaticWord.jl)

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

## Usage

```julia
using StaticWord

# Create a StaticWord with 4 chunks, storing Int8 indices
w = StaticWord{4,Int8}([1, 2, 3, 4, 5])

# Operations
w2 = rotate(w, 2)      # Rotate left by 2: [3,4,5,1,2]
w3 = conj(w)           # Conjugate (reverse + negate for signed)
w4 = w * w             # Concatenation

# Use as Dict key (fast hashing)
d = Dict(w => "value")
```

## Benchmarks

### Small Words (typical use case)

`StaticWord{2,Int8}`, n=8 indices, 24 bytes:

| Operation | Time | Allocs |
|-----------|------|--------|
| Construction (tuple) | 7.9 ns | 0 |
| Indexing | 2.0 ns | 0 |
| Equality | 1.8 ns | 0 |
| Hash | 2.2 ns | 0 |
| isless | 6.2 ns | 0 |
| Concatenation | 2.8 ns | 0 |
| Rotation | 22 ns | 0 |
| Conjugation | 11 ns | 0 |
| sort_lowbits | 53 ns | 4 |

### Large Words: StaticWord vs Vector

`StaticWord{25,Int16}` vs `Vector{Int16}`, n=100 indices:

| Operation | StaticWord | Allocs | Vector | Allocs | Winner |
|-----------|------------|--------|--------|--------|--------|
| Construction | 183 ns | 1 | 61 ns | 3 | VW 3.0x |
| Indexing | 2.0 ns | 0 | 1.8 ns | 0 | VW 1.1x |
| **Equality** | **4.9 ns** | 0 | 6.0 ns | 0 | **SW 1.2x** |
| **Hash** | **21.5 ns** | 0 | 75 ns | 0 | **SW 3.5x** |
| isless | 61 ns | 0 | 43 ns | 0 | VW 1.4x |
| **Concatenation** | **10 ns** | 0 | 16 ns | 2 | **SW 1.6x** |
| Rotation | 226 ns | 0 | 28 ns | 2 | VW 8.1x |
| Conjugation | 31 ns | 0 | 15 ns | 2 | VW 2.0x |
| sort_lowbits | 889 ns | 6 | 789 ns | 6 | VW 1.1x |

### Memory

| Type | Size (n=100, Int16) | Allocation |
|------|---------------------|------------|
| StaticWord{25,Int16} | 208 bytes | Stack (inline) |
| Vector{Int16} | 240+ bytes | Heap |

### GC Stress Test

Creating and hashing 2,000,000 small words:

| Metric | StaticWord | VectorWord |
|--------|------------|------------|
| Allocations | **0 bytes** | 10.7 MB |
| GC pauses | **0** | 4 |
| Timing jitter | **5.1%** | 262.3% |

StaticWord provides **consistent, predictable performance** without GC-induced latency spikes.

## When to Use StaticWord

**StaticWord wins at:**
- Hash (3.5x faster)
- Equality (1.2x faster)
- Concatenation (1.6x faster)
- Zero GC pressure, consistent latency

**Vector wins at:**
- Construction (3x faster)
- Rotation (8x faster for large words)
- Conjugation (2x faster)

**Use StaticWord when:**
- Words are used as Dict/Set keys (fast hash + equality)
- You need predictable latency (no GC jitter)
- Memory efficiency matters
- Words are small to medium sized

**Use Vector when:**
- Heavy use of rotation operations on large words
- Construction performance is critical

## Running Benchmarks

```bash
julia --project benchmark/quick_bench.jl   # Performance comparison
julia --project benchmark/gc_demo.jl       # GC stress test
```

## License

MIT

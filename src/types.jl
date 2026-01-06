"""
    StaticWord{D,T}

A bit-packed representation of a sequence of indices of type `T`, stored in `D` UInt64 chunks.

# Type Parameters
- `D`: Number of UInt64 chunks (determines max capacity)
- `T`: Index type (UInt8, Int8, UInt16, Int16, etc.)

# Fields
- `words::NTuple{D,UInt64}`: Packed bit storage (LSB-first)
- `degree::UInt8`: Number of indices stored (0-255)
"""
struct StaticWord{D,T}
    words::NTuple{D,UInt64}
    degree::UInt8
end

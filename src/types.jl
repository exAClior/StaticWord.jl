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

# Constructors for StaticWord

"""
    StaticWord{D,T}()

Create an empty StaticWord (identity element for concatenation).
"""
@inline function StaticWord{D,T}() where {D,T}
    StaticWord{D,T}(ntuple(_ -> UInt64(0), Val(D)), UInt8(0))
end

"""
    StaticWord{D,T}(v::AbstractVector{T})

Create a StaticWord from a vector of indices.
Throws ArgumentError if length exceeds max_degree.
"""
function StaticWord{D,T}(v::AbstractVector{T}) where {D,T}
    n = length(v)
    maxd = max_degree(StaticWord{D,T})
    if n > maxd
        throw(ArgumentError("Vector length $n exceeds max degree $maxd for StaticWord{$D,$T}"))
    end
    words = _pack_indices(StaticWord{D,T}, v)
    StaticWord{D,T}(words, UInt8(n))
end

"""
    StaticWord{D,T}(v::NTuple{N,T})

Create a StaticWord from a tuple of indices.
"""
function StaticWord{D,T}(v::NTuple{N,T}) where {D,T,N}
    maxd = max_degree(StaticWord{D,T})
    if N > maxd
        throw(ArgumentError("Tuple length $N exceeds max degree $maxd for StaticWord{$D,$T}"))
    end
    words = _pack_indices(StaticWord{D,T}, v)
    StaticWord{D,T}(words, UInt8(N))
end

"""
    _pack_indices(::Type{StaticWord{D,T}}, indices) -> NTuple{D,UInt64}

Pack indices into UInt64 chunks (LSB-first layout).
"""
function _pack_indices(::Type{StaticWord{D,T}}, indices) where {D,T}
    bits = bits_per_index(StaticWord{D,T})
    per_chunk = indices_per_chunk(StaticWord{D,T})
    mask = (UInt64(1) << bits) - 1

    ntuple(Val(D)) do chunk_idx
        word = UInt64(0)
        base = (chunk_idx - 1) * per_chunk
        for i in 1:per_chunk
            idx = base + i
            if idx <= length(indices)
                # Reinterpret signed as unsigned bits, then mask
                raw = reinterpret(unsigned(T), indices[idx]) & mask
                word |= UInt64(raw) << ((i - 1) * bits)
            end
        end
        word
    end
end

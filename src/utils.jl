# Compile-time constants for StaticWord

"""
    bits_per_index(::Type{StaticWord{D,T}}) -> Int

Number of bits required to store one index of type T.
"""
@inline bits_per_index(::Type{StaticWord{D,T}}) where {D,T} = sizeof(T) * 8

"""
    indices_per_chunk(::Type{StaticWord{D,T}}) -> Int

Number of indices that fit in one UInt64 chunk.
"""
@inline indices_per_chunk(::Type{StaticWord{D,T}}) where {D,T} = 64 ÷ bits_per_index(StaticWord{D,T})

"""
    max_degree(::Type{StaticWord{D,T}}) -> Int

Maximum number of indices that can be stored in a StaticWord{D,T}.
"""
@inline max_degree(::Type{StaticWord{D,T}}) where {D,T} = D * indices_per_chunk(StaticWord{D,T})

# Indexing and length for StaticWord

"""
    Base.length(w::StaticWord) -> Int

Return the number of indices (degree) in the StaticWord.
"""
@inline Base.length(w::StaticWord) = Int(w.degree)

"""
    Base.getindex(w::StaticWord{D,T}, i::Int) -> T

Extract the i-th index from the StaticWord (1-based indexing).
"""
@inline function Base.getindex(w::StaticWord{D,T}, i::Int) where {D,T}
    @boundscheck if i < 1 || i > Int(w.degree)
        throw(BoundsError(w, i))
    end
    _extract_index(w, i)
end

"""
    _extract_index(w::StaticWord{D,T}, i::Int) -> T

Extract the i-th index from the packed words (no bounds checking).
"""
@inline function _extract_index(w::StaticWord{D,T}, i::Int) where {D,T}
    bits = bits_per_index(StaticWord{D,T})
    per_chunk = indices_per_chunk(StaticWord{D,T})
    mask = (UInt64(1) << bits) - 1

    # Which chunk and position within chunk
    chunk_idx = (i - 1) ÷ per_chunk + 1
    pos_in_chunk = (i - 1) % per_chunk

    # Extract and convert back to T (handling signed types)
    raw = (w.words[chunk_idx] >> (pos_in_chunk * bits)) & mask
    reinterpret(T, unsigned(T)(raw))
end

# Iteration protocol

"""
    Base.iterate(w::StaticWord)

Start iteration over the indices in the StaticWord.
"""
@inline function Base.iterate(w::StaticWord)
    w.degree == 0 && return nothing
    (w[1], 2)
end

"""
    Base.iterate(w::StaticWord, state)

Continue iteration over the indices in the StaticWord.
"""
@inline function Base.iterate(w::StaticWord, state::Int)
    state > Int(w.degree) && return nothing
    (w[state], state + 1)
end

"""
    Base.eltype(::Type{StaticWord{D,T}}) where {D,T}

Return the element type of the StaticWord.
"""
@inline Base.eltype(::Type{StaticWord{D,T}}) where {D,T} = T

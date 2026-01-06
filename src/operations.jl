# Operations for StaticWord: concatenation, rotation, conjugation, sort_lowbits

"""
    Base.:(*)(a::StaticWord{D,T}, b::StaticWord{D,T}) -> StaticWord{D,T}

Concatenate two StaticWords. Throws ArgumentError if the result would exceed max_degree.
"""
function Base.:(*)(a::StaticWord{D,T}, b::StaticWord{D,T}) where {D,T}
    new_degree = Int(a.degree) + Int(b.degree)
    maxd = max_degree(StaticWord{D,T})
    if new_degree > maxd
        throw(ArgumentError("Concatenation would exceed max degree $maxd for StaticWord{$D,$T}"))
    end

    # Build new indices
    indices = Vector{T}(undef, new_degree)
    for i in 1:Int(a.degree)
        indices[i] = a[i]
    end
    for i in 1:Int(b.degree)
        indices[Int(a.degree) + i] = b[i]
    end

    StaticWord{D,T}(indices)
end

"""
    rotate(w::StaticWord{D,T}, k::Int) -> StaticWord{D,T}

Rotate the indices of the StaticWord by k positions. Positive k rotates left
(first element moves to end), negative k rotates right.
"""
function rotate(w::StaticWord{D,T}, k::Int) where {D,T}
    n = Int(w.degree)
    n == 0 && return w

    # Normalize k to [0, n)
    k = mod(k, n)
    k == 0 && return w

    # Build rotated indices
    indices = Vector{T}(undef, n)
    for i in 1:n
        # Position (i + k - 1) mod n + 1 in 1-based indexing
        src = mod(i + k - 1, n) + 1
        indices[i] = w[src]
    end

    StaticWord{D,T}(indices)
end

"""
    Base.conj(w::StaticWord{D,T}) -> StaticWord{D,T}

Conjugate a StaticWord:
- For unsigned T: reverse the indices
- For signed T: reverse and negate the indices
"""
function Base.conj(w::StaticWord{D,T}) where {D,T}
    n = Int(w.degree)
    n == 0 && return w

    indices = Vector{T}(undef, n)
    if T <: Signed
        for i in 1:n
            indices[i] = -w[n - i + 1]
        end
    else
        for i in 1:n
            indices[i] = w[n - i + 1]
        end
    end

    StaticWord{D,T}(indices)
end

"""
    sort_lowbits(w::StaticWord{D,T}) -> StaticWord{D,T}

Stable sort the indices by their low quarter of bits (sizeof(T)*2 bits).
"""
function sort_lowbits(w::StaticWord{D,T}) where {D,T}
    n = Int(w.degree)
    n <= 1 && return w

    # Number of low bits to use for sorting (quarter of total bits)
    low_bits = sizeof(T) * 2  # quarter of sizeof(T)*8
    mask = T((1 << low_bits) - 1)

    # Collect indices with their positions for stable sort
    indices = [(w[i], i) for i in 1:n]

    # Stable sort by low bits
    sort!(indices, by = x -> x[1] & mask, alg = Base.Sort.MergeSort)

    # Extract sorted values
    sorted_vals = T[x[1] for x in indices]

    StaticWord{D,T}(sorted_vals)
end

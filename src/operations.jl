# Operations for StaticWord: concatenation, rotation, conjugation, sort_lowbits
# All operations use direct bit manipulation for zero allocations

"""
    Base.:(*)(a::StaticWord{D,T}, b::StaticWord{D,T}) -> StaticWord{D,T}

Concatenate two StaticWords using direct bit manipulation.
Throws ArgumentError if the result would exceed max_degree.
"""
@inline function Base.:(*)(a::StaticWord{D,T}, b::StaticWord{D,T}) where {D,T}
    na = Int(a.degree)
    nb = Int(b.degree)
    new_degree = na + nb

    maxd = max_degree(StaticWord{D,T})
    if new_degree > maxd
        throw(ArgumentError("Concatenation exceeds max degree $maxd"))
    end

    na == 0 && return b
    nb == 0 && return a

    bits = bits_per_index(StaticWord{D,T})

    # Calculate where b's bits should start
    b_start_bit = na * bits
    b_start_chunk = b_start_bit ÷ 64
    b_bit_offset = b_start_bit % 64

    new_words = ntuple(Val(D)) do i
        chunk_idx = i - 1  # 0-based

        # Start with a's contribution
        word = a.words[i]

        # Add b's contribution
        if chunk_idx >= b_start_chunk
            b_chunk_idx = chunk_idx - b_start_chunk
            if b_chunk_idx < D
                b_word = b.words[b_chunk_idx + 1]
                word |= b_word << b_bit_offset
            end
            # Contribution from previous b chunk if offset > 0
            if b_bit_offset > 0 && b_chunk_idx > 0 && b_chunk_idx <= D
                prev_b_word = b.words[b_chunk_idx]
                word |= prev_b_word >> (64 - b_bit_offset)
            end
        end

        word
    end

    StaticWord{D,T}(new_words, UInt8(new_degree))
end

"""
    rotate(w::StaticWord{D,T}, k::Int) -> StaticWord{D,T}

Rotate the indices by k positions using direct bit manipulation.
Positive k rotates left (first element moves to end), negative k rotates right.
Zero allocations.
"""
@inline function rotate(w::StaticWord{D,T}, k::Int) where {D,T}
    n = Int(w.degree)
    n == 0 && return w
    k = mod(k, n)
    k == 0 && return w

    bits = bits_per_index(StaticWord{D,T})
    per_chunk = indices_per_chunk(StaticWord{D,T})
    mask = (UInt64(1) << bits) - 1

    # Build rotated words directly
    new_words = ntuple(Val(D)) do chunk_idx
        word = UInt64(0)
        base = (chunk_idx - 1) * per_chunk
        for pos in 0:(per_chunk - 1)
            new_idx = base + pos + 1  # 1-based index in result
            if new_idx <= n
                # Source index after rotation
                src_idx = mod(new_idx + k - 1, n) + 1

                # Extract from original word
                src_chunk = (src_idx - 1) ÷ per_chunk + 1
                src_pos = (src_idx - 1) % per_chunk
                val = (w.words[src_chunk] >> (src_pos * bits)) & mask

                word |= val << (pos * bits)
            end
        end
        word
    end

    StaticWord{D,T}(new_words, w.degree)
end

"""
    Base.conj(w::StaticWord{D,T}) -> StaticWord{D,T}

Conjugate using direct bit manipulation:
- For unsigned T: reverse the indices
- For signed T: reverse and negate the indices
Zero allocations.
"""
@inline function Base.conj(w::StaticWord{D,T}) where {D,T}
    n = Int(w.degree)
    n == 0 && return w

    bits = bits_per_index(StaticWord{D,T})
    per_chunk = indices_per_chunk(StaticWord{D,T})
    mask = (UInt64(1) << bits) - 1

    if T <: Signed
        # Reverse and negate
        new_words = ntuple(Val(D)) do chunk_idx
            word = UInt64(0)
            base = (chunk_idx - 1) * per_chunk
            for pos in 0:(per_chunk - 1)
                new_idx = base + pos + 1
                if new_idx <= n
                    src_idx = n - new_idx + 1
                    src_chunk = (src_idx - 1) ÷ per_chunk + 1
                    src_pos = (src_idx - 1) % per_chunk

                    raw = (w.words[src_chunk] >> (src_pos * bits)) & mask
                    val = reinterpret(T, unsigned(T)(raw))
                    neg_val = -val
                    neg_raw = reinterpret(unsigned(T), neg_val) & mask

                    word |= UInt64(neg_raw) << (pos * bits)
                end
            end
            word
        end
    else
        # Just reverse (unsigned)
        new_words = ntuple(Val(D)) do chunk_idx
            word = UInt64(0)
            base = (chunk_idx - 1) * per_chunk
            for pos in 0:(per_chunk - 1)
                new_idx = base + pos + 1
                if new_idx <= n
                    src_idx = n - new_idx + 1
                    src_chunk = (src_idx - 1) ÷ per_chunk + 1
                    src_pos = (src_idx - 1) % per_chunk

                    raw = (w.words[src_chunk] >> (src_pos * bits)) & mask
                    word |= raw << (pos * bits)
                end
            end
            word
        end
    end

    StaticWord{D,T}(new_words, w.degree)
end

"""
    sort_lowbits(w::StaticWord{D,T}) -> StaticWord{D,T}

Stable sort the indices by their low quarter of bits (sizeof(T)*2 bits).
"""
function sort_lowbits(w::StaticWord{D,T}) where {D,T}
    n = Int(w.degree)
    n <= 1 && return w

    # Number of low bits to use for sorting (quarter of total bits)
    low_bits = sizeof(T) * 2
    mask = T((1 << low_bits) - 1)

    # Collect indices with their positions for stable sort
    indices = [(w[i], i) for i in 1:n]

    # Stable sort by low bits
    sort!(indices, by = x -> x[1] & mask, alg = Base.Sort.MergeSort)

    # Extract sorted values
    sorted_vals = T[x[1] for x in indices]

    StaticWord{D,T}(sorted_vals)
end

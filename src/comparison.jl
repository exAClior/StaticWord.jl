# Equality, hashing, and comparison for StaticWord

"""
    Base.:(==)(a::StaticWord{D,T}, b::StaticWord{D,T}) -> Bool

Compare two StaticWords for equality. They are equal if they have the same
degree and the same indices.
"""
@inline function Base.:(==)(a::StaticWord{D,T}, b::StaticWord{D,T}) where {D,T}
    a.degree == b.degree && a.words == b.words
end

"""
    Base.hash(w::StaticWord, h::UInt) -> UInt

Compute a hash for the StaticWord, suitable for use in Dict and Set.
"""
@inline function Base.hash(w::StaticWord{D,T}, h::UInt) where {D,T}
    h = hash(w.degree, h)
    for word in w.words
        h = hash(word, h)
    end
    h
end

"""
    Base.isless(a::StaticWord{D,T}, b::StaticWord{D,T}) -> Bool

Lexicographic comparison of StaticWords. A shorter word is considered less
than a longer word if they share a common prefix.
"""
function Base.isless(a::StaticWord{D,T}, b::StaticWord{D,T}) where {D,T}
    min_len = min(Int(a.degree), Int(b.degree))

    # Compare element by element
    for i in 1:min_len
        ai = a[i]
        bi = b[i]
        if ai < bi
            return true
        elseif ai > bi
            return false
        end
    end

    # All compared elements equal; shorter is less
    Int(a.degree) < Int(b.degree)
end

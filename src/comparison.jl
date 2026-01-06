# Equality and hashing for StaticWord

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

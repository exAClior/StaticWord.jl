# VectorWord: Simple vector-based word implementation for comparison
# This is the baseline implementation using Vector{T} for indices

module VectorWordMod

export VectorWord, vw_rotate, vw_sort_lowbits

struct VectorWord{T}
    indices::Vector{T}

    VectorWord{T}(v::Vector{T}) where {T} = new{T}(v)
end

VectorWord{T}() where {T} = VectorWord{T}(T[])
VectorWord{T}(v::AbstractVector{T}) where {T} = VectorWord{T}(Vector{T}(v))
VectorWord{T}(v::NTuple{N,T}) where {T,N} = VectorWord{T}(collect(v))

# Outer constructor that copies input
function VectorWord{T}(v::Vector{T}, ::Val{:copy}) where {T}
    VectorWord{T}(copy(v))
end

Base.length(w::VectorWord) = length(w.indices)
Base.getindex(w::VectorWord, i::Int) = w.indices[i]
Base.:(==)(a::VectorWord{T}, b::VectorWord{T}) where {T} = a.indices == b.indices
Base.hash(w::VectorWord, h::UInt) = hash(w.indices, h)

function Base.isless(a::VectorWord{T}, b::VectorWord{T}) where {T}
    min_len = min(length(a), length(b))
    for i in 1:min_len
        ai, bi = a[i], b[i]
        ai < bi && return true
        ai > bi && return false
    end
    length(a) < length(b)
end

function Base.:(*)(a::VectorWord{T}, b::VectorWord{T}) where {T}
    VectorWord{T}(vcat(a.indices, b.indices))
end

function vw_rotate(w::VectorWord{T}, k::Int) where {T}
    n = length(w)
    n == 0 && return w
    k = mod(k, n)
    k == 0 && return w
    VectorWord{T}(circshift(w.indices, -k))
end

function Base.conj(w::VectorWord{T}) where {T}
    n = length(w)
    n == 0 && return w
    if T <: Signed
        VectorWord{T}(T[-w.indices[n - i + 1] for i in 1:n])
    else
        VectorWord{T}(reverse(w.indices))
    end
end

function vw_sort_lowbits(w::VectorWord{T}) where {T}
    n = length(w)
    n <= 1 && return w
    low_bits = sizeof(T) * 2
    mask = T((1 << low_bits) - 1)
    indices = [(w[i], i) for i in 1:n]
    sort!(indices, by = x -> x[1] & mask, alg = Base.Sort.MergeSort)
    VectorWord{T}(T[x[1] for x in indices])
end

# Iteration
Base.iterate(w::VectorWord) = iterate(w.indices)
Base.iterate(w::VectorWord, state) = iterate(w.indices, state)
Base.eltype(::Type{VectorWord{T}}) where {T} = T

end # module

module StaticWord

include("types.jl")
include("utils.jl")
include("constructors.jl")
include("indexing.jl")

export StaticWord, bits_per_index, indices_per_chunk, max_degree

end

# Demonstrate GC advantage of StaticWord
# Run with: julia --project benchmark/gc_demo.jl

using Pkg
Pkg.activate(dirname(@__DIR__))

using StaticWord: StaticWord
include("VectorWord.jl")
using .VectorWordMod: VectorWord

using Statistics: std, mean

const T = Int16
const n = 50
const D = 13

# Prevent compiler from optimizing away
@noinline blackhole(x) = x

function gc_stress_test()
    println("="^80)
    println("GC STRESS TEST: High-frequency word creation")
    println("="^80)
    println()

    num_iterations = 2_000_000

    println("Test: Create and hash $num_iterations words")
    println()

    # --- StaticWord test ---
    GC.gc(); GC.gc()
    gc_start_sw = Base.gc_num()

    checksum_sw = UInt(0)
    t_sw = @elapsed begin
        for i in 1:num_iterations
            data = (T(i % 100), T(i % 50), T(i % 30), T(i % 20))  # Vary input
            sw = StaticWord{D,T}(data)
            checksum_sw = blackhole(checksum_sw + hash(sw))
        end
    end

    gc_end_sw = Base.gc_num()
    gc_allocs_sw = gc_end_sw.allocd - gc_start_sw.allocd
    gc_time_sw = gc_end_sw.total_time - gc_start_sw.total_time
    gc_pauses_sw = gc_end_sw.pause - gc_start_sw.pause

    # --- VectorWord test ---
    GC.gc(); GC.gc()
    gc_start_vw = Base.gc_num()

    checksum_vw = UInt(0)
    t_vw = @elapsed begin
        for i in 1:num_iterations
            data = T[i % 100, i % 50, i % 30, i % 20]
            vw = VectorWord{T}(data)
            checksum_vw = blackhole(checksum_vw + hash(vw))
        end
    end

    gc_end_vw = Base.gc_num()
    gc_allocs_vw = gc_end_vw.allocd - gc_start_vw.allocd
    gc_time_vw = gc_end_vw.total_time - gc_start_vw.total_time
    gc_pauses_vw = gc_end_vw.pause - gc_start_vw.pause

    println("StaticWord:")
    println("  Total time:       $(round(t_sw * 1000, digits=1)) ms")
    println("  Allocations:      $(round(gc_allocs_sw / 1e6, digits=1)) MB")
    println("  GC time:          $(round(gc_time_sw / 1e6, digits=1)) ms")
    println("  GC pauses:        $(gc_pauses_sw)")
    println()
    println("VectorWord:")
    println("  Total time:       $(round(t_vw * 1000, digits=1)) ms")
    println("  Allocations:      $(round(gc_allocs_vw / 1e6, digits=1)) MB")
    println("  GC time:          $(round(gc_time_vw / 1e6, digits=1)) ms")
    println("  GC pauses:        $(gc_pauses_vw)")
    println()

    println("-"^80)
    println("Analysis:")
    if t_sw < t_vw
        println("  Time:        StaticWord is $(round(t_vw/t_sw, digits=2))x faster")
    else
        println("  Time:        VectorWord is $(round(t_sw/t_vw, digits=2))x faster")
    end
    if gc_allocs_sw > 0
        println("  Allocations: VectorWord allocates $(round(gc_allocs_vw/gc_allocs_sw, digits=1))x more")
    else
        println("  Allocations: StaticWord: $(gc_allocs_sw) bytes, VectorWord: $(gc_allocs_vw) bytes")
    end
    println("  GC pauses:   StaticWord: $(gc_pauses_sw), VectorWord: $(gc_pauses_vw)")
    println()
end

function dict_benchmark()
    println("="^80)
    println("DICT OPERATIONS: Where hashing speed matters")
    println("="^80)
    println()

    num_words = 100_000
    num_lookups = 500_000

    # Pre-generate unique words
    all_data = [rand(T(-1000):T(1000), n) for _ in 1:num_words]

    println("Test: Insert $num_words words, then $num_lookups lookups")
    println()

    # --- StaticWord ---
    GC.gc(); GC.gc()
    gc_start_sw = Base.gc_num()

    found_sw = 0
    t_sw = @elapsed begin
        dict_sw = Dict{StaticWord{D,T}, Int}()
        sizehint!(dict_sw, num_words)
        for (i, data) in enumerate(all_data)
            dict_sw[StaticWord{D,T}(data)] = i
        end
        for _ in 1:num_lookups
            idx = rand(1:num_words)
            data = all_data[idx]
            if haskey(dict_sw, StaticWord{D,T}(data))
                found_sw += 1
            end
        end
    end

    gc_end_sw = Base.gc_num()
    gc_time_sw = gc_end_sw.total_time - gc_start_sw.total_time
    gc_pauses_sw = gc_end_sw.pause - gc_start_sw.pause

    # --- VectorWord ---
    GC.gc(); GC.gc()
    gc_start_vw = Base.gc_num()

    found_vw = 0
    t_vw = @elapsed begin
        dict_vw = Dict{VectorWord{T}, Int}()
        sizehint!(dict_vw, num_words)
        for (i, data) in enumerate(all_data)
            dict_vw[VectorWord{T}(data)] = i
        end
        for _ in 1:num_lookups
            idx = rand(1:num_words)
            data = all_data[idx]
            if haskey(dict_vw, VectorWord{T}(data))
                found_vw += 1
            end
        end
    end

    gc_end_vw = Base.gc_num()
    gc_time_vw = gc_end_vw.total_time - gc_start_vw.total_time
    gc_pauses_vw = gc_end_vw.pause - gc_start_vw.pause

    println("StaticWord:")
    println("  Total time: $(round(t_sw * 1000, digits=1)) ms")
    println("  GC time:    $(round(gc_time_sw / 1e6, digits=1)) ms")
    println("  GC pauses:  $(gc_pauses_sw)")
    println()
    println("VectorWord:")
    println("  Total time: $(round(t_vw * 1000, digits=1)) ms")
    println("  GC time:    $(round(gc_time_vw / 1e6, digits=1)) ms")
    println("  GC pauses:  $(gc_pauses_vw)")
    println()

    if t_sw < t_vw
        println("→ StaticWord is $(round(t_vw/t_sw, digits=2))x faster for Dict operations")
    else
        println("→ VectorWord is $(round(t_sw/t_vw, digits=2))x faster for Dict operations")
    end
    println()
end

function timing_jitter_test()
    println("="^80)
    println("TIMING JITTER: Consistent performance matters")
    println("="^80)
    println()

    iterations = 100
    ops_per_iter = 100_000

    println("Test: $ops_per_iter operations × $iterations iterations")
    println("      (Measures consistency, not just speed)")
    println()

    # StaticWord - create and hash varied words
    times_sw = Float64[]
    for iter in 1:iterations
        t = @elapsed begin
            h = UInt(0)
            for i in 1:ops_per_iter
                data = (T(i % 100), T(i % 50), T((i + iter) % 30))
                sw = StaticWord{D,T}(data)
                h = blackhole(h + hash(sw))
            end
        end
        push!(times_sw, t * 1000)
    end

    # VectorWord
    times_vw = Float64[]
    for iter in 1:iterations
        t = @elapsed begin
            h = UInt(0)
            for i in 1:ops_per_iter
                data = T[i % 100, i % 50, (i + iter) % 30]
                vw = VectorWord{T}(data)
                h = blackhole(h + hash(vw))
            end
        end
        push!(times_vw, t * 1000)
    end

    println("StaticWord (create + hash) × $ops_per_iter:")
    println("  Mean:   $(round(mean(times_sw), digits=2)) ms")
    println("  StdDev: $(round(std(times_sw), digits=3)) ms")
    println("  Range:  $(round(minimum(times_sw), digits=2)) - $(round(maximum(times_sw), digits=2)) ms")
    println("  Jitter: $(round((maximum(times_sw) - minimum(times_sw)) / mean(times_sw) * 100, digits=1))%")
    println()

    println("VectorWord (create + hash) × $ops_per_iter:")
    println("  Mean:   $(round(mean(times_vw), digits=2)) ms")
    println("  StdDev: $(round(std(times_vw), digits=3)) ms")
    println("  Range:  $(round(minimum(times_vw), digits=2)) - $(round(maximum(times_vw), digits=2)) ms")
    println("  Jitter: $(round((maximum(times_vw) - minimum(times_vw)) / mean(times_vw) * 100, digits=1))%")
    println()

    println("→ StaticWord: $(round(mean(times_vw)/mean(times_sw), digits=2))x faster on average")
    println()
end

gc_stress_test()
dict_benchmark()
timing_jitter_test()

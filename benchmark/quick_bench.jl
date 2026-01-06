# Quick benchmark summary - StaticWord vs VectorWord
# Run with: julia --project benchmark/quick_bench.jl

using Pkg
Pkg.activate(dirname(@__DIR__))

using BenchmarkTools
using StaticWord: StaticWord, rotate, sort_lowbits

include("VectorWord.jl")
using .VectorWordMod: VectorWord, vw_rotate, vw_sort_lowbits

const T = Int16
const n = 100
# For Int16: 64/16 = 4 indices per chunk, need 100/4 = 25 chunks
const D = 25

function quick_summary()
    println("="^80)
    println("StaticWord{$D,$T} vs VectorWord{$T} - n=$n")
    println("="^80)
    println()

    # Size comparison
    println("SIZE COMPARISON:")
    println("-"^80)

    data = rand(T(-1000):T(1000), n)
    sw = StaticWord{D,T}(data)
    vw = VectorWord{T}(copy(data))

    sw_size = sizeof(sw)
    vw_data_size = sizeof(vw.indices)
    # Julia Vector has ~40 bytes overhead (Memory object header + metadata)
    vw_overhead = 40
    vw_total = vw_data_size + vw_overhead

    println("  StaticWord:  $(sw_size) bytes (inline, stack-allocated)")
    println("    └─ $(D) UInt64 chunks × 8 bytes = $(D*8) bytes + 1 byte degree")
    println()
    println("  VectorWord:  $(vw_total)+ bytes (heap-allocated)")
    println("    └─ Data: $(vw_data_size) bytes ($(n) × $(sizeof(T)) bytes)")
    println("    └─ Vector overhead: ~$(vw_overhead) bytes (Memory header, length, etc.)")
    println("    └─ Struct: 8 bytes (pointer)")
    println()

    if sw_size < vw_total
        println("  → StaticWord is $(round((vw_total - sw_size) / sw_size * 100, digits=1))% smaller")
    elseif sw_size > vw_total
        println("  → VectorWord is $(round((sw_size - vw_total) / vw_total * 100, digits=1))% smaller")
    else
        println("  → Similar size, but StaticWord avoids heap allocation")
    end
    println()

    # Benchmark header
    println("PERFORMANCE COMPARISON (median time, allocations):")
    println("-"^80)
    println(rpad("Operation", 18), "│", rpad(" StaticWord", 24), "│", rpad(" VectorWord", 24), "│ Winner")
    println("-"^80)

    benchmarks = [
        ("Construction",
            @benchmark(StaticWord{$D,$T}($data)),
            @benchmark(VectorWord{$T}($data, Val(:copy)))),
        ("Indexing [50]",
            @benchmark($sw[50]),
            @benchmark($vw[50])),
        ("Equality (==)",
            @benchmark($sw == $sw),
            @benchmark($vw == $vw)),
        ("Hash",
            @benchmark(hash($sw)),
            @benchmark(hash($vw))),
        ("Rotation",
            @benchmark(rotate($sw, 3)),
            @benchmark(vw_rotate($vw, 3))),
        ("Conjugation",
            @benchmark(conj($sw)),
            @benchmark(conj($vw))),
        ("sort_lowbits",
            @benchmark(sort_lowbits($sw)),
            @benchmark(vw_sort_lowbits($vw))),
        ("isless",
            @benchmark(isless($sw, $sw)),
            @benchmark(isless($vw, $vw))),
    ]

    for (name, b_sw, b_vw) in benchmarks
        t_sw = median(b_sw).time
        t_vw = median(b_vw).time
        a_sw = b_sw.allocs
        a_vw = b_vw.allocs

        fmt_time(t) = t < 1000 ? "$(round(t, digits=1))ns" : "$(round(t/1000, digits=2))μs"

        sw_str = "$(fmt_time(t_sw)), $(a_sw) allocs"
        vw_str = "$(fmt_time(t_vw)), $(a_vw) allocs"

        if t_sw < t_vw
            winner = "SW"
            speedup = round(t_vw / t_sw, digits=1)
            winner *= " ($(speedup)x)"
        elseif t_vw < t_sw
            winner = "VW"
            speedup = round(t_sw / t_vw, digits=1)
            winner *= " ($(speedup)x)"
        else
            winner = "Tie"
        end

        println(rpad(name, 18), "│ ", rpad(sw_str, 22), "│ ", rpad(vw_str, 22), "│ ", winner)
    end

    println()
    println("="^80)
    println("KEY INSIGHTS:")
    println("="^80)
    println()
    println("StaticWord advantages:")
    println("  ✓ Hash: $(round(median(benchmarks[4][3]).time / median(benchmarks[4][2]).time, digits=1))x faster (O(D) vs O(n))")
    println("  ✓ Equality: faster tuple comparison")
    println("  ✓ No heap allocation (no GC pressure)")
    println("  ✓ Cache-friendly (contiguous inline storage)")
    println()
    println("VectorWord advantages:")
    println("  ✓ Operations use optimized Base functions (circshift, reverse)")
    println("  ✓ No bit-packing overhead for construction/indexing")
    println()
    println("StaticWord uses direct bit manipulation (zero allocations).")
    println("For large D, operations scale O(n) but avoid GC pressure.")
    println()
end

quick_summary()

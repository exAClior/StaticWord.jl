# Benchmark: StaticWord (bitops) vs VectorWord
# Run with: julia --project benchmark/bitops_bench.jl

using Pkg
Pkg.activate(dirname(@__DIR__))

using BenchmarkTools
using StaticWord: StaticWord, rotate

include("VectorWord.jl")
using .VectorWordMod: VectorWord, vw_rotate

const T = Int16
const n = 100
const D = 25

function benchmark()
    println("="^80)
    println("StaticWord (bitops) vs VectorWord - n=$n, $T")
    println("="^80)
    println()

    data = rand(T(-1000):T(1000), n)
    sw = StaticWord{D,T}(data)
    vw = VectorWord{T}(copy(data))

    data2 = rand(T(-1000):T(1000), n ÷ 2)
    sw2 = StaticWord{D,T}(data2)
    vw2 = VectorWord{T}(copy(data2))

    fmt(t) = t < 1000 ? "$(round(t, digits=1))ns" : "$(round(t/1000, digits=2))μs"

    println("ROTATION (k=7):")
    b_sw = @benchmark rotate($sw, 7)
    b_vw = @benchmark vw_rotate($vw, 7)
    println("  StaticWord: $(fmt(median(b_sw).time)), $(b_sw.allocs) allocs")
    println("  VectorWord: $(fmt(median(b_vw).time)), $(b_vw.allocs) allocs")
    t_sw, t_vw = median(b_sw).time, median(b_vw).time
    println("  → StaticWord is $(round(t_vw/t_sw, digits=1))x $(t_sw < t_vw ? "faster" : "slower")")
    println()

    println("CONJUGATION:")
    b_sw = @benchmark conj($sw)
    b_vw = @benchmark conj($vw)
    println("  StaticWord: $(fmt(median(b_sw).time)), $(b_sw.allocs) allocs")
    println("  VectorWord: $(fmt(median(b_vw).time)), $(b_vw.allocs) allocs")
    t_sw, t_vw = median(b_sw).time, median(b_vw).time
    println("  → StaticWord is $(round(t_vw/t_sw, digits=1))x $(t_sw < t_vw ? "faster" : "slower")")
    println()

    println("CONCATENATION:")
    b_sw = @benchmark $sw2 * $sw2
    b_vw = @benchmark $vw2 * $vw2
    println("  StaticWord: $(fmt(median(b_sw).time)), $(b_sw.allocs) allocs")
    println("  VectorWord: $(fmt(median(b_vw).time)), $(b_vw.allocs) allocs")
    t_sw, t_vw = median(b_sw).time, median(b_vw).time
    println("  → StaticWord is $(round(t_vw/t_sw, digits=1))x $(t_sw < t_vw ? "faster" : "slower")")
    println()
end

benchmark()

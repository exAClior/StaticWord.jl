# Benchmarks comparing StaticWord vs VectorWord
# Run with: julia --project benchmark/benchmarks.jl

using Pkg
Pkg.activate(dirname(@__DIR__))

# Add BenchmarkTools if not present
if !haskey(Pkg.project().dependencies, "BenchmarkTools")
    Pkg.add("BenchmarkTools")
end

using BenchmarkTools
using StaticWord: StaticWord, rotate, sort_lowbits

include("VectorWord.jl")
using .VectorWordMod: VectorWord, vw_rotate, vw_sort_lowbits

# Configuration
const SIZES = [4, 8, 16, 32]  # Word sizes to benchmark
const T = Int8  # Index type
const D = 4     # Chunks for StaticWord (max degree = 4 * 8 = 32 for Int8)

# Helper to create test data
rand_indices(n) = rand(T(-50):T(50), n)

function run_benchmarks()
    println("="^70)
    println("StaticWord{$D,$T} vs VectorWord{$T} Benchmarks")
    println("="^70)
    println()

    for n in SIZES
        println("-"^70)
        println("Word size: $n indices")
        println("-"^70)

        # Prepare data
        data1 = rand_indices(n)
        data2 = rand_indices(n)

        sw1 = StaticWord{D,T}(data1)
        sw2 = StaticWord{D,T}(data2)
        vw1 = VectorWord{T}(data1)
        vw2 = VectorWord{T}(data2)

        # Construction
        println("\n[Construction from Vector]")
        print("  StaticWord: ")
        b_sw = @benchmark StaticWord{$D,$T}($data1)
        show(stdout, MIME("text/plain"), b_sw)
        println()
        print("  VectorWord: ")
        b_vw = @benchmark VectorWord{$T}($data1, Val(:copy))
        show(stdout, MIME("text/plain"), b_vw)
        println()

        # Indexing (single element access)
        println("\n[Indexing (getindex)]")
        idx = n ÷ 2
        print("  StaticWord: ")
        b_sw = @benchmark $sw1[$idx]
        show(stdout, MIME("text/plain"), b_sw)
        println()
        print("  VectorWord: ")
        b_vw = @benchmark $vw1[$idx]
        show(stdout, MIME("text/plain"), b_vw)
        println()

        # Equality
        println("\n[Equality (==)]")
        print("  StaticWord: ")
        b_sw = @benchmark $sw1 == $sw2
        show(stdout, MIME("text/plain"), b_sw)
        println()
        print("  VectorWord: ")
        b_vw = @benchmark $vw1 == $vw2
        show(stdout, MIME("text/plain"), b_vw)
        println()

        # Hashing
        println("\n[Hashing]")
        print("  StaticWord: ")
        b_sw = @benchmark hash($sw1)
        show(stdout, MIME("text/plain"), b_sw)
        println()
        print("  VectorWord: ")
        b_vw = @benchmark hash($vw1)
        show(stdout, MIME("text/plain"), b_vw)
        println()

        # Concatenation (only if result fits)
        if 2n <= 32
            println("\n[Concatenation (*)]")
            print("  StaticWord: ")
            b_sw = @benchmark $sw1 * $sw2
            show(stdout, MIME("text/plain"), b_sw)
            println()
            print("  VectorWord: ")
            b_vw = @benchmark $vw1 * $vw2
            show(stdout, MIME("text/plain"), b_vw)
            println()
        end

        # Rotation
        println("\n[Rotation (k=3)]")
        print("  StaticWord: ")
        b_sw = @benchmark rotate($sw1, 3)
        show(stdout, MIME("text/plain"), b_sw)
        println()
        print("  VectorWord: ")
        b_vw = @benchmark vw_rotate($vw1, 3)
        show(stdout, MIME("text/plain"), b_vw)
        println()

        # Conjugation
        println("\n[Conjugation (conj)]")
        print("  StaticWord: ")
        b_sw = @benchmark conj($sw1)
        show(stdout, MIME("text/plain"), b_sw)
        println()
        print("  VectorWord: ")
        b_vw = @benchmark conj($vw1)
        show(stdout, MIME("text/plain"), b_vw)
        println()

        # sort_lowbits
        println("\n[sort_lowbits]")
        print("  StaticWord: ")
        b_sw = @benchmark sort_lowbits($sw1)
        show(stdout, MIME("text/plain"), b_sw)
        println()
        print("  VectorWord: ")
        b_vw = @benchmark vw_sort_lowbits($vw1)
        show(stdout, MIME("text/plain"), b_vw)
        println()

        # isless (comparison)
        println("\n[Comparison (isless)]")
        print("  StaticWord: ")
        b_sw = @benchmark isless($sw1, $sw2)
        show(stdout, MIME("text/plain"), b_sw)
        println()
        print("  VectorWord: ")
        b_vw = @benchmark isless($vw1, $vw2)
        show(stdout, MIME("text/plain"), b_vw)
        println()

        println()
    end
end

# Run with allocation tracking
function summary_table()
    println("\n" * "="^70)
    println("SUMMARY: Median times (ns) and allocations")
    println("="^70)
    println()

    header = rpad("Operation", 20) * "|" *
             join([lpad("n=$n", 18) for n in SIZES], "|")
    println(header)
    println("-"^length(header))

    ops = [
        ("Construction", (data, sw, vw) -> (@benchmark StaticWord{$D,$T}($data)),
                         (data, sw, vw) -> (@benchmark VectorWord{$T}($data, Val(:copy)))),
        ("Indexing", (data, sw, vw) -> (@benchmark $sw[1]),
                     (data, sw, vw) -> (@benchmark $vw[1])),
        ("Equality", (data, sw, vw) -> (@benchmark $sw == $sw),
                     (data, sw, vw) -> (@benchmark $vw == $vw)),
        ("Hash", (data, sw, vw) -> (@benchmark hash($sw)),
                 (data, sw, vw) -> (@benchmark hash($vw))),
        ("Rotation", (data, sw, vw) -> (@benchmark rotate($sw, 3)),
                     (data, sw, vw) -> (@benchmark vw_rotate($vw, 3))),
        ("Conjugation", (data, sw, vw) -> (@benchmark conj($sw)),
                        (data, sw, vw) -> (@benchmark conj($vw))),
        ("sort_lowbits", (data, sw, vw) -> (@benchmark sort_lowbits($sw)),
                         (data, sw, vw) -> (@benchmark vw_sort_lowbits($vw))),
    ]

    for (name, sw_bench, vw_bench) in ops
        row_sw = rpad("$name (SW)", 20) * "|"
        row_vw = rpad("$name (VW)", 20) * "|"
        for n in SIZES
            data = rand_indices(n)
            sw = StaticWord{D,T}(data)
            vw = VectorWord{T}(data)

            b_sw = sw_bench(data, sw, vw)
            b_vw = vw_bench(data, sw, vw)

            t_sw = round(median(b_sw).time, digits=1)
            t_vw = round(median(b_vw).time, digits=1)
            a_sw = b_sw.allocs
            a_vw = b_vw.allocs

            row_sw *= lpad("$(t_sw)ns/$a_sw", 18) * "|"
            row_vw *= lpad("$(t_vw)ns/$a_vw", 18) * "|"
        end
        println(row_sw)
        println(row_vw)
        println("-"^length(header))
    end
end

println("Running detailed benchmarks...")
run_benchmarks()

println("\nGenerating summary table...")
summary_table()

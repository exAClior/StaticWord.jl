.PHONY: docs docs-serve test benchmark clean

# Build documentation locally
docs:
	julia --startup-file=no --color=yes --project=docs/ -e '\
		using Pkg; \
		Pkg.develop(PackageSpec(path=pwd())); \
		Pkg.instantiate(); \
		include("docs/make.jl")'

# Build and serve documentation locally with live reload
docs-serve:
	julia --startup-file=no --color=yes --project=docs/ -e '\
		using Pkg; \
		Pkg.develop(PackageSpec(path=pwd())); \
		Pkg.instantiate(); \
		using LiveServer; \
		servedocs()'

# Run tests
test:
	julia --project -e 'using Pkg; Pkg.test()'

# Run benchmarks
benchmark:
	julia --project benchmark/quick_bench.jl

benchmark-gc:
	julia --project benchmark/gc_demo.jl

# Clean build artifacts
clean:
	rm -rf docs/build
	rm -rf docs/Manifest.toml

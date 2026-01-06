---
active: true
iteration: 1
max_iterations: 30
completion_promise: "STATICWORD COMPLETE"
started_at: "2026-01-06T04:29:15Z"
---

Implement StaticWord{D,T} in /Users/exaclior/projects/StaticWord.jl using TDD.

  Read .memory/tasks/staticword-datastructure/plan.md for steps and tests.

  Workflow per step:
  1. Write failing tests first
  2. Implement minimum code to pass
  3. Run: julia --project -e 'using Pkg; Pkg.test()'
  4. Fix until green
  5. git commit
  6. Update progress.md, check off step

  Type: struct StaticWord{D,T} with words::NTuple{D,UInt64}, degree::UInt8
  Layout: LSB-first, support signed+unsigned T, zero allocs, type stable.

  When ALL 11 steps complete and tests pass, output <promise>STATICWORD COMPLETE</promise>

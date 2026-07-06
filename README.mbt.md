# MoonSatKit

MoonSatKit provides backend-neutral SAT modeling and explainable conflict
diagnosis for MoonBit.

```moonbit nocheck
let builder = @sat.CnfBuilder::new()
let local = builder.new_var("local")
let distributed = builder.new_var("distributed")
let strict = builder.new_var("strict")
builder.exactly_one([local, distributed])
builder.implies(strict, distributed)

let report = @sat.minimal_unsat_core(
  builder.cnf(),
  [@sat.Lit::pos(strict), @sat.Lit::pos(local)],
)
```

`solve_with_assumptions` keeps the base CNF unchanged.
`minimal_unsat_core` returns a deterministic deletion-minimal assumption core:
each returned literal is necessary, but the result is not claimed to have
minimum cardinality.

The package also includes common CNF encodings, DIMACS import/export, an
explainable DPLL solver, tests, runnable demonstrations, and a four-backend CI
matrix.

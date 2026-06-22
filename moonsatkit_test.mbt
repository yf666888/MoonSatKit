///|
test "literal dimacs encoding keeps sign" {
  let v = @moonsatkit.Var::new(3, "x")
  assert_eq(@moonsatkit.Lit::pos(v).to_dimacs(), 3)
  assert_eq(@moonsatkit.Lit::neg(v).to_dimacs(), -3)
  assert_eq(@moonsatkit.Lit::neg(v).not().to_dimacs(), 3)
}

///|
test "builder creates variables and exactly one clauses" {
  let builder = @moonsatkit.CnfBuilder::new()
  let a = builder.new_var("a")
  let b = builder.new_var("b")
  let c = builder.new_var("c")
  builder.exactly_one([a, b, c])
  let cnf = builder.cnf()
  assert_eq(cnf.var_count, 3)
  assert_eq(cnf.clause_count(), 4)
}

///|
test "dimacs export contains header clauses and terminators" {
  let builder = @moonsatkit.CnfBuilder::new()
  let a = builder.new_var("a")
  let b = builder.new_var("b")
  builder.implies(a, b)
  let dimacs = builder.cnf().to_dimacs()
  assert_true(dimacs.contains("p cnf 2 1"))
  assert_true(dimacs.contains("-1 2 0"))
}

///|
test "solver finds satisfying assignment for exactly one" {
  let builder = @moonsatkit.CnfBuilder::new()
  let a = builder.new_var("a")
  let b = builder.new_var("b")
  builder.exactly_one([a, b])
  let result = @moonsatkit.solve(builder.cnf())
  assert_true(result.sat)
  assert_true(result.value_of(a) == 1 || result.value_of(b) == 1)
  assert_true(result.to_json().contains("\"sat\":true"))
}

///|
test "solver detects contradictory unit clauses" {
  let builder = @moonsatkit.CnfBuilder::new()
  let a = builder.new_var("a")
  builder.require_literal(@moonsatkit.Lit::pos(a))
  builder.require_literal(@moonsatkit.Lit::neg(a))
  let result = @moonsatkit.solve(builder.cnf())
  assert_false(result.sat)
  assert_true(result.to_json().contains("conflict"))
}

///|
test "equivalence forces variables to share value" {
  let builder = @moonsatkit.CnfBuilder::new()
  let a = builder.new_var("a")
  let b = builder.new_var("b")
  builder.equivalent(a, b)
  builder.require_literal(@moonsatkit.Lit::pos(a))
  let result = @moonsatkit.solve(builder.cnf())
  assert_true(result.sat)
  assert_eq(result.value_of(a), 1)
  assert_eq(result.value_of(b), 1)
}

///|
test "cnf stats summarizes literal workload" {
  let builder = @moonsatkit.CnfBuilder::new()
  let a = builder.new_var("a")
  let b = builder.new_var("b")
  builder.add_clause([@moonsatkit.Lit::pos(a), @moonsatkit.Lit::neg(b)])
  let stats = builder.cnf().stats()
  assert_eq(stats.vars, 2)
  assert_eq(stats.clauses, 1)
  assert_eq(stats.literals, 2)
  assert_true(stats.to_json().contains("\"max_clause_len\":2"))
}

///|
test "and gate enforces all inputs when output is true" {
  let builder = @moonsatkit.CnfBuilder::new()
  let a = builder.new_var("a")
  let b = builder.new_var("b")
  let out = builder.new_var("out")
  builder.and_gate(out, [a, b])
  builder.require_literal(@moonsatkit.Lit::pos(out))
  let result = @moonsatkit.solve(builder.cnf())
  assert_true(result.sat)
  assert_eq(result.value_of(a), 1)
  assert_eq(result.value_of(b), 1)
}

///|
test "or gate supports choosing one input for true output" {
  let builder = @moonsatkit.CnfBuilder::new()
  let a = builder.new_var("a")
  let b = builder.new_var("b")
  let out = builder.new_var("out")
  builder.or_gate(out, [a, b])
  builder.require_literal(@moonsatkit.Lit::pos(out))
  let result = @moonsatkit.solve(builder.cnf())
  assert_true(result.sat)
  assert_true(result.value_of(a) == 1 || result.value_of(b) == 1)
}

///|
test "sequential at most k rejects too many selected variables" {
  let builder = @moonsatkit.CnfBuilder::new()
  let a = builder.new_var("a")
  let b = builder.new_var("b")
  let c = builder.new_var("c")
  builder.at_most_k_sequential([a, b, c], 2)
  builder.require_literal(@moonsatkit.Lit::pos(a))
  builder.require_literal(@moonsatkit.Lit::pos(b))
  builder.require_literal(@moonsatkit.Lit::pos(c))
  let result = @moonsatkit.solve(builder.cnf())
  assert_false(result.sat)
}

///|
test "sequential at most k allows solutions within bound" {
  let builder = @moonsatkit.CnfBuilder::new()
  let a = builder.new_var("a")
  let b = builder.new_var("b")
  let c = builder.new_var("c")
  builder.at_most_k_sequential([a, b, c], 2)
  builder.require_literal(@moonsatkit.Lit::pos(a))
  builder.require_literal(@moonsatkit.Lit::pos(b))
  let result = @moonsatkit.solve(builder.cnf())
  assert_true(result.sat)
}

///|
test "dimacs parser reads clauses and solver assignment export" {
  let cnf = @moonsatkit.parse_dimacs("c demo\np cnf 2 2\n1 2 0\n-1 0\n")
  assert_eq(cnf.var_count, 2)
  assert_eq(cnf.clause_count(), 2)
  let result = @moonsatkit.solve(cnf)
  assert_true(result.sat)
  assert_true(result.assignment_dimacs().contains("s SATISFIABLE"))
}

///|
test "dimacs parser accepts clauses without final newline" {
  let cnf = @moonsatkit.parse_dimacs("p cnf 1 1\n-1 0")
  let result = @moonsatkit.solve(cnf)
  assert_true(result.sat)
  assert_eq(result.assignment[0], 0)
}

///|
test "n queens encoder creates solvable four queen instance" {
  let cnf = @moonsatkit.encode_n_queens(4)
  let stats = cnf.stats()
  assert_eq(cnf.var_count, 16)
  assert_true(stats.clauses > 0)
  let result = @moonsatkit.solve(cnf)
  assert_true(result.sat)
}

///|
test "n queens encoder reports unsat for impossible three queen instance" {
  let cnf = @moonsatkit.encode_n_queens(3)
  let result = @moonsatkit.solve(cnf)
  assert_false(result.sat)
}

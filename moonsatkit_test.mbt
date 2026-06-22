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

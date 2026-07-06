///|
fn assumption_model() -> (
  @moonsatkit.Cnf,
  @moonsatkit.Var,
  @moonsatkit.Var,
  @moonsatkit.Var,
) {
  let builder = @moonsatkit.CnfBuilder::new()
  let basic = builder.new_var("basic")
  let pro = builder.new_var("pro")
  let audit = builder.new_var("audit")
  builder.at_most_one_pairwise([basic, pro])
  builder.implies(audit, pro)
  (builder.cnf(), basic, pro, audit)
}

///|
test "assumption solve returns model without changing base CNF" {
  let (cnf, basic, pro, _) = assumption_model()
  let original_clauses = cnf.clause_count()
  let result = @moonsatkit.solve_with_assumptions(cnf, [
    @moonsatkit.Lit::pos(basic),
  ])
  assert_true(result.sat)
  assert_eq(result.value_of(basic), 1)
  assert_eq(result.value_of(pro), 0)
  assert_eq(cnf.clause_count(), original_clauses)
}

///|
test "unsat core removes irrelevant assumptions" {
  let (cnf, basic, pro, audit) = assumption_model()
  let report = @moonsatkit.minimal_unsat_core(cnf, [
    @moonsatkit.Lit::pos(basic),
    @moonsatkit.Lit::pos(pro),
    @moonsatkit.Lit::neg(audit),
  ])
  assert_true(report.valid)
  assert_true(report.unsat)
  assert_true(report.minimal)
  assert_eq(report.core.length(), 2)
  assert_true(report.core.contains(@moonsatkit.Lit::pos(basic)))
  assert_true(report.core.contains(@moonsatkit.Lit::pos(pro)))
  assert_false(report.core.contains(@moonsatkit.Lit::neg(audit)))
}

///|
test "each literal in reported core is necessary" {
  let (cnf, basic, pro, _) = assumption_model()
  let report = @moonsatkit.minimal_unsat_core(cnf, [
    @moonsatkit.Lit::pos(basic),
    @moonsatkit.Lit::pos(pro),
  ])
  for index = 0; index < report.core.length(); index = index + 1 {
    let reduced : Array[@moonsatkit.Lit] = []
    for core_index = 0
        core_index < report.core.length()
        core_index = core_index + 1 {
      if core_index != index {
        reduced.push(report.core[core_index])
      }
    }
    assert_true(@moonsatkit.solve_with_assumptions(cnf, reduced).sat)
  }
}

///|
test "contradictory assumptions form a two literal core" {
  let builder = @moonsatkit.CnfBuilder::new()
  let feature = builder.new_var("feature")
  let report = @moonsatkit.minimal_unsat_core(builder.cnf(), [
    @moonsatkit.Lit::pos(feature),
    @moonsatkit.Lit::neg(feature),
  ])
  assert_true(report.unsat)
  assert_eq(report.core.length(), 2)
}

///|
test "base unsat formula produces empty assumption core" {
  let builder = @moonsatkit.CnfBuilder::new()
  let feature = builder.new_var("feature")
  builder.require_literal(@moonsatkit.Lit::pos(feature))
  builder.require_literal(@moonsatkit.Lit::neg(feature))
  let report = @moonsatkit.minimal_unsat_core(builder.cnf(), [
    @moonsatkit.Lit::pos(feature),
  ])
  assert_true(report.unsat)
  assert_true(report.minimal)
  assert_eq(report.core.length(), 0)
}

///|
test "invalid assumption is reported without solving" {
  let builder = @moonsatkit.CnfBuilder::new()
  ignore(builder.new_var("only"))
  let invalid = @moonsatkit.Lit::pos(@moonsatkit.Var::new(2, "outside"))
  let report = @moonsatkit.minimal_unsat_core(builder.cnf(), [invalid])
  assert_false(report.valid)
  assert_false(report.unsat)
  assert_eq(report.solver_calls, 0)
  assert_false(
    @moonsatkit.solve_with_assumptions(builder.cnf(), [invalid]).decided,
  )
}

///|
test "unsat core JSON uses DIMACS literals" {
  let (_, basic, pro, _) = assumption_model()
  let builder = @moonsatkit.CnfBuilder::new()
  ignore(builder.new_var("basic"))
  ignore(builder.new_var("pro"))
  builder.at_most_one_pairwise([
    @moonsatkit.Var::new(1, "basic"),
    @moonsatkit.Var::new(2, "pro"),
  ])
  let report = @moonsatkit.minimal_unsat_core(builder.cnf(), [
    @moonsatkit.Lit::pos(basic),
    @moonsatkit.Lit::pos(pro),
  ])
  let json = report.to_json()
  assert_true(json.contains("\"unsat\":true"))
  assert_true(json.contains("\"core\":[1,2]"))
}

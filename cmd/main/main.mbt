///|
fn main {
  let builder = @sat.CnfBuilder::new()
  let feature_a = builder.new_var("feature_a")
  let feature_b = builder.new_var("feature_b")
  let feature_c = builder.new_var("feature_c")
  let gate = builder.new_var("gate")
  builder.exactly_one([feature_a, feature_b, feature_c])
  builder.implies(feature_a, gate)
  builder.or_gate(gate, [feature_b, feature_c])
  let cnf = builder.cnf()
  let stats = cnf.stats()
  let result = @sat.solve(cnf)
  println(stats.to_json())
  println(cnf.to_dimacs())
  println(result.to_json())
  println(result.assignment_dimacs())
}

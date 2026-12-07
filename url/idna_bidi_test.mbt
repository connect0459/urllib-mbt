///|
fn rejects_domain(domain : String) -> Bool {
  @url.domain_to_ascii(domain) == ""
}

///|
test "an ASCII label is checked against the Bidi rule when the domain has an RTL label" {
  assert_true(rejects_domain("a-.\u{05D0}\u{05D1}"))
  assert_true(rejects_domain("0a.\u{05D0}\u{05D1}"))
}

///|
test "an ASCII label is not checked against the Bidi rule in a domain without RTL labels" {
  assert_false(rejects_domain("a-.b0"))
  assert_false(rejects_domain("0a.b"))
}

///|
test "a domain whose labels each satisfy the Bidi rule is accepted" {
  assert_false(rejects_domain("a.\u{05D0}\u{05D1}"))
}

///|
test "an RTL label that mixes Arabic-Indic and European digits is rejected in either order" {
  assert_true(rejects_domain("\u{05D0}0\u{0660}\u{05D1}"))
  assert_true(rejects_domain("\u{05D0}\u{0660}0\u{05D1}"))
}

///|
test "a label of a bidi domain that starts with a combining mark is rejected" {
  assert_true(rejects_domain("\u{0300}\u{05D0}"))
}

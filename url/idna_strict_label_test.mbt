///|
test "strict domain_to_ascii rejects a hyphen at the start of a non-ASCII label" {
  assert_eq(@url.domain_to_ascii("-bücher.com", strict=true), "")
  assert_eq(@url.domain_to_ascii("-bücher.com"), "xn---bcher-4ya.com")
}

///|
test "strict domain_to_ascii rejects a hyphen at the end of a non-ASCII label" {
  assert_eq(@url.domain_to_ascii("bücher-.com", strict=true), "")
  assert_eq(@url.domain_to_ascii("bücher-.com"), "xn--bcher--3ya.com")
}

///|
test "strict domain_to_ascii rejects hyphens in the third and fourth positions of a non-ASCII label" {
  assert_eq(@url.domain_to_ascii("ab--ücher.com", strict=true), "")
  assert_eq(@url.domain_to_ascii("ab--ücher.com"), "xn--ab--cher-95a.com")
}

///|
test "strict domain_to_ascii rejects a non-LDH ASCII code point in a non-ASCII label" {
  assert_eq(@url.domain_to_ascii("bü_cher.com", strict=true), "")
  assert_eq(@url.domain_to_ascii("bü_cher.com"), "xn--b_cher-3ya.com")
}

///|
test "strict domain_to_ascii rejects a hyphen at the start of a decoded xn-- label" {
  assert_eq(@url.domain_to_ascii("xn---bcher-4ya.com", strict=true), "")
  assert_eq(@url.domain_to_ascii("xn---bcher-4ya.com"), "xn---bcher-4ya.com")
}

///|
test "strict domain_to_ascii rejects a hyphen at the end of a decoded xn-- label" {
  assert_eq(@url.domain_to_ascii("xn--bcher--3ya.com", strict=true), "")
  assert_eq(@url.domain_to_ascii("xn--bcher--3ya.com"), "xn--bcher--3ya.com")
}

///|
test "strict domain_to_ascii rejects hyphens in the third and fourth positions of a decoded xn-- label" {
  assert_eq(@url.domain_to_ascii("xn--ab--cher-95a.com", strict=true), "")
  assert_eq(
    @url.domain_to_ascii("xn--ab--cher-95a.com"),
    "xn--ab--cher-95a.com",
  )
}

///|
test "strict domain_to_ascii rejects a non-LDH ASCII code point in a decoded xn-- label" {
  assert_eq(@url.domain_to_ascii("xn--b_cher-3ya.com", strict=true), "")
  assert_eq(@url.domain_to_ascii("xn--b_cher-3ya.com"), "xn--b_cher-3ya.com")
}

///|
test "strict domain_to_ascii accepts a valid non-ASCII label and its xn-- form" {
  assert_eq(
    @url.domain_to_ascii("bücher.com", strict=true),
    "xn--bcher-kva.com",
  )
  assert_eq(
    @url.domain_to_ascii("xn--bcher-kva.com", strict=true),
    "xn--bcher-kva.com",
  )
}

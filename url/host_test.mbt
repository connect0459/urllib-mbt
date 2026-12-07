///|
test "host returns Domain for a domain name" {
  assert_true(
    @url.parse("https://example.com/").host() is Some(Domain("example.com")),
  )
}

///|
test "host returns Ipv4 for a dotted decimal address" {
  assert_true(@url.parse("http://127.0.0.1/").host() is Some(Ipv4(0x7F000001U)))
}

///|
test "host returns the same Ipv4 for hexadecimal, octal and single-number spellings" {
  assert_true(
    @url.parse("http://0x7f.0.0.1/").host() is Some(Ipv4(0x7F000001U)),
  )
  assert_true(
    @url.parse("http://0177.0.0.1/").host() is Some(Ipv4(0x7F000001U)),
  )
  assert_true(
    @url.parse("http://2130706433/").host() is Some(Ipv4(0x7F000001U)),
  )
}

///|
test "host returns Ipv6 pieces for a compressed address" {
  assert_true(
    @url.parse("http://[2001:db8::1]/").host()
    is Some(Ipv6([0x2001U, 0xdb8U, 0U, 0U, 0U, 0U, 0U, 1U])),
  )
}

///|
test "host returns OpaqueHost for a non-special scheme" {
  assert_true(
    @url.parse("foo://exa%23mple/").host() is Some(OpaqueHost("exa%23mple")),
  )
}

///|
test "host returns an empty Domain for a file URL without a host" {
  assert_true(@url.parse("file:///tmp/a").host() is Some(Domain("")))
}

///|
test "host returns None for a URL without a host" {
  assert_true(@url.parse("mailto:a@example.com").host() is None)
  assert_true(@url.parse("foo:/bar").host() is None)
}

///|
test "mutating the Ipv6 pieces of a returned host does not change the URL" {
  let url = @url.parse("http://[2001:db8::1]/")
  match url.host() {
    Some(Ipv6(pieces)) => pieces[0] = 0U
    _ => fail("expected Ipv6")
  }
  assert_eq(url.hostname(), "[2001:db8::1]")
  assert_true(
    url.host() is Some(Ipv6([0x2001U, 0xdb8U, 0U, 0U, 0U, 0U, 0U, 1U])),
  )
}

///|
test "hosts of equal URLs are equal and hosts of different kinds are not" {
  let a = @url.parse("http://example.com/").host()
  assert_eq(a, @url.parse("http://example.com/x").host())
  assert_true(a != @url.parse("http://127.0.0.1/").host())
}

///|
test "Host shows its kind and value" {
  inspect(
    @url.parse("https://example.com/").host().unwrap(),
    content="Domain(\"example.com\")",
  )
}

///|
test "Host shows an IPv4 address as its 32-bit value" {
  inspect(
    @url.parse("http://127.0.0.1/").host().unwrap(),
    content=(
      #|Ipv4(2130706433)
    ),
  )
}

///|
test "Host shows an IPv6 address as its eight pieces" {
  inspect(
    @url.parse("http://[2001:db8::1]/").host().unwrap(),
    content=(
      #|Ipv6([8193, 3512, 0, 0, 0, 0, 0, 1])
    ),
  )
}

///|
test "Host shows an opaque host" {
  inspect(
    @url.parse("foo://exa%23mple/").host().unwrap(),
    content=(
      #|OpaqueHost("exa%23mple")
    ),
  )
}

///|
test "Ipv6 hosts with the same pieces are equal and with different pieces are not" {
  let a = @url.parse("http://[2001:db8::1]/").host()
  assert_eq(a, @url.parse("http://[2001:0db8:0:0:0:0:0:1]/").host())
  assert_true(a != @url.parse("http://[2001:db8::2]/").host())
}

///|
test "hosts returned by separate calls are independent copies" {
  let url = @url.parse("http://[2001:db8::1]/")
  match url.host() {
    Some(Ipv6(first)) =>
      match url.host() {
        Some(Ipv6(second)) => {
          first[7] = 9U
          assert_eq(second[7], 1U)
        }
        _ => fail("expected Ipv6")
      }
    _ => fail("expected Ipv6")
  }
}

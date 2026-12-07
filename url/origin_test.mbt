///|
test "origin_value is a tuple origin for http, https, ws, wss and ftp" {
  for scheme in ["http", "https", "ws", "wss", "ftp"] {
    let origin = @url.parse("\{scheme}://example.com/a").origin_value()
    assert_true(origin.is_tuple())
    assert_true(origin is Tuple(_, Domain("example.com"), None))
  }
}

///|
test "origin_value drops the scheme default port and keeps an explicit one" {
  assert_true(
    @url.parse("https://example.com:443/").origin_value()
    is Tuple("https", Domain("example.com"), None),
  )
  assert_true(
    @url.parse("https://example.com:8443/").origin_value()
    is Tuple("https", Domain("example.com"), Some(8443)),
  )
  assert_true(
    @url.parse("ftp://example.com:21/").origin_value()
    is Tuple("ftp", Domain("example.com"), None),
  )
  assert_true(
    @url.parse("wss://example.com:444/").origin_value()
    is Tuple("wss", Domain("example.com"), Some(444)),
  )
}

///|
test "origin_value carries an IPv4 and an IPv6 host" {
  assert_true(
    @url.parse("http://127.0.0.1:8080/").origin_value()
    is Tuple("http", Ipv4(0x7F000001U), Some(8080)),
  )
  assert_true(
    @url.parse("http://[::1]/").origin_value()
    is Tuple("http", Ipv6([0U, 0U, 0U, 0U, 0U, 0U, 0U, 1U]), None),
  )
}

///|
test "origin_value of a blob URL with a valid http or https inner URL is the inner origin" {
  assert_true(
    @url.parse("blob:https://example.com:8443/uuid").origin_value()
    is Tuple("https", Domain("example.com"), Some(8443)),
  )
  assert_true(
    @url.parse("blob:http://example.com/uuid").origin_value()
    is Tuple("http", Domain("example.com"), None),
  )
}

///|
test "origin_value of a blob URL with an invalid or non-http inner URL is opaque_origin" {
  assert_true(@url.parse("blob:not a url").origin_value() is Opaque)
  assert_true(
    @url.parse("blob:ftp://example.com/uuid").origin_value() is Opaque,
  )
  assert_true(@url.parse("blob:file:///tmp/a").origin_value() is Opaque)
}

///|
test "origin_value of a file URL and a non-special scheme is opaque_origin" {
  assert_true(@url.parse("file:///tmp/a").origin_value() is Opaque)
  assert_true(@url.parse("foo://example.com/").origin_value() is Opaque)
  assert_true(@url.parse("mailto:a@example.com").origin_value() is Opaque)
}

///|
test "is_tuple distinguishes a tuple origin from an opaque_origin origin" {
  assert_true(@url.parse("https://example.com/").origin_value().is_tuple())
  assert_false(@url.parse("file:///tmp/a").origin_value().is_tuple())
}

///|
test "ascii_serialization matches Url::origin for every supported scheme" {
  let inputs = [
    "http://example.com/", "http://example.com:80/", "http://example.com:81/", "https://example.com:443/",
    "https://example.com:8443/", "ws://example.com/", "wss://example.com:444/", "ftp://example.com/",
    "ftp://example.com:2121/", "http://127.0.0.1:8080/", "http://[2001:db8::1]:8080/",
    "blob:https://example.com/uuid", "blob:not a url", "file:///tmp/a", "foo://example.com/",
    "mailto:a@example.com",
  ]
  for input in inputs {
    let url = @url.parse(input)
    assert_eq(url.origin_value().ascii_serialization(), url.origin())
  }
}

///|
test "ascii_serialization of an opaque_origin origin is null" {
  assert_eq(
    @url.parse("file:///tmp/a").origin_value().ascii_serialization(),
    "null",
  )
  assert_eq(
    @url.parse("foo://example.com/").origin_value().unicode_serialization(),
    "null",
  )
}

///|
test "ascii_serialization brackets an IPv6 host and keeps an explicit port" {
  assert_eq(
    @url.parse("http://[2001:db8::1]:8080/")
    .origin_value()
    .ascii_serialization(),
    "http://[2001:db8::1]:8080",
  )
}

///|
test "an internationalized host is Punycode in ASCII and Unicode in Unicode serialization" {
  let origin = @url.parse("https://例え.jp:8443/").origin_value()
  assert_eq(origin.ascii_serialization(), "https://xn--r8jz45g.jp:8443")
  assert_eq(origin.unicode_serialization(), "https://例え.jp:8443")
}

///|
test "unicode_serialization equals ascii_serialization for hosts without Punycode labels" {
  for
    input in [
      "https://example.com/", "http://127.0.0.1:8080/", "http://[::1]/", "ftp://example.com:2121/",
    ] {
    let origin = @url.parse(input).origin_value()
    assert_eq(origin.unicode_serialization(), origin.ascii_serialization())
  }
}

///|
test "unicode_serialization of a blob URL uses the inner origin" {
  assert_eq(
    @url.parse("blob:https://xn--r8jz45g.jp/uuid")
    .origin_value()
    .unicode_serialization(),
    "https://例え.jp",
  )
}

///|
test "is_same_origin is true for tuple origins with equal scheme, host and port" {
  let a = @url.parse("https://example.com/a").origin_value()
  assert_true(
    a.is_same_origin(@url.parse("https://example.com:443/b").origin_value()),
  )
  assert_true(
    a.is_same_origin(@url.parse("https://EXAMPLE.com/c?x#y").origin_value()),
  )
  assert_true(
    @url.parse("blob:https://example.com/uuid").origin_value().is_same_origin(a),
  )
}

///|
test "is_same_origin is false when scheme, host or port differ" {
  let a = @url.parse("https://example.com/").origin_value()
  assert_false(
    a.is_same_origin(@url.parse("http://example.com/").origin_value()),
  )
  assert_false(
    a.is_same_origin(@url.parse("https://example.org/").origin_value()),
  )
  assert_false(
    a.is_same_origin(@url.parse("https://example.com:8443/").origin_value()),
  )
}

///|
test "is_same_origin is false whenever an opaque_origin origin is involved, even against itself" {
  let opaque_origin = @url.parse("file:///tmp/a").origin_value()
  let tuple = @url.parse("https://example.com/").origin_value()
  assert_false(opaque_origin.is_same_origin(opaque_origin))
  assert_false(opaque_origin.is_same_origin(tuple))
  assert_false(tuple.is_same_origin(opaque_origin))
}

///|
test "mutating the IPv6 pieces of a returned origin does not change the URL" {
  let url = @url.parse("http://[2001:db8::1]/")
  match url.origin_value() {
    Tuple(_, Ipv6(pieces), _) => pieces[0] = 0U
    _ => fail("expected a tuple origin with an Ipv6 host")
  }
  assert_eq(url.origin(), "http://[2001:db8::1]")
}

///|
test "Url::origin keeps returning the serialized String" {
  assert_eq(
    @url.parse("https://example.com:8443/a").origin(),
    "https://example.com:8443",
  )
  assert_eq(@url.parse("file:///tmp/a").origin(), "null")
}

///|
test "unicode_serialization keeps the ASCII host when a Punycode label cannot be decoded" {
  let url = @url.parse("https://xn--99999999999:8443/")
  assert_eq(
    url.origin_value().unicode_serialization(),
    "https://xn--99999999999:8443",
  )
  assert_eq(
    url.origin_value().ascii_serialization(),
    "https://xn--99999999999:8443",
  )
}

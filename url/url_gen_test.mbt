///|
fn pick(items : Array[String]) -> @cq.Generator[String] {
  @cq.elements(items)
}

///|
fn chars_of(pool : String, min : Int32, max : Int32) -> @cq.Generator[String] {
  let cs = pool.to_array()
  @cq.int_range(min, max + 1, inclusive=false).flat_map(fn(n) {
    @cq.elements(cs)
    .array_with_size(n)
    .map(fn(a) {
      let buf = StringBuilder()
      for c in a {
        buf.write_char(c)
      }
      buf.to_string()
    })
  })
}

///|
fn opt(g : @cq.Generator[String], prefix : String) -> @cq.Generator[String] {
  @cq.frequency([(1U, @cq.pure("")), (2U, g.map(fn(s) { prefix + s }))])
}

///|
let alnum : String = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

///|
let tricky : String = "abc XYZ019-._~!$&'()*+,;=:@/?#[]%\"<>`{}|\\^é日🙂"

///|
fn scheme_gen() -> @cq.Generator[String] {
  @cq.frequency([
    (6U, pick(["http", "https", "ws", "wss", "ftp"])),
    (1U, pick(["file"])),
    (2U, pick(["foo", "web+demo", "a-b.c", "git+ssh", "x"])),
  ])
}

///|
fn label_gen() -> @cq.Generator[String] {
  @cq.frequency([
    (6U, chars_of("abcdefghijklmnopqrstuvwxyz0123456789", 1, 8)),
    (2U, chars_of(alnum, 1, 8)),
    (1U, pick(["例え", "münchen", "xn--nxasmq6b", "EXAMPLE", "a-b"])),
  ])
}

///|
fn domain_gen() -> @cq.Generator[String] {
  @cq.int_range(1, 4, inclusive=false).flat_map(fn(n) {
    label_gen().array_with_size(n).map(fn(ls) { ls.join(".") })
  })
}

///|
fn host_gen() -> @cq.Generator[String] {
  @cq.frequency([
    (8U, domain_gen()),
    (
      2U,
      pick([
        "127.0.0.1", "0x7f.1", "0177.0.0.1", "3232235777", "1.2.3", "255.255.255.255",
        "0.0.0.0",
      ]),
    ),
    (
      2U,
      pick([
        "[::1]", "[2001:db8::1]", "[1:2:3:4:5:6:7:8]", "[::ffff:1.2.3.4]", "[0:0:0:0:0:0:0:0]",
        "[2001:DB8:0:0:8:800:200C:417A]",
      ]),
    ),
    (1U, pick(["ex%61mple.com", "EXAMPLE.COM", "localhost"])),
  ])
}

///|
fn userinfo_gen() -> @cq.Generator[String] {
  let part = chars_of(alnum + " :@%é", 1, 6)
  @cq.frequency([
    (4U, @cq.pure("")),
    (1U, part.map(fn(u) { u + "@" })),
    (1U, part.zip_with(part, fn(u, p) { u + ":" + p + "@" })),
  ])
}

///|
fn port_gen() -> @cq.Generator[String] {
  @cq.frequency([
    (4U, @cq.pure("")),
    (1U, pick([":80", ":443", ":21", ":0", ":65535", ":8080"])),
    (1U, @cq.int_range(0, 65536, inclusive=false).map(fn(n) { ":\{n}" })),
  ])
}

///|
fn segment_gen() -> @cq.Generator[String] {
  @cq.frequency([
    (6U, chars_of(alnum + "-_~", 0, 6)),
    (
      1U,
      pick([".", "..", "%2e", "%2E%2e", "a b", "é", "日本", "%zz", "a%20b"]),
    ),
    (1U, chars_of(tricky, 0, 5)),
  ])
}

///|
fn path_gen() -> @cq.Generator[String] {
  @cq.int_range(0, 5, inclusive=false).flat_map(fn(n) {
    segment_gen()
    .array_with_size(n)
    .map(fn(segs) {
      let buf = StringBuilder()
      for s in segs {
        buf.write_string("/" + s)
      }
      buf.to_string()
    })
  })
}

///|
fn query_gen() -> @cq.Generator[String] {
  opt(chars_of(alnum + "=&+ %é'\"<>日", 0, 12), "?")
}

///|
fn fragment_gen() -> @cq.Generator[String] {
  opt(chars_of(tricky, 0, 8), "#")
}

///|
fn authority_gen(scheme : String) -> @cq.Generator[String] {
  if scheme == "file" {
    host_gen().map(fn(h) { scheme + "://" + h })
  } else {
    userinfo_gen().zip_with3(host_gen(), port_gen(), fn(u, h, p) {
      scheme + "://" + u + h + p
    })
  }
}

///|
fn special_url_gen() -> @cq.Generator[String] {
  scheme_gen().flat_map(fn(scheme) {
    authority_gen(scheme).flat_map(fn(authority) {
      path_gen().zip_with3(query_gen(), fragment_gen(), fn(p, q, f) {
        authority + p + q + f
      })
    })
  })
}

///|
fn opaque_url_gen() -> @cq.Generator[String] {
  pick(["mailto", "data", "javascript", "urn", "tel"]).zip_with(
    chars_of(tricky, 0, 10),
    fn(s, rest) { s + ":" + rest },
  )
}

///|
fn url_gen() -> @cq.Generator[String] {
  @cq.frequency([(9U, special_url_gen()), (1U, opaque_url_gen())])
}

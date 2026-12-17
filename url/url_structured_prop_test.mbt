///|
fn check_url(prop : (@url.Url) -> Bool) -> Unit raise Failure {
  @quickcheck.quick_check(
    @quickcheck.forall(url_gen(), fn(s) {
      match @url.parse_maybe(s, None) {
        None => true
        Some(u) => prop(u)
      }
    }),
  )
}

///|
test "property: serializing a parsed URL and re-parsing it is stable" {
  check_url(fn(u) {
    match @url.parse_maybe(u.href(), None) {
      None => false
      Some(u2) => u2.href() == u.href()
    }
  })
}

///|
test "property: re-parsing a serialized URL preserves every component" {
  check_url(fn(u) {
    match @url.parse_maybe(u.href(), None) {
      None => false
      Some(u2) =>
        u2.protocol() == u.protocol() &&
        u2.username() == u.username() &&
        u2.password() == u.password() &&
        u2.hostname() == u.hostname() &&
        u2.port_str() == u.port_str() &&
        u2.pathname() == u.pathname() &&
        u2.search() == u.search() &&
        u2.hash() == u.hash()
    }
  })
}

///|
test "property: assigning href to its own value leaves the URL unchanged" {
  check_url(fn(u) {
    try u.set_href(u.href()) catch {
      _ => false
    } noraise {
      u2 => u2.href() == u.href()
    }
  })
}

///|
test "property: tuple origins serialize identically through both accessors" {
  check_url(fn(u) {
    if u.origin_value().is_tuple() {
      u.origin_value().ascii_serialization() == u.origin()
    } else {
      u.origin() == "null"
    }
  })
}

///|
test "property: a scheme's default port is never serialized explicitly" {
  check_url(fn(u) {
    let default_port = match u.scheme() {
      "http" | "ws" => Some(80)
      "https" | "wss" => Some(443)
      "ftp" => Some(21)
      _ => None
    }
    default_port is None || u.port() != default_port
  })
}

///|
test "property: every setter yields a URL that re-parses to the same href" {
  @quickcheck.quick_check(
    @quickcheck.forall(
      url_gen().zip(
        @cq.elements(["a", "b c", "é", "%zz", "/x/../y", "?q#f", "8080", ""]),
      ),
      fn(pair) {
        let (s, v) = pair
        match @url.parse_maybe(s, None) {
          None => true
          Some(u) =>
            [
              u.set_hash(v),
              u.set_search(v),
              u.set_pathname(v),
              u.set_port(v),
              u.set_hostname(v),
              u.set_username(v),
              u.set_password(v),
            ]
            .iter()
            .all(fn(r) {
              match @url.parse_maybe(r.href(), None) {
                None => false
                Some(r2) => r2.href() == r.href()
              }
            })
        }
      },
    ),
  )
}

///|
test "property: search parameters survive a serialize and parse cycle" {
  check_url(fn(u) {
    let once = u.search_params().to_string()
    @url.UrlSearchParams::from_string(once).to_string() == once
  })
}

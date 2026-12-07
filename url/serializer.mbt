///|
fn write_credentials(buf : StringBuilder, url : Url) -> Unit {
  if url.username != "" || url.password != "" {
    buf.write_string(url.username)
    if url.password != "" {
      buf.write_char(':')
      buf.write_string(url.password)
    }
    buf.write_char('@')
  }
}

///|
fn write_query(buf : StringBuilder, query : String?) -> Unit {
  match query {
    Some(q) => {
      buf.write_char('?')
      buf.write_string(q)
    }
    None => ()
  }
}

///|
fn write_fragment(buf : StringBuilder, fragment : String?) -> Unit {
  match fragment {
    Some(f) => {
      buf.write_char('#')
      buf.write_string(f)
    }
    None => ()
  }
}

///|
fn write_port(buf : StringBuilder, port : Int32?) -> Unit {
  match port {
    Some(p) => {
      buf.write_char(':')
      buf.write_string(p.to_string())
    }
    None => ()
  }
}

///|
fn write_authority_components(buf : StringBuilder, url : Url, h : Host) -> Unit {
  write_credentials(buf, url)
  buf.write_string(@host.serialize_host(h))
  write_port(buf, url.port)
}

///|
/// Returns the full serialized URL string.
pub fn Url::href(self : Url) -> String {
  let buf = StringBuilder()
  buf.write_string(self.scheme)
  buf.write_char(':')
  match self.host {
    None => ()
    Some(h) => {
      buf.write_string("//")
      write_authority_components(buf, self, h)
    }
  }
  match self.path {
    Opaque(s) => buf.write_string(s)
    Segments(segs) =>
      if segs.is_empty() {
        if self.host != None && is_special_scheme(self.scheme) {
          buf.write_char('/')
        }
      } else {
        if self.host == None && segs.length() > 1 && segs[0] == "" {
          buf.write_string("/.")
        }
        for seg in segs {
          buf.write_char('/')
          buf.write_string(seg)
        }
      }
  }
  write_query(buf, self.query)
  write_fragment(buf, self.fragment)
  buf.to_string()
}

///|
/// Returns the serialized origin of this URL, or `"null"` for opaque origins.
pub fn Url::origin(self : Url) -> String {
  if is_special_scheme(self.scheme) && self.scheme != "file" {
    let buf = StringBuilder()
    buf.write_string(self.scheme)
    buf.write_string("://")
    match self.host {
      Some(h) => buf.write_string(@host.serialize_host(h))
      None => ()
    }
    write_port(buf, self.port)
    buf.to_string()
  } else if self.scheme == "blob" {
    let inner = parse_with_base(self.pathname(), None) catch {
      _ => return "null"
    }
    if inner.scheme != "http" && inner.scheme != "https" {
      "null"
    } else {
      inner.origin()
    }
  } else {
    "null"
  }
}

///|
/// Returns the origin of this URL as a typed value.
///
/// `http`, `https`, `ws`, `wss` and `ftp` URLs have a tuple origin. A `blob:`
/// URL has the origin of its inner `http` or `https` URL. Every other URL, and
/// a `blob:` URL whose inner URL is invalid, has an opaque origin.
///
/// The returned `Origin` can be pattern matched but not constructed by
/// callers. IPv6 pieces are copied, so mutating them does not affect the URL.
///
/// ### Example
///
/// ```mbt check
/// test {
///   let origin = @url.parse("https://例え.jp:8443/a").origin_value()
///   inspect(origin.is_tuple(), content="true")
///   inspect(origin.ascii_serialization(), content="https://xn--r8jz45g.jp:8443")
///   inspect(origin.unicode_serialization(), content="https://例え.jp:8443")
/// }
/// ```
pub fn Url::origin_value(self : Url) -> Origin {
  if is_special_scheme(self.scheme) && self.scheme != "file" {
    match self.host {
      Some(h) => Tuple(self.scheme, h.copy(), self.port)
      None => Opaque
    }
  } else if self.scheme == "blob" {
    let inner = parse_with_base(self.pathname(), None) catch {
      _ => return Opaque
    }
    if inner.scheme != "http" && inner.scheme != "https" {
      Opaque
    } else {
      inner.origin_value()
    }
  } else {
    Opaque
  }
}

///|
/// Returns `true` when this origin is a tuple origin of scheme, host and port.
pub fn Origin::is_tuple(self : Origin) -> Bool {
  self is Tuple(_, _, _)
}

///|
/// Returns the ASCII serialization, or `"null"` for an opaque origin.
///
/// For every URL the parser can produce, this equals `Url::origin`.
pub fn Origin::ascii_serialization(self : Origin) -> String {
  self.serialize(@host.serialize_host)
}

///|
/// Returns the Unicode serialization, or `"null"` for an opaque origin.
///
/// A domain host is converted with IDNA to-Unicode; when the conversion fails,
/// the ASCII form of the host is kept.
pub fn Origin::unicode_serialization(self : Origin) -> String {
  self.serialize(fn(host) {
    match host {
      Domain(name) => @idna.domain_to_unicode(name) catch { _ => name }
      other => @host.serialize_host(other)
    }
  })
}

///|
fn Origin::serialize(self : Origin, host_text : (Host) -> String) -> String {
  match self {
    Opaque => "null"
    Tuple(scheme, host, port) => {
      let buf = StringBuilder()
      buf.write_string(scheme)
      buf.write_string("://")
      buf.write_string(host_text(host))
      write_port(buf, port)
      buf.to_string()
    }
  }
}

///|
/// Returns `true` when both origins are tuple origins with the same scheme,
/// host and port.
///
/// Two opaque origins are never the same origin, so this returns `false` for
/// any opaque origin, even when comparing an origin with itself
/// (`o.is_same_origin(o)` is `false`). This differs from the URL Standard,
/// where an opaque origin is the same origin as itself, because an immutable
/// value has no identity to compare.
pub fn Origin::is_same_origin(self : Origin, other : Origin) -> Bool {
  match (self, other) {
    (Tuple(s1, h1, p1), Tuple(s2, h2, p2)) => s1 == s2 && h1 == h2 && p1 == p2
    _ => false
  }
}

///|
/// Returns the scheme followed by a colon (e.g. `"https:"`).
pub fn Url::protocol(self : Url) -> String {
  self.scheme + ":"
}

///|
/// Returns the serialized host without port; IPv6 addresses are bracketed.
pub fn Url::hostname(self : Url) -> String {
  match self.host {
    Some(h) => @host.serialize_host(h)
    None => ""
  }
}

///|
/// Returns the serialized host with port if present (e.g. `"example.com:8080"`).
pub fn Url::host_str(self : Url) -> String {
  match self.host {
    None => ""
    Some(h) => {
      let serialized = @host.serialize_host(h)
      match self.port {
        None => serialized
        Some(p) => serialized + ":" + p.to_string()
      }
    }
  }
}

///|
/// Returns the port as a decimal string, or `""` when absent.
pub fn Url::port_str(self : Url) -> String {
  match self.port {
    None => ""
    Some(p) => p.to_string()
  }
}

///|
/// Returns the serialized path (e.g. `"/path/to/resource"`).
pub fn Url::pathname(self : Url) -> String {
  match self.path {
    Opaque(s) => s
    Segments(segs) =>
      if segs.is_empty() {
        if is_special_scheme(self.scheme) {
          "/"
        } else {
          ""
        }
      } else {
        let buf = StringBuilder()
        for seg in segs {
          buf.write_char('/')
          buf.write_string(seg)
        }
        buf.to_string()
      }
  }
}

///|
/// Returns the query string prefixed with `"?"`, or `""` when absent or empty.
pub fn Url::search(self : Url) -> String {
  match self.query {
    None | Some("") => ""
    Some(q) => "?" + q
  }
}

///|
/// Returns the fragment prefixed with `"#"`, or `""` when absent or empty.
pub fn Url::hash(self : Url) -> String {
  match self.fragment {
    None | Some("") => ""
    Some(f) => "#" + f
  }
}

///|
pub impl Show for Url with fn output(self, logger) {
  logger.write_string(self.href())
}

///|
pub extend Url with Show::{to_string, output}

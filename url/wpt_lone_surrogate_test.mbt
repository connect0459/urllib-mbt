///|
fn utf16_string(units : Array[Int32]) -> String {
  let out = StringBuilder()
  for unit in units {
    out.write_char(unit.unsafe_to_char())
  }
  out.to_string()
}

///|
fn load_json_array_sanitized(path : String) -> Array[Json] raise {
  let content = @fs.read_file_to_string(path)
  match @json.parse(sanitize_unpaired_surrogates(content)) {
    Array(a) => a
    _ => fail("expected JSON array in \{path}")
  }
}

///|
fn expected_field(obj : Map[String, Json], key : String) -> String raise {
  match obj.get(key) {
    Some(String(s)) => s
    _ => fail("missing or non-string '\{key}' field")
  }
}

///|
test "WPT IdnaTestV2-removed: names dropped from IdnaTestV2 still convert as recorded" {
  let items = load_json_array_sanitized(
    "wpt/url/resources/IdnaTestV2-removed.json",
  )
  let failures : Array[String] = []
  let mut total = 0
  for item in items {
    guard item is Object(obj) else { continue }
    total += 1
    let input = expected_field(obj, "input")
    let parsed = @url.parse_maybe("https://" + input + "/x", None)
    match (obj.get("output"), parsed) {
      (Some(Null), None) => ()
      (Some(Null), Some(url)) =>
        failures.push("input=\{input} expected failure but got \{url.href()}")
      (Some(String(output)), Some(url)) =>
        if url.host_str() != output ||
          url.hostname() != output ||
          url.pathname() != "/x" ||
          url.href() != "https://" + output + "/x" {
          failures.push(
            "input=\{input} expected host \{output} got \{url.href()}",
          )
        }
      (_, _) => failures.push("input=\{input} unexpected outcome")
    }
  }
  println(
    "WPT IdnaTestV2-removed: \{total - failures.length()}/\{total} passed",
  )
  assert_true(total > 0)
  assert_eq(failures, [])
}

///|
test "WPT urltestdata-javascript-only: lone surrogates in input and base become U+FFFD" {
  let items = load_json_array_sanitized(
    "wpt/url/resources/urltestdata-javascript-only.json",
  )
  let records = items.filter(fn(item) { item is Object(_) })
  let supplementary_run = [
    0xD800, 0xD801, 0xDFFE, 0xDFFF, 0xFDD0, 0xFDCF, 0xFDEF, 0xFDF0, 0xFFFE, 0xFFFF,
  ]
  let inputs : Array[(String, String?)] = [
    (
      "http://example.com/" +
      utf16_string(supplementary_run) +
      "?" +
      utf16_string(supplementary_run),
      None,
    ),
    ("b/c", Some("http://example.com/" + utf16_string([0xD801]) + "/b")),
    ("http://www.google.com/asdf#" + utf16_string([0xD800]), None),
  ]
  assert_eq(records.length(), inputs.length())
  for i in 0..<inputs.length() {
    guard records[i] is Object(expected) else { fail("expected object") }
    let (input, base) = inputs[i]
    let base_url = match base {
      Some(b) => Some(@url.parse(b))
      None => None
    }
    let url = @url.parse_with_base(input, base_url)
    for
      field in [
        "href", "protocol", "username", "password", "host", "hostname", "port", "pathname",
        "search", "hash",
      ] {
      assert_eq(url_field(url, field), expected_field(expected, field))
    }
    assert_eq(url.origin(), expected_field(expected, "origin"))
  }
}

///|
test "WPT url-setters-lone-surrogates (ported from the .any.js file): setters replace lone surrogates with U+FFFD" {
  let lone_pair = utf16_string([0xDC01, 0xD802])
  let base = @url.parse("http://example.net/")
  let pathname = base.set_pathname(lone_pair + "a")
  assert_eq(pathname.href(), "http://example.net/%EF%BF%BD%EF%BF%BDa")
  assert_eq(pathname.pathname(), "/%EF%BF%BD%EF%BF%BDa")
  let search = base.set_search(lone_pair + "a")
  assert_eq(search.href(), "http://example.net/?%EF%BF%BD%EF%BF%BDa")
  assert_eq(search.search(), "?%EF%BF%BD%EF%BF%BDa")
  let hash = base.set_hash(lone_pair + "a")
  assert_eq(hash.href(), "http://example.net/#%EF%BF%BD%EF%BF%BDa")
  assert_eq(hash.hash(), "#%EF%BF%BD%EF%BF%BDa")
  let host = base.set_host("exa" + lone_pair + "mple.com")
  assert_eq(host.href(), "http://example.net/")
  assert_eq(host.host_str(), "example.net")
  let hostname = base.set_hostname("exa" + lone_pair + "mple.com")
  assert_eq(hostname.href(), "http://example.net/")
  assert_eq(hostname.hostname(), "example.net")
}

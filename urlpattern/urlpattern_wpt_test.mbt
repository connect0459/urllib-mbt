///|
fn hex_digit_value(c : Char) -> Int32? {
  let n = c.to_int()
  if n >= '0'.to_int() && n <= '9'.to_int() {
    Some(n - '0'.to_int())
  } else if n >= 'a'.to_int() && n <= 'f'.to_int() {
    Some(n - 'a'.to_int() + 10)
  } else if n >= 'A'.to_int() && n <= 'F'.to_int() {
    Some(n - 'A'.to_int() + 10)
  } else {
    None
  }
}

///|
/// Reads the hex value of a `\uXXXX` escape starting at `at` in `s`, or
/// `None` if `s[at..]` is not such an escape.
fn unicode_escape_value(s : String, at : Int32) -> Int32? {
  if at + 5 >= s.length() {
    return None
  }
  if s.get_char(at) != Some('\\') || s.get_char(at + 1) != Some('u') {
    return None
  }
  let mut value = 0
  for i in 0..<4 {
    match s.get_char(at + 2 + i) {
      Some(c) =>
        match hex_digit_value(c) {
          Some(v) => value = value * 16 + v
          None => return None
        }
      None => return None
    }
  }
  Some(value)
}

///|
/// Replaces unpaired UTF-16 surrogate `\uXXXX` escapes with U+FFFD so that
/// `@json.parse` accepts WPT fixtures that deliberately embed invalid
/// Unicode as malformed-input test cases; `@json.parse` now rejects unpaired
/// surrogate escapes outright (moonbitlang/core CHANGELOG, `@json.parse`
/// breaking change). The replacement preserves each case's "not a
/// well-formed character" intent without changing the fixture's structure.
fn sanitize_unpaired_surrogates(text : String) -> String {
  let n = text.length()
  let out = StringBuilder()
  let mut i = 0
  while i < n {
    let c = text.get_char(i).unwrap_or('\u{0}')
    if c != '\\' {
      out.write_char(c)
      i = i + (if c.to_int() > 0xFFFF { 2 } else { 1 })
      continue
    }
    match unicode_escape_value(text, i) {
      Some(v) if v >= 0xD800 && v <= 0xDBFF =>
        match unicode_escape_value(text, i + 6) {
          Some(v2) if v2 >= 0xDC00 && v2 <= 0xDFFF => {
            out.write_string(text[i:i + 12].to_owned())
            i = i + 12
          }
          _ => {
            out.write_string("\\ufffd")
            i = i + 6
          }
        }
      Some(v) if v >= 0xDC00 && v <= 0xDFFF => {
        out.write_string("\\ufffd")
        i = i + 6
      }
      Some(_) => {
        out.write_string(text[i:i + 6].to_owned())
        i = i + 6
      }
      None =>
        if i + 1 < n {
          out.write_string(text[i:i + 2].to_owned())
          i = i + 2
        } else {
          out.write_char(c)
          i = i + 1
        }
    }
  }
  out.to_string()
}

///|
test "fixture sanitizer keeps supplementary-plane characters intact" {
  let text = "[\"a\u{20000}b\"]"
  assert_eq(sanitize_unpaired_surrogates(text), text)
}

///|
fn load_urlpattern_testdata() -> Array[Json] raise {
  let content = @fs.read_file_to_string(
    "wpt/urlpattern/resources/urlpatterntestdata.json",
  )
  let json = @json.parse(sanitize_unpaired_surrogates(content))
  match json {
    Array(a) => a
    _ => fail("expected JSON array")
  }
}

///|
fn extract_str_opt(obj : Map[String, Json], key : String) -> String? {
  match obj.get(key) {
    Some(String(s)) => Some(s)
    _ => None
  }
}

///|
fn extract_ignore_case(obj : Map[String, Json]) -> Bool {
  obj.get("ignoreCase") is Some(True)
}

///|
fn build_init_from_obj(obj : Map[String, Json]) -> @urlpattern.UrlPatternInit {
  @urlpattern.UrlPatternInit::new(
    protocol=extract_str_opt(obj, "protocol"),
    username=extract_str_opt(obj, "username"),
    password=extract_str_opt(obj, "password"),
    hostname=extract_str_opt(obj, "hostname"),
    port=extract_str_opt(obj, "port"),
    pathname=extract_str_opt(obj, "pathname"),
    search=extract_str_opt(obj, "search"),
    hash=extract_str_opt(obj, "hash"),
    base_url=extract_str_opt(obj, "baseURL"),
  )
}

///|
fn get_component_pattern(
  pattern : @urlpattern.UrlPattern,
  name : String,
) -> String? {
  match name {
    "protocol" => Some(pattern.get_protocol())
    "username" => Some(pattern.get_username())
    "password" => Some(pattern.get_password())
    "hostname" => Some(pattern.get_hostname())
    "port" => Some(pattern.get_port())
    "pathname" => Some(pattern.get_pathname())
    "search" => Some(pattern.get_search())
    "hash" => Some(pattern.get_hash())
    _ => None
  }
}

///|
let component_names : Array[String] = [
  "protocol", "username", "password", "hostname", "port", "pathname", "search", "hash",
]

///|
priv enum Construction {
  Built(@urlpattern.UrlPattern)
  Rejected(String)
  NoApi
}

///|
priv enum Execution {
  Ran(Bool, @urlpattern.UrlPatternResult?)
  NoExecApi
}

///|
priv enum EntryOutcome {
  Passed
  Failed(String)
  Unrepresentable
}

///|
let known_regex_engine_limitations : Array[Int32] = [351, 352, 353, 354]

///|
fn construct_from_init(
  obj : Map[String, Json],
  ignore_case : Bool,
) -> Construction {
  try
    @urlpattern.UrlPattern::from_init(build_init_from_obj(obj), ignore_case~)
  catch {
    err => Rejected(err.to_string())
  } noraise {
    pattern => Built(pattern)
  }
}

///|
fn construct_from_string(
  text : String,
  base : String?,
  ignore_case : Bool,
) -> Construction {
  try @urlpattern.UrlPattern::from_string(text, base, ignore_case~) catch {
    err => Rejected(err.to_string())
  } noraise {
    pattern => Built(pattern)
  }
}

///|
fn construct_pattern(args : Array[Json]) -> Construction {
  match args {
    [] => construct_from_init(Map([]), false)
    [Object(o)] => construct_from_init(o, false)
    [Object(o), Object(opts)] =>
      construct_from_init(o, extract_ignore_case(opts))
    [String(s)] => construct_from_string(s, None, false)
    [String(s), String(base)] => construct_from_string(s, Some(base), false)
    [String(s), Object(opts)] =>
      construct_from_string(s, None, extract_ignore_case(opts))
    [String(s), String(base), Object(opts)] =>
      construct_from_string(s, Some(base), extract_ignore_case(opts))
    _ => NoApi
  }
}

///|
fn execute_inputs(
  pattern : @urlpattern.UrlPattern,
  inputs : Array[Json],
) -> Execution {
  match inputs {
    [] => {
      let init = @urlpattern.UrlPatternInit::new()
      Ran(pattern.test_init(init), pattern.exec_init(init))
    }
    [String(u)] => Ran(pattern.test_url(u), pattern.exec_url(u))
    [String(u), String(b)] =>
      Ran(pattern.test_url(u, base_url=b), pattern.exec_url(u, base_url=b))
    [Object(o)] => {
      let init = build_init_from_obj(o)
      Ran(pattern.test_init(init), pattern.exec_init(init))
    }
    _ => NoExecApi
  }
}

///|
fn string_items(value : Json?) -> Array[String] {
  match value {
    Some(Array(items)) =>
      items.filter_map(fn(item) {
        match item {
          String(s) => Some(s)
          _ => None
        }
      })
    _ => []
  }
}

///|
fn non_empty_string(obj : Map[String, Json], key : String) -> String? {
  match obj.get(key) {
    Some(String(s)) if s != "" => Some(s)
    _ => None
  }
}

///|
fn earlier_components(component : String) -> Array[String] {
  match component {
    "hostname" => ["protocol"]
    "port" => ["protocol", "hostname"]
    "pathname" => ["protocol", "hostname", "port"]
    "search" => ["protocol", "hostname", "port", "pathname"]
    "hash" => ["protocol", "hostname", "port", "pathname", "search"]
    _ => []
  }
}

///|
fn base_url_component(base : String, component : String) -> String? {
  guard @url.parse_maybe(base, None) is Some(url) else { return None }
  match component {
    "protocol" => Some(url.scheme())
    "hostname" => Some(url.hostname())
    "port" => Some(url.port_str())
    "pathname" => Some(url.pathname())
    "search" => Some(@pe.strip_leading_char(url.search(), '?'))
    "hash" => Some(@pe.strip_leading_char(url.hash(), '#'))
    _ => None
  }
}

///|
fn expected_component_pattern(
  item : Map[String, Json],
  args : Array[Json],
  component : String,
) -> String {
  if item.get("expected_obj") is Some(Object(expected_obj)) &&
    expected_obj.get(component) is Some(String(explicit)) {
    return explicit
  }
  if string_items(item.get("exactly_empty_components")).contains(component) {
    return ""
  }
  let first : Map[String, Json]? = match args {
    [Object(o), ..] => Some(o)
    _ => None
  }
  if first is Some(o) {
    if non_empty_string(o, component) is Some(given) {
      return given
    }
    if earlier_components(component).any(fn(c) { o.get(c) is Some(_) }) {
      return "*"
    }
  }
  let base : String? = match (first, args) {
    (Some(o), _) if non_empty_string(o, "baseURL") is Some(b) => Some(b)
    (_, [_, String(b), ..]) => Some(b)
    _ => None
  }
  if component != "username" && component != "password" {
    if base is Some(b) && base_url_component(b, component) is Some(value) {
      return value
    }
  }
  "*"
}

///|
fn component_result_of(
  result : @urlpattern.UrlPatternResult,
  component : String,
) -> @urlpattern.UrlPatternComponentResult? {
  match component {
    "protocol" => result.protocol()
    "username" => result.username()
    "password" => result.password()
    "hostname" => result.hostname()
    "port" => result.port()
    "pathname" => result.pathname()
    "search" => result.search()
    "hash" => result.hash()
    _ => None
  }
}

///|
fn expected_groups_of(groups : Map[String, Json]) -> Map[String, String?] {
  let out : Map[String, String?] = Map([])
  for key, value in groups {
    out[key] = match value {
      String(s) => Some(s)
      _ => None
    }
  }
  out
}

///|
fn describe_group(value : String?) -> String {
  match value {
    Some(s) => "'\{s}'"
    None => "undefined"
  }
}

///|
fn check_component_exact(
  item : Map[String, Json],
  expected_match : Map[String, Json],
  result : @urlpattern.UrlPatternResult,
  component : String,
) -> String? {
  let (expected_input, expected_groups) = match expected_match.get(component) {
    Some(Object(o)) => {
      let input = match o.get("input") {
        Some(String(s)) => s
        _ => ""
      }
      let groups = match o.get("groups") {
        Some(Object(g)) => expected_groups_of(g)
        _ => Map([])
      }
      (input, groups)
    }
    _ => {
      let groups : Map[String, String?] = Map([])
      if !string_items(item.get("exactly_empty_components")).contains(component) {
        groups["0"] = Some("")
      }
      ("", groups)
    }
  }
  guard component_result_of(result, component) is Some(actual) else {
    return Some("exec() result for \{component} is missing")
  }
  if actual.input() != expected_input {
    return Some(
      "exec() result for \{component}: input expected '\{expected_input}' got '\{actual.input()}'",
    )
  }
  let actual_groups = actual.groups()
  if actual_groups.length() != expected_groups.length() {
    return Some(
      "exec() result for \{component}: group count expected \{expected_groups.length()} got \{actual_groups.length()}",
    )
  }
  for key, expected_value in expected_groups {
    match actual_groups.get(key) {
      Some(actual_value) =>
        if actual_value != expected_value {
          return Some(
            "exec() result for \{component}: group '\{key}' expected \{describe_group(expected_value)} got \{describe_group(actual_value)}",
          )
        }
      None =>
        return Some("exec() result for \{component}: group '\{key}' is missing")
    }
  }
  None
}

///|
fn check_result_inputs(
  expected : Array[Json],
  result : @urlpattern.UrlPatternResult,
) -> String? {
  let actual = result.inputs()
  if actual.length() != expected.length() {
    return Some(
      "exec() result.inputs.length expected \{expected.length()} got \{actual.length()}",
    )
  }
  for i in 0..<actual.length() {
    match (actual[i], expected[i]) {
      (Str(got), String(want)) =>
        if got != want {
          return Some(
            "exec() result.inputs[\{i}] expected '\{want}' got '\{got}'",
          )
        }
      (Init(got), Object(want)) => {
        let want_repr = @debug.render(
          @urlpattern.UrlPatternInit::to_repr(build_init_from_obj(want)),
        )
        let got_repr = @debug.render(@urlpattern.UrlPatternInit::to_repr(got))
        if got_repr != want_repr {
          return Some(
            "exec() result.inputs[\{i}] expected \{want_repr} got \{got_repr}",
          )
        }
      }
      _ => return Some("exec() result.inputs[\{i}] has an unexpected kind")
    }
  }
  None
}

///|
fn check_match_expectation(
  item : Map[String, Json],
  inputs : Array[Json],
  pattern : @urlpattern.UrlPattern,
) -> EntryOutcome {
  let (tested, result) = match execute_inputs(pattern, inputs) {
    Ran(tested, result) => (tested, result)
    NoExecApi => return Unrepresentable
  }
  let expected = item.get("expected_match")
  let expect_match = match expected {
    Some(Object(_)) => true
    _ => false
  }
  if tested != expect_match {
    return Failed("test() expected \{expect_match} got \{tested}")
  }
  match (result, expected) {
    (None, Some(Object(_))) => Failed("exec() returned no match")
    (Some(_), Some(Object(_))) => {
      let result = result.unwrap()
      let expected_match = match expected {
        Some(Object(o)) => o
        _ => Map([])
      }
      let expected_inputs = match expected_match.get("inputs") {
        Some(Array(a)) => a
        _ => inputs
      }
      if check_result_inputs(expected_inputs, result) is Some(msg) {
        return Failed(msg)
      }
      for component in component_names {
        if check_component_exact(item, expected_match, result, component)
          is Some(msg) {
          return Failed(msg)
        }
      }
      Passed
    }
    (None, _) => Passed
    (Some(_), _) => Failed("exec() matched but no match was expected")
  }
}

///|
fn run_entry(item : Map[String, Json]) -> EntryOutcome {
  let args = match item.get("pattern") {
    Some(Array(a)) => a
    _ => return Failed("entry has no pattern array")
  }
  let expects_construction_error = item.get("expected_obj")
    is Some(String("error"))
  match construct_pattern(args) {
    NoApi => Unrepresentable
    Rejected(msg) =>
      if expects_construction_error {
        Passed
      } else {
        Failed("constructor rejected a valid pattern: \{msg}")
      }
    Built(pattern) => {
      if expects_construction_error {
        return Failed("constructor accepted an invalid pattern")
      }
      for component in component_names {
        let expected = expected_component_pattern(item, args, component)
        let actual = get_component_pattern(pattern, component).unwrap_or("")
        if actual != expected {
          return Failed(
            "compiled pattern property '\{component}' expected '\{expected}' got '\{actual}'",
          )
        }
      }
      let inputs = match item.get("inputs") {
        Some(Array(a)) => a
        _ => []
      }
      check_match_expectation(item, inputs, pattern)
    }
  }
}

///|
test "WPT URLPattern: every vendored case is verified or listed as unrepresentable" {
  let items = load_urlpattern_testdata()
  let failures : Array[String] = []
  let unrepresentable : Array[Int32] = []
  let regex_limited : Array[Int32] = []
  let mut passed = 0
  for index, raw_item in items {
    guard raw_item is Object(item) else { continue }
    match run_entry(item) {
      Passed => passed += 1
      Failed(msg) =>
        if known_regex_engine_limitations.contains(index) &&
          msg.contains("invalid regex") {
          regex_limited.push(index)
        } else {
          failures.push("#\{index} \{msg} :: \{Json::stringify(raw_item)}")
        }
      Unrepresentable => unrepresentable.push(index)
    }
  }
  println(
    "WPT URLPattern urlpatterntestdata: \{passed}/\{items.length()} verified (\{unrepresentable.length()} unrepresentable, \{regex_limited.length()} regex-engine limited)",
  )
  if failures.length() > 0 {
    fail(
      "WPT URLPattern failures (\{failures.length()}):\n  - " +
      failures.join("\n  - "),
    )
  }
  assert_eq(unrepresentable, [213, 283, 347])
  assert_eq(regex_limited, known_regex_engine_limitations)
}

///|
test "WPT URLPattern constructor: unclosed tokens in a URL string are rejected" {
  for text in ["https://example.org/%(", "https://example.org/%(("] {
    assert_true(
      try @urlpattern.UrlPattern::from_string(text, None) catch {
        _ => true
      } noraise {
        _ => false
      },
    )
  }
  assert_true(
    try
      @urlpattern.UrlPattern::from_string("(\\", Some("https://example.org"))
    catch {
      _ => true
    } noraise {
      _ => false
    },
  )
}

///|
test "WPT URLPattern constructor: omitting every component yields wildcard patterns" {
  let pattern = @urlpattern.UrlPattern::from_init(
    @urlpattern.UrlPatternInit::new(),
  )
  for component in component_names {
    assert_eq(get_component_pattern(pattern, component), Some("*"))
  }
}

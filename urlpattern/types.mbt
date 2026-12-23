///|
/// Per-component pattern strings used to construct a `UrlPattern`.
/// Each field is a pattern string for the corresponding URL component;
/// `None` means "use the wildcard default".
#derive(Debug)
struct UrlPatternInit {
  protocol : String?
  username : String?
  password : String?
  hostname : String?
  port : String?
  pathname : String?
  search : String?
  hash : String?
  base_url : String?
}

///|
pub extend UrlPatternInit with @moonbitlang/core/debug.Debug::{to_repr}

///|
/// Creates a `UrlPatternInit` with per-component pattern strings; all fields
/// default to `None` (wildcard) when omitted.
pub fn UrlPatternInit::new(
  protocol~ : String? = None,
  username~ : String? = None,
  password~ : String? = None,
  hostname~ : String? = None,
  port~ : String? = None,
  pathname~ : String? = None,
  search~ : String? = None,
  hash~ : String? = None,
  base_url~ : String? = None,
) -> UrlPatternInit {
  {
    protocol,
    username,
    password,
    hostname,
    port,
    pathname,
    search,
    hash,
    base_url,
  }
}

///|
/// Input accepted by `exec` and `test` methods: either a URL string or a
/// per-component `UrlPatternInit`.
#derive(Debug)
pub enum UrlPatternInput {
  Str(String)
  Init(UrlPatternInit)
}

///|
pub extend UrlPatternInput with @moonbitlang/core/debug.Debug::{to_repr}

///|
/// Match result for a single URL component: the matched input string and a
/// map of named capture group names to their matched values.
#derive(Debug)
struct UrlPatternComponentResult {
  input : String
  groups : Map[String, String?]
}

///|
pub extend UrlPatternComponentResult with @moonbitlang/core/debug.Debug::{
  to_repr,
}

///|
/// Returns the input string that was matched against this component's pattern.
pub fn UrlPatternComponentResult::input(
  self : UrlPatternComponentResult,
) -> String {
  self.input
}

///|
/// Returns the map of named capture group names to their matched values.
pub fn UrlPatternComponentResult::groups(
  self : UrlPatternComponentResult,
) -> Map[String, String?] {
  self.groups
}

///|
/// Aggregate match result returned by `exec_url` and `exec_init`, containing
/// per-component results for every URL component.
#derive(Debug)
struct UrlPatternResult {
  inputs : Array[UrlPatternInput]
  protocol : UrlPatternComponentResult?
  username : UrlPatternComponentResult?
  password : UrlPatternComponentResult?
  hostname : UrlPatternComponentResult?
  port : UrlPatternComponentResult?
  pathname : UrlPatternComponentResult?
  search : UrlPatternComponentResult?
  hash : UrlPatternComponentResult?
}

///|
pub extend UrlPatternResult with @moonbitlang/core/debug.Debug::{to_repr}

///|
/// Returns the inputs array that was matched against this pattern.
pub fn UrlPatternResult::inputs(
  self : UrlPatternResult,
) -> Array[UrlPatternInput] {
  self.inputs
}

///|
/// Returns the match result for the `protocol` component, or `None`.
pub fn UrlPatternResult::protocol(
  self : UrlPatternResult,
) -> UrlPatternComponentResult? {
  self.protocol
}

///|
/// Returns the match result for the `username` component, or `None`.
pub fn UrlPatternResult::username(
  self : UrlPatternResult,
) -> UrlPatternComponentResult? {
  self.username
}

///|
/// Returns the match result for the `password` component, or `None`.
pub fn UrlPatternResult::password(
  self : UrlPatternResult,
) -> UrlPatternComponentResult? {
  self.password
}

///|
/// Returns the match result for the `hostname` component, or `None`.
pub fn UrlPatternResult::hostname(
  self : UrlPatternResult,
) -> UrlPatternComponentResult? {
  self.hostname
}

///|
/// Returns the match result for the `port` component, or `None`.
pub fn UrlPatternResult::port(
  self : UrlPatternResult,
) -> UrlPatternComponentResult? {
  self.port
}

///|
/// Returns the match result for the `pathname` component, or `None`.
pub fn UrlPatternResult::pathname(
  self : UrlPatternResult,
) -> UrlPatternComponentResult? {
  self.pathname
}

///|
/// Returns the match result for the `search` component, or `None`.
pub fn UrlPatternResult::search(
  self : UrlPatternResult,
) -> UrlPatternComponentResult? {
  self.search
}

///|
/// Returns the match result for the `hash` component, or `None`.
pub fn UrlPatternResult::hash(
  self : UrlPatternResult,
) -> UrlPatternComponentResult? {
  self.hash
}

///|
/// Error raised when a `UrlPattern` cannot be constructed due to an invalid pattern.
pub suberror UrlPatternError {
  UrlPatternError(String)
}

///|
pub impl Show for UrlPatternError with fn output(self, logger) {
  match self {
    UrlPatternError(msg) => logger.write_string("UrlPatternError: " + msg)
  }
}

///|
pub extend UrlPatternError with Show::{to_string, output}

///|
/// Identifies one of the eight URL components a `UrlPattern` operates on.
/// Used by `UrlPattern::compare_component` and `UrlPattern::generate` to
/// select which part of the pattern to act on.
#derive(Eq, Debug)
pub(all) enum UrlPatternComponent {
  Protocol
  Username
  Password
  Hostname
  Port
  Pathname
  Search
  Hash
}

///|
pub extend UrlPatternComponent with Eq::{not_equal, equal}

///|
pub extend UrlPatternComponent with @moonbitlang/core/debug.Debug::{to_repr}

///|
priv struct CompiledComponent {
  pattern : String
  regex : @string.Regex
  group_names : Array[String]
  group_strips : Array[(String, String)]
  parts : Array[Part]
  has_regexp_groups : Bool
  kind : ComponentKind
}

///|
/// A compiled WHATWG URL pattern that matches and extracts named groups from URLs.
struct UrlPattern {
  protocol : CompiledComponent
  username : CompiledComponent
  password : CompiledComponent
  hostname : CompiledComponent
  port : CompiledComponent
  pathname : CompiledComponent
  search : CompiledComponent
  hash : CompiledComponent
}

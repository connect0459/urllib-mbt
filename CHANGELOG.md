# Changelog

<!--
When cutting a new release, update THREE places in this file:

1. Rename [Unreleased] to [X.Y.Z] with today's date (above), and add a fresh empty [Unreleased] section above it.
2. Update the reference links at the very bottom of this file:
    - Change [Unreleased] to compare the new tag against HEAD.
    - Add [X.Y.Z] comparing the new tag against the previous tag.
3. Push the release tag:

    ```console
    git tag vX.Y.Z && git push origin vX.Y.Z
    ```

   Pushing the tag triggers `.github/workflows/publish.yml`, which extracts this file's `[X.Y.Z]` section and creates the GitHub Release from it automatically. Do not run `gh release create` manually; it would create the Release with hand-pasted notes instead of the CHANGELOG-derived ones.
-->

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.7.1] - 2026-12-24

### Miscellaneous

- **chore**: bump `moonbitlang/x` from 0.5.9 to 0.5.10 and `moonbitlang/quickcheck` from 0.15.1 to 0.15.2; only tests import them, but consumers now resolve at least these versions (#154)
- **refactor**: declare the types that hide all their fields as abstract types, which clears a warning that the current toolchain reports when the module is built directly and that fails `moon check --deny-warn`; they expose the type name only, as before (#152)
- **test**: add a structured URL generator, so that the property tests exercise inputs that parse (#149)
- **docs**: allow docstrings on public APIs, simplify the Git conventions in the agent instructions, and refine the module description (#147, #151)
- **ci**: bump `softprops/action-gh-release` from 3.0.4 to 3.0.5 and `hustcer/setup-moonbit` from 1.26 to 1.27, and fail the CI gate on any result other than success or skipped (#148, #150, #153)
- **note**: the sources are written for the current toolchain (`moon` 0.1.20261218), which CI installs as `latest`; older toolchains are not covered and may fail to build them

## [0.7.0] - 2026-12-07

### Added

- `url`: add `Host` (re-exported from `internal/host`) and `Url::host`, which returns the host as a domain, IPv4, IPv6, opaque or empty value rather than a string (#134)
- `url`: add the `Origin` type and `Url::origin_value`, which tell a tuple origin from an opaque one and offer `is_same_origin`, `ascii_serialization` and `unicode_serialization` (#135)
- `url`: add the path segment editors `Url::with_pushed_path_segment`, `Url::with_extended_path_segments`, `Url::with_popped_path_segment` and `Url::with_cleared_path_segments`; each returns a new `Url`, leaves an opaque-path URL unchanged, and percent-encodes a pushed segment so that `/`, `?`, `#` and `%` stay in one segment and dot segments never navigate (#137)
- `url`: add `Url::with_search_params`, which replaces the query with the serialized `UrlSearchParams` and removes it when the params are empty (#139)

### Changed

- **behavior**: `url`: `domain_to_ascii` with `strict` applies the full RFC 5893 Bidi rule instead of an approximation, so labels that broke the rule and were accepted before are now rejected (#131, #132)

### Fixed

- **behavior**: `urlpattern`: `UrlPattern::exec_init` reports the `UrlPatternInit` the caller passed as the result input, instead of the one filled in from the base URL, as the URL Pattern Standard specifies (#145)

### Miscellaneous

- **test**: run every `urlpatterntestdata` case with WPT's default-filling rules, run the previously vendored `IdnaTestV2-removed.json` and `urltestdata-javascript-only.json`, port the lone-surrogate setter cases, and fail when a setter fixture cannot be parsed (#145)
- **chore**: add `just gen-bidi-class` and `tools/gen_bidi_class.py`, which generate the Bidi_Class table used by `domain_to_ascii` from `DerivedBidiClass.txt` (#131)
- **chore**: update the WPT submodule pin to 4fb49f2 and the `moonbitlang/skills` pin to cc5435c (#130, #133)
- **docs**: document `Host`, `Origin` and immutable `Url` editing in the READMEs, state which WPT cases are not run, record the WHATWG-only grammar scope as an architecture decision, restructure `ARCHITECTURE.md` to the architecture.md template, and freeze the todo document as a completion log (#136, #140, #141, #142, #143, #145)

## [0.6.1] - 2026-12-01

### Fixed

#### MoonBit toolchain compatibility

- `internal/percent_encoding`: replace the deprecated `StringBuilder` `size_hint` with `capacity`; behavior is unchanged (#125)

### Miscellaneous

- **chore**: bump `moonbitlang/x` from 0.5.5 to 0.5.9, which raises the minimum version consumers resolve for this dependency (#126)
- **test**: bump `moonbitlang/quickcheck` from 0.15.0 to 0.15.1, which is used by tests only (#126)
- **docs**: polish the documentation wording to natural American English (#127)
- **chore**: bump `markdownlint-cli2` to 0.24.2 (#124, #128)
- **ci**: bump `hustcer/setup-moonbit` from 1.25 to 1.26 (#123)
- **note**: the sources are written for the current toolchain (`moon` 0.1.20261119), which CI installs as `latest`; older toolchains are not covered and may fail to build them

## [0.6.0] - 2026-11-17

### Added

- `url`: add the `strict` option to `domain_to_ascii`, which applies the UTS #46 `CheckHyphens`, `UseSTD3ASCIIRules` and `VerifyDnsLength` checks on top of the default URL Standard behavior; the STD3 ASCII rules apply after normalization, so U+2260, U+226E and U+226F (valid in the Unicode 18.0.0 table) are accepted (#114, #117)
- `url`: add `UrlSearchParams::from_pairs` and `UrlSearchParams::from_record` to build a query from an array of pairs or a record (#115)
- `urlpattern`: accept an optional `base_url` in `UrlPattern::exec_url` and `UrlPattern::test_url`, so relative inputs resolve against it before matching (#116)

### Miscellaneous

- **repo**: rename repository from `urllib` back to `urllib-mbt`, so the suffix states the implementation platform alongside `urllib-lean`; the module name stays `connect0459/urllib` (#121)
- **test**: add the Unicode `IdnaTestV2.txt` as an oracle for strict `domain_to_ascii`, vendored under `testdata/unicode`, and classify the remaining disagreements (the RFC 5893 Bidi rule approximation and the trailing root dot) (#117)
- **chore**: apply `moon fmt` for the current toolchain and regenerate interfaces (#113)
- **chore**: specify `language_version` for pre-commit hooks and bump `markdownlint-cli2` to 0.24.0 (#108, #109)
- **ci**: bump `softprops/action-gh-release` from 3.0.3 to 3.0.4 (#120)
- **docs**: require full URLs for issue references, and state that changelog entries are written in the Release PR (#110, #111)

## [0.5.1] - 2026-10-23

### Fixed

#### MoonBit toolchain compatibility

- Apply `moon fmt` as enforced by the current toolchain, which now writes `Int` type annotations as `Int32`; the change is spelling only and leaves behavior untouched
- Bump the `moonbitlang/quickcheck` test dependency from 0.14.0 to 0.15.0, because 0.14.0 still ships `moon.mod.json`, which the current toolchain refuses to resolve

## [0.5.0] - 2026-10-05

### Changed

#### IDNA

- `url`: pass ASCII `xn--` labels through unchanged when the whole domain is ASCII instead of rejecting them as invalid Punycode, following the updated URL Standard; a domain that also contains non-ASCII labels is still validated (#82)
- `url`: regenerate the IDNA mapping and status tables from Unicode 18.0.0 (previously 16.0.0), so code points assigned in Unicode 17 and 18 are no longer treated as disallowed, and drop a hand-written forbidden range (U+34000..U+3FFFF) that overrode the generated table (#82)
- `url`: recognize the 79 combining marks assigned in Unicode 17 and 18 in the leading-combining-mark check (V6), by generating its table from `DerivedGeneralCategory.txt` 18.0.0 instead of the local Python runtime's Unicode database (#83)

### Fixed

- `urlpattern`: accept CJK ideographs beyond U+1DFFF (e.g. U+20000) as group names (#82)

### Miscellaneous

- **repo**: rename repository from `urllib-mbt` to `urllib`, since the library is not a binding of a specific upstream repository (#81)
- **chore**: update the `wpt` submodule to the latest revision (#82)
- **test**: keep supplementary-plane characters intact when sanitizing WPT JSON fixtures before parsing (#82)
- **chore**: add the `just fetch-unicode-data` recipe to download the pinned Unicode data used by the table generators, and derive the Unicode version in generated headers from the source file (#82, #83)
- **chore**: add `.moonignore` so agent instructions, APM files, local tooling, and the `wpt` submodule are not published to mooncakes, and `.gitattributes` to mark the generated IDNA tables (#84)
- **chore**: bump the pinned `moonbitlang/skills` revision in `apm.yml` and regenerate `apm.lock.yaml` (#84)
- **chore**: bump `moonbitlang/x` from 0.4.50 to 0.5.5 (#88)
- **ci**: add a manually triggered publish dry run that verifies the mooncakes credentials without publishing, and publish only from version tags (#85, #86)
- **ci**: add Dependabot for GitHub Actions and pre-commit hooks, bump `markdownlint-cli2`, and drop the full-history checkout now that the repository is public (#87)
- **chore**: ignore the `target` directory in `.gitignore` (#87)

## [0.4.5] - 2026-09-20

### Fixed

#### MoonBit toolchain compatibility

- `url`, `urlpattern`: apply `moon fmt`'s newly-enforced trailing comma in single-line struct/record literals (#75)
- `url`: move the `moonbitlang/core/debug` import into the package's `for "test"` block, since it was only referenced from test files but declared in the main import block, flagged as an unused package by `moon check --deny-warn` (#79)
- `url`, `urlpattern`, `internal/host`: add explicit `pub extend T with Trait::{methods}` declarations for trait methods a `derive(Eq, Debug)` or `pub impl Trait for T` previously promoted implicitly, no longer accepted by the latest MoonBit toolchain (#79)
- all packages' test files: qualify bare references to the enclosing package's own public symbols as `@pkg.Symbol`, no longer implicitly self-imported by the latest MoonBit toolchain (#79)

### Miscellaneous

- **ci**: skip the `lint`/`test` jobs at the job level (rather than per-step) when no relevant files changed, so GitHub reports them as skipped instead of a misleadingly green success (#74)
- **chore**: refresh the pinned `markdownlint-cli2` pre-commit revision and regenerate `apm.lock.yaml` (#76)
- **chore**: bump the pinned `moonbitlang/skills` revision in `apm.yml` and regenerate `apm.lock.yaml` (#77)
- **ci**: pin workflow actions to their latest release hashes and enforce `shell: bash` on steps that lacked it (#78)

## [0.4.4] - 2026-08-25

### Fixed

#### MoonBit toolchain compatibility

- multiple packages: replace deprecated `StringBuilder::new()` calls with the bare `StringBuilder()` constructor, no longer accepted under `--deny-warn` by the latest MoonBit toolchain (#71)

#### moonbitlang/core compatibility

- test suites: sanitize unpaired surrogates before parsing WPT JSON fixtures, required by moonbitlang/core's stricter `@json.parse` (#68)

### Miscellaneous

- **ci**: promote CHANGELOG heading levels in extracted release notes (#59)
- **ci**: render the Full Changelog link as its own section and fix related label/formatting issues in extracted release notes (#60)
- **ci**: replace inline changelog extraction with the extract-changelog action, later repointed at its renamed repository (#61, #66)
- **docs**: unwrap hard-wrapped prose and list items across Markdown docs; drop the commit body 72-char wrap convention (#62, #63, #64)
- **chore**: bump moonbitlang/x to 0.4.50 (#65)
- **ci**: consolidate required checks into a single gate job (#67)
- **docs**: drop stale `src/` prefix from package paths, then link the License section to the LICENSE file (#69, #70)
- **chore**: flatten the PR template into a single file (#72)

## [0.4.3] - 2026-08-13

### Fixed

#### MoonBit toolchain compatibility

- `urlpattern`: spell out an empty `Map` literal in `match_component` as `Map([])` instead of the now-ambiguous bare `{}`, flagged as `ambiguous_braces` by the latest MoonBit toolchain (#49)
- test suites: replace deprecated bare `to_repr(x)` calls with `Repr(x)`, no longer implicitly promoted by the latest MoonBit toolchain; adjust the `mbt nocheck` import fence in README.mbt.md for the latest `moon fmt`; bump pinned `moonbitlang/x` from 0.4.45 to 0.4.49; regenerate `pkg.generated.mbti` for the latest `moon info` output (#55)

### Miscellaneous

- **docs**: add Contributor Covenant Code of Conduct v2.1 (#46)
- **docs**: add SECURITY.md security policy (#48)
- **docs**: add Type vs. Scope Precedence section (#50)
- **docs**: reorder README badges to put repo badges before external ones (#51)
- **docs**: list pre-commit in Prerequisites and auto-install via `just setup` (#54)
- **ci**: clarify lint/test responsibilities and use `--target all` (#45)
- **ci**: skip CI steps when no code-related files changed (#52)
- **ci**: create GitHub Release from CHANGELOG.md on tag push, and append a Full Changelog comparison link to the Release body (#56, #57)
- **chore**: nest PR template and add release template (#53)

## [0.4.2] - 2026-06-10

### Miscellaneous

- **docs**: fix broken relative package link in root `README.mbt.md` (#41)
- **ci**: unify test matrix into a single sequential job; deny warnings in check steps (#42)
- **test**: replace deprecated `try?` with `try/catch/noraise` (#43)

## [0.4.1] - 2026-06-08

### Miscellaneous

- **docs**: add mooncakes.io docs badge to README
- **docs**: add per-package `README.mbt.md` as the single documentation source for each public package
- **docs**: enable `README.mbt.md` doc-tests via root `moon.pkg`
- **docs**: fix mooncakes.io path resolution for doc rendering
- **chore**: update apm lock; reorder `import` block in `moon.mod`

## [0.4.0] - 2026-06-07

### Miscellaneous

- **repo**: rename repository from `urllib.mbt` to `urllib-mbt`
- **chore**: migrate module layout to flat package structure
- **chore**: expand `just verify` to all four CI backends (`js`, `wasm`, `wasm-gc`, `native`)
- **chore**: bump `moonbitlang/x` from 0.4.43 to 0.4.45
- **ci**: set `persist-credentials: false` on `actions/checkout`
- **docs**: update CONTRIBUTING.md and AGENTS.md to document pre-commit hooks and `just verify` gate

## [0.3.0] - 2026-05-27

### Changed

- **urlpattern**: `UrlPatternInit`, `UrlPatternComponentResult`, and `UrlPatternResult` fields are now private; use getter methods to access values (`input()`, `groups()`, `protocol()`, `pathname()`, etc.)

### Miscellaneous

- **urlpattern**: add benchmark suite covering pattern compilation (`from_string`, `from_init`) and URL matching (`exec_url`, `test_url`)

## [0.2.0] - 2026-05-24

### Changed

- **urlpattern**: `compare_component` / `generate` take a typed `UrlPatternComponent` enum (was `String`)
- **url**: `Url` implements `ToJson` trait instead of exposing a `to_json()` method

### Added

- **url**: `impl Show for UrlSearchParams`

### Removed

- Hide `percent_encoding`, `idna`, and `host` sub-packages under `internal/` (no longer importable)
- **url**: drop the `@url.Host` type re-export
- **url**: privatize fields of `Url` and `UrlSearchParams`
- **url**: privatize `UrlPath` enum constructors

### Performance

- **url**: eliminate O(N²) string concat in credentials parsing
- **url**: reduce allocations in `percent_decode`, `percent_encode`, `UrlSearchParams` sort / serialization
- **url**: add fast paths in `strip_tab_newline`, `is_dot_segment`, `is_single_dot`
- **host / idna**: reduce allocations in hex / numeric helpers and ASCII-only label processing

### Refactored

- **url / urlpattern**: replace C-style loops and mutation blocks with idiomatic MoonBit iteration
- **url / urlpattern**: extract shared utilities (`lower_ipv6_literal`, `strip_leading_char`, `encode_part_str`)
- **host**: eliminate `parse_ipv6` panic path (returns `None` instead)

### Miscellaneous

- **ci**: extend test matrix to `js`, `wasm`, `wasm-gc`, `native`
- **docs**: add GitHub issue and pull request templates

## [0.1.0] - 2026-05-23

### Added

#### URL parsing (`connect0459/urllib/url`)

- `parse(String)` — parses a URL string; raises `UrlParseError` on failure
- `parse_maybe(String, Url?)` — infallible variant; returns `None` on failure
- `parse_with_base(String, Url?)` — parses with an explicit base URL
- `can_parse(String, Url?)` — validity check without allocating a `Url`
- Full WHATWG URL Standard compliance with 100% WPT pass rate

**Getters**: `href`, `protocol`, `scheme`, `username`, `password`, `hostname`, `host_str`, `port`, `port_str`, `pathname`, `search`, `hash`, `origin`, `to_json`

**Predicates**: `is_special`, `has_credentials`, `has_opaque_path`, `has_host`, `has_port`, `has_query`, `has_fragment`, `has_authority`

**Setters** (immutable — each returns a new `Url`): `set_href` (raises), `set_protocol`, `set_username`, `set_password`, `set_host`, `set_hostname`, `set_port`, `set_pathname`, `set_search`, `set_hash`

**Path utilities**: `path_segments` iterator; `join` for relative URL resolution

**File URL helpers**: `from_file_path`, `from_directory_path`, `to_file_path`

**Query helpers**: `search_params`, `query_pairs`, `parse_with_params`

**Authority helpers**: `authority`, `domain`, `make_relative`, `port_or_known_default`

#### URLSearchParams (`connect0459/urllib/url`)

- `UrlSearchParams::from_string(String)` — parses `application/x-www-form-urlencoded` data
- Operations: `get`, `get_all`, `has`, `size`, `append`, `delete`, `set`, `sort`
- Iterators: `iter` (name-value pairs), `keys`, `values`, `entries`

#### IDNA utilities (`connect0459/urllib/url`)

- `domain_to_ascii(String)` — UTS#46 Unicode-to-ACE conversion
- `domain_to_unicode(String)` — ACE-to-Unicode conversion
- Full WPT IdnaTestV2 coverage (2670 / 2670)

#### URLPattern (`connect0459/urllib/urlpattern`)

- `UrlPattern::from_string` — constructs a pattern from a URL pattern string
- `UrlPattern::from_init` — constructs from a `UrlPatternInit` object
- `ignore_case` option for case-insensitive matching
- `test_url` / `test_init` — boolean URL matching
- `exec_url` / `exec_init` — match with captured group extraction
- Compiled pattern accessors: `get_protocol`, `get_username`, `get_password`, `get_hostname`, `get_port`, `get_pathname`, `get_search`, `get_hash`
- `has_regexp_groups` — reports whether any component contains a custom regexp group
- `generate` — reconstructs a URL string from a pattern and captured group values
- `compare_component` — specificity ordering for route-priority comparisons

---

[Unreleased]: <https://github.com/connect0459/urllib-mbt/compare/v0.7.1...HEAD>
[0.7.1]: <https://github.com/connect0459/urllib-mbt/compare/v0.7.0...v0.7.1>
[0.7.0]: <https://github.com/connect0459/urllib-mbt/compare/v0.6.1...v0.7.0>
[0.6.1]: <https://github.com/connect0459/urllib-mbt/compare/v0.6.0...v0.6.1>
[0.6.0]: <https://github.com/connect0459/urllib-mbt/compare/v0.5.1...v0.6.0>
[0.5.1]: <https://github.com/connect0459/urllib-mbt/compare/v0.5.0...v0.5.1>
[0.5.0]: <https://github.com/connect0459/urllib-mbt/compare/v0.4.5...v0.5.0>
[0.4.5]: <https://github.com/connect0459/urllib-mbt/compare/v0.4.4...v0.4.5>
[0.4.4]: <https://github.com/connect0459/urllib-mbt/compare/v0.4.3...v0.4.4>
[0.4.3]: <https://github.com/connect0459/urllib-mbt/compare/v0.4.2...v0.4.3>
[0.4.2]: <https://github.com/connect0459/urllib-mbt/compare/v0.4.1...v0.4.2>
[0.4.1]: <https://github.com/connect0459/urllib-mbt/compare/v0.4.0...v0.4.1>
[0.4.0]: <https://github.com/connect0459/urllib-mbt/compare/v0.3.0...v0.4.0>
[0.3.0]: <https://github.com/connect0459/urllib-mbt/compare/v0.2.0...v0.3.0>
[0.2.0]: <https://github.com/connect0459/urllib-mbt/compare/v0.1.0...v0.2.0>
[0.1.0]: <https://github.com/connect0459/urllib-mbt/releases/tag/v0.1.0>

# Architecture

## Package graph

```text
connect0459/urllib/internal/percent_encoding   no external deps  [internal]
        │
        ├── connect0459/urllib/internal/idna   deps: @pe         [internal]
        │         │
        │         └── connect0459/urllib/internal/host  deps: @idna, @pe  [internal]
        │                       │
        │         ┌─────────────┘
        │         │
        └── connect0459/urllib/url        deps: @idna, @pe, @host
                  │
        ┌─────────┘
        │
        └── connect0459/urllib/urlpattern deps: @url, @host, @pe
```

Packages marked `[internal]` live under `internal/` and are hidden from consumers via MoonBit's `internal` package convention. They are not importable outside the module.

| Package | Visibility | Role |
| :--- | :--- | :--- |
| `internal/percent_encoding` | Internal | Percent-encode/decode, UTF-8 codec, shared char utilities |
| `internal/idna` | Internal | UTS#46 domain mapping, Punycode, IDNA status/mapping tables |
| `internal/host` | Internal | `Host` type, IPv4/IPv6/domain parsing and serialization |
| `url` | Public | URL parser, serializer, setters, `UrlSearchParams` |
| `urlpattern` | Public | WHATWG URL Pattern API |

## `internal/percent_encoding` as shared low-level substrate

`internal/percent_encoding` contains three functions that are unrelated to percent-encoding by name:

| Function | Used for (outside `internal/percent_encoding`) |
| :--- | :--- |
| `string_to_chars` | Random-access char iteration in `idna`, `url`, `urlpattern` |
| `split_on_char` | IPv4 label splitting in `host`; domain label splitting in `idna` |
| `hex_digit_value` | IPv4/IPv6 hex parsing in `host` |

Extracting these into a dedicated package (e.g. `chars` or `ascii`) was considered and deliberately deferred. The new-package overhead (moon.pkg, namespace, all call-site updates) outweighs the semantic benefit at the current project size.

**Revisit trigger**: if a future package needs any of these functions without needing any percent-encoding function, extraction becomes worthwhile.

Note: `string_to_chars` exists because MoonBit's `String` type does not currently expose a method that converts to `Array[Char]` for random-access iteration. It can be removed if the standard library adds such a method.

## Decision: WHATWG-only scope

**Status**: Accepted.

**Decision**: The library implements the WHATWG URL Standard and the URL Pattern Standard only. It does not provide an RFC 3986 grammar, URI templates or data URLs.

### Options evaluated

| Option | Conformance oracle | Observable consequence | Verdict |
| :--- | :--- | :--- | :--- |
| Stay WHATWG-only | The WPT suite, already vendored and fully passing | None; `href` has a single definition | Chosen |
| Grammar switch on the single `Url` type | WPT for one grammar; none comparable for the other | The same input yields different `href` values by grammar, so the type must carry the grammar in every accessor and setter | Rejected |
| Separate RFC 3986 package sharing `internal/percent_encoding` and `internal/host` | Hand-built from the RFC's ABNF and its worked examples; cost is open-ended | Two types with different results for the same input, kept apart by the type system | Deferred |

### Rationale

- The two grammars disagree on observable results: default-port stripping, backslash handling, host spellings and dot-segment removal. Supporting both is a choice about what the library is, not an addition to it.
- RFC 3986 has no test suite comparable to WPT. Claiming conformance would require building and maintaining the oracle first, which costs more than the implementation.
- A grammar switch would put the disagreements inside one type and make every accessor and setter depend on a mode.

**Revisit trigger**: a concrete user need for RFC 3986 results that cannot be met by the WHATWG `Url`, together with an agreed oracle. The separate-package option is then the starting point, because it keeps the WHATWG type unchanged. No implementation issue is opened.

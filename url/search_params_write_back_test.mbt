///|
test "writing params back replaces the query of a url" {
  let params = @url.UrlSearchParams::from_pairs([("a", "1"), ("b", "2")])
  let url = @url.parse("https://example.com/p?old=1").with_search_params(params)
  assert_eq(url.href(), "https://example.com/p?a=1&b=2")
}

///|
test "writing params back adds a query to a url without one" {
  let params = @url.UrlSearchParams::from_pairs([("a", "1")])
  let url = @url.parse("https://example.com/p").with_search_params(params)
  assert_eq(url.href(), "https://example.com/p?a=1")
}

///|
test "writing empty params back removes the query" {
  let url = @url.parse("https://example.com/p?a=1").with_search_params(
    @url.UrlSearchParams::new(),
  )
  assert_eq(url.href(), "https://example.com/p")
  assert_true(!url.has_query())
}

///|
test "writing params back keeps the fragment" {
  let params = @url.UrlSearchParams::from_pairs([("a", "1")])
  let url = @url.parse("https://example.com/p?x=y#frag").with_search_params(
    params,
  )
  assert_eq(url.href(), "https://example.com/p?a=1#frag")
}

///|
test "writing empty params back keeps the fragment" {
  let url = @url.parse("https://example.com/p?x=y#frag").with_search_params(
    @url.UrlSearchParams::new(),
  )
  assert_eq(url.href(), "https://example.com/p#frag")
}

///|
test "writing params back percent-encodes reserved characters and spaces" {
  let params = @url.UrlSearchParams::from_pairs([
    ("k&=#", "v w"),
    ("日本", "é"),
  ])
  let url = @url.parse("https://example.com/").with_search_params(params)
  assert_eq(url.search(), "?k%26%3D%23=v+w&%E6%97%A5%E6%9C%AC=%C3%A9")
}

///|
test "params edited from a url round-trip back into that url" {
  let url = @url.parse("https://example.com/p?a=1&a=2#f")
  let params = url.search_params()
  params.append("b", "x y")
  assert_eq(
    url.with_search_params(params).href(),
    "https://example.com/p?a=1&a=2&b=x+y#f",
  )
}

///|
test "writing params back does not modify the original url" {
  let url = @url.parse("https://example.com/p?a=1")
  let _ = url.with_search_params(@url.UrlSearchParams::from_pairs([("b", "2")]))
  assert_eq(url.search(), "?a=1")
}

///|
test "writing params back works on an opaque-path url" {
  let params = @url.UrlSearchParams::from_pairs([("a", "1")])
  let url = @url.parse("mailto:a@example.com").with_search_params(params)
  assert_eq(url.href(), "mailto:a@example.com?a=1")
}

///|
test "pushing a segment appends it to the path" {
  let url = @url.parse("https://example.com/a/b").with_pushed_path_segment("c")
  assert_eq(url.href(), "https://example.com/a/b/c")
}

///|
test "pushing onto a root path yields a single segment" {
  let url = @url.parse("https://example.com").with_pushed_path_segment("a")
  assert_eq(url.pathname(), "/a")
}

///|
test "pushing onto a trailing-slash path replaces the empty last segment" {
  let url = @url.parse("https://example.com/a/").with_pushed_path_segment("b")
  assert_eq(url.pathname(), "/a/b")
}

///|
test "pushing an empty segment onto a path without trailing slash adds a trailing slash" {
  let url = @url.parse("https://example.com/a").with_pushed_path_segment("")
  assert_eq(url.pathname(), "/a/")
}

///|
test "pushing keeps query and fragment" {
  let url = @url.parse("https://example.com/a?q=1#f").with_pushed_path_segment(
    "b",
  )
  assert_eq(url.href(), "https://example.com/a/b?q=1#f")
}

///|
test "pushing does not modify the original url" {
  let url = @url.parse("https://example.com/a")
  let _ = url.with_pushed_path_segment("b")
  assert_eq(url.pathname(), "/a")
}

///|
test "pushed segment containing a slash stays one segment" {
  let url = @url.parse("https://example.com/a").with_pushed_path_segment("x/y")
  assert_eq(url.pathname(), "/a/x%2Fy")
}

///|
test "pushed segment containing a question mark stays in the path" {
  let url = @url.parse("https://example.com/a").with_pushed_path_segment("x?y")
  assert_eq(url.pathname(), "/a/x%3Fy")
  assert_eq(url.search(), "")
}

///|
test "pushed segment containing a hash stays in the path" {
  let url = @url.parse("https://example.com/a").with_pushed_path_segment("x#y")
  assert_eq(url.pathname(), "/a/x%23y")
  assert_eq(url.hash(), "")
}

///|
test "pushed segment containing a percent sign is encoded literally" {
  let url = @url.parse("https://example.com/a").with_pushed_path_segment("100%")
  assert_eq(url.pathname(), "/a/100%25")
  let url2 = @url.parse("https://example.com/a").with_pushed_path_segment("%41")
  assert_eq(url2.pathname(), "/a/%2541")
}

///|
test "pushed segment containing a backslash stays one segment in a special url" {
  let url = @url.parse("https://example.com/a").with_pushed_path_segment("x\\y")
  assert_eq(url.pathname(), "/a/x%5Cy")
}

///|
test "pushed dot segments never navigate" {
  let url = @url.parse("https://example.com/a/b").with_pushed_path_segment("..")
  assert_eq(url.pathname(), "/a/b/%2E%2E")
  let url2 = @url.parse("https://example.com/a/b").with_pushed_path_segment(".")
  assert_eq(url2.pathname(), "/a/b/%2E")
}

///|
test "pushed non-ASCII segment is percent-encoded as UTF-8" {
  let url = @url.parse("https://example.com/a").with_pushed_path_segment("é")
  assert_eq(url.pathname(), "/a/%C3%A9")
}

///|
test "pushed segment appears in path_segments as one item" {
  let url = @url.parse("https://example.com/a").with_pushed_path_segment("x/y")
  let segs : Array[String] = []
  match url.path_segments() {
    Some(it) =>
      for s in it {
        segs.push(s)
      }
    None => ()
  }
  assert_eq(segs, ["a", "x%2Fy"])
}

///|
test "pushing onto an opaque-path url returns it unchanged" {
  let url = @url.parse("mailto:me@example.net")
  assert_true(url.with_pushed_path_segment("a").equal(url))
}

///|
test "pushing onto a file url keeps the drive letter" {
  let url = @url.parse("file:///C:/a").with_pushed_path_segment("b")
  assert_eq(url.href(), "file:///C:/a/b")
}

///|
test "pushing onto a non-special url with an empty path adds a segment" {
  let url = @url.parse("foo://host").with_pushed_path_segment("a")
  assert_eq(url.href(), "foo://host/a")
}

///|
test "popping removes the last segment" {
  let url = @url.parse("https://example.com/a/b/c").with_popped_path_segment()
  assert_eq(url.pathname(), "/a/b")
}

///|
test "popping the only segment leaves the root path" {
  let url = @url.parse("https://example.com/a").with_popped_path_segment()
  assert_eq(url.pathname(), "/")
}

///|
test "popping a trailing-slash path drops the empty segment and one more" {
  let url = @url.parse("https://example.com/a/b/").with_popped_path_segment()
  assert_eq(url.pathname(), "/a")
}

///|
test "popping the root path is a no-op" {
  let url = @url.parse("https://example.com/")
  assert_true(url.with_popped_path_segment().equal(url))
}

///|
test "popping keeps query and fragment" {
  let url = @url.parse("https://example.com/a/b?q=1#f").with_popped_path_segment()
  assert_eq(url.href(), "https://example.com/a?q=1#f")
}

///|
test "popping an opaque-path url returns it unchanged" {
  let url = @url.parse("mailto:me@example.net")
  assert_true(url.with_popped_path_segment().equal(url))
}

///|
test "popping never removes the drive letter of a file url" {
  let url = @url.parse("file:///C:/a").with_popped_path_segment()
  assert_eq(url.href(), "file:///C:/")
  assert_true(url.with_popped_path_segment().equal(url))
}

///|
test "extending appends every segment in order" {
  let url = @url.parse("https://example.com/a").with_extended_path_segments([
    "b", "c",
  ])
  assert_eq(url.pathname(), "/a/b/c")
}

///|
test "extending encodes each segment independently" {
  let url = @url.parse("https://example.com").with_extended_path_segments([
    "x/y", "?", "#", "%",
  ])
  assert_eq(url.pathname(), "/x%2Fy/%3F/%23/%25")
}

///|
test "extending with no segments is a no-op" {
  let url = @url.parse("https://example.com/a/")
  assert_true(url.with_extended_path_segments([]).equal(url))
}

///|
test "extending a trailing-slash path replaces only the first empty segment" {
  let url = @url.parse("https://example.com/a/").with_extended_path_segments([
    "b", "",
  ])
  assert_eq(url.pathname(), "/a/b/")
}

///|
test "extending an opaque-path url returns it unchanged" {
  let url = @url.parse("mailto:me@example.net")
  assert_true(url.with_extended_path_segments(["a"]).equal(url))
}

///|
test "clearing resets a special url to the root path" {
  let url = @url.parse("https://example.com/a/b?q=1#f").with_cleared_path_segments()
  assert_eq(url.href(), "https://example.com/?q=1#f")
}

///|
test "clearing a non-special url with a host yields an empty path" {
  let url = @url.parse("foo://host/a/b").with_cleared_path_segments()
  assert_eq(url.href(), "foo://host")
}

///|
test "clearing keeps the drive letter of a file url" {
  let url = @url.parse("file:///C:/a/b").with_cleared_path_segments()
  assert_eq(url.href(), "file:///C:/")
}

///|
test "clearing an opaque-path url returns it unchanged" {
  let url = @url.parse("mailto:me@example.net")
  assert_true(url.with_cleared_path_segments().equal(url))
}

///|
test "path segment edits can be chained" {
  let url = @url.parse("https://example.com/old/path")
    .with_cleared_path_segments()
    .with_pushed_path_segment("v1")
    .with_extended_path_segments(["users", "42"])
    .with_popped_path_segment()
  assert_eq(url.pathname(), "/v1/users")
}

///|
test "extending is equivalent to pushing each segment in turn" {
  let base = @url.parse("https://example.com/a")
  for segments in [["", "b"], ["b", ""], ["", ""], ["", "b", "", "c"]] {
    let pushed = segments.fold(init=base, fn(url, s) {
      url.with_pushed_path_segment(s)
    })
    assert_eq(base.with_extended_path_segments(segments).href(), pushed.href())
  }
}

///|
test "extending with an empty segment in the middle does not create a double slash" {
  let url = @url.parse("https://example.com/a").with_extended_path_segments([
    "", "b",
  ])
  assert_eq(url.pathname(), "/a/b")
}

///|
test "property: structured URL generator yields at least 98% parseable URLs" {
  let samples = url_gen().samples(count=500, size=30, seed=20260101UL)
  let mut parsed = 0
  for s in samples {
    if @url.parse_maybe(s, None) is Some(_) {
      parsed += 1
    }
  }
  assert_true(parsed * 100 >= samples.length() * 98)
}

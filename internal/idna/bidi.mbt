///|
fn is_bidi_domain(labels : Array[Array[Int32]]) -> Bool {
  labels.any(fn(cps) {
    cps.any(fn(cp) {
      match bidi_class(cp) {
        R | AL | AN => true
        _ => false
      }
    })
  })
}

///|
fn validate_bidi_label(cps : Array[Int32]) -> Unit raise IdnaParseError {
  if cps.length() == 0 {
    return
  }
  let rtl = match bidi_class(cps[0]) {
    R | AL => true
    L => false
    _ =>
      raise IdnaParseError(
        "BIDI violation: label must start with L, R or AL (B1)",
      )
  }
  let mut has_en = false
  let mut has_an = false
  let mut last = bidi_class(cps[0])
  for cp in cps {
    let c = bidi_class(cp)
    if rtl {
      match c {
        R | AL | AN | EN | ES | CS | ET | ON | BN | NSM => ()
        _ =>
          raise IdnaParseError(
            "BIDI violation: disallowed character in RTL label (B2)",
          )
      }
    } else {
      match c {
        L | EN | ES | CS | ET | ON | BN | NSM => ()
        _ =>
          raise IdnaParseError(
            "BIDI violation: disallowed character in LTR label (B5)",
          )
      }
    }
    if c == EN {
      has_en = true
    }
    if c == AN {
      has_an = true
    }
    if c != NSM {
      last = c
    }
  }
  if rtl {
    match last {
      R | AL | EN | AN => ()
      _ =>
        raise IdnaParseError(
          "BIDI violation: RTL label must end with R, AL, EN or AN (B3)",
        )
    }
    if has_en && has_an {
      raise IdnaParseError(
        "BIDI violation: RTL label mixes EN and AN digits (B4)",
      )
    }
  } else {
    match last {
      L | EN => ()
      _ =>
        raise IdnaParseError(
          "BIDI violation: LTR label must end with L or EN (B6)",
        )
    }
  }
}

///|
fn validate_bidi_domain(
  labels : Array[Array[Int32]],
) -> Unit raise IdnaParseError {
  if !is_bidi_domain(labels) {
    return
  }
  for cps in labels {
    validate_bidi_label(cps)
  }
}

///|
let alef : Int32 = 0x05D0

///|
let arabic_alef : Int32 = 0x0627

///|
let arabic_indic_digit_zero : Int32 = 0x0660

///|
let combining_grave : Int32 = 0x0300

///|
fn is_rejected(labels : Array[Array[Int32]]) -> Bool {
  try validate_bidi_domain(labels) catch {
    _ => true
  } noraise {
    _ => false
  }
}

///|
test "bidi_class reads the Unicode Bidi_Class property" {
  assert_true(bidi_class('a'.to_int()) is L)
  assert_true(bidi_class(alef) is R)
  assert_true(bidi_class(arabic_alef) is AL)
  assert_true(bidi_class('0'.to_int()) is EN)
  assert_true(bidi_class(arabic_indic_digit_zero) is AN)
  assert_true(bidi_class(combining_grave) is NSM)
  assert_true(bidi_class(0x10FFFF) is BN)
}

///|
test "a domain without RTL characters is not subject to the Bidi rule" {
  assert_false(is_rejected([['0'.to_int(), 'a'.to_int()]]))
  assert_false(is_rejected([['a'.to_int(), '-'.to_int()]]))
}

///|
test "a label of a bidi domain must start with L, R or AL" {
  assert_true(is_rejected([['0'.to_int(), 'a'.to_int()], [alef]]))
  assert_false(is_rejected([['a'.to_int()], [alef]]))
}

///|
test "an RTL label rejects L characters" {
  assert_true(is_rejected([[alef, 'a'.to_int(), alef]]))
  assert_false(is_rejected([[alef, alef]]))
}

///|
test "an RTL label must end with R, AL, EN or AN optionally followed by NSM" {
  assert_true(is_rejected([[alef, '-'.to_int()]]))
  assert_false(is_rejected([[alef, '0'.to_int()]]))
  assert_false(is_rejected([[alef, combining_grave, combining_grave]]))
}

///|
test "an RTL label cannot mix European and Arabic-Indic digits" {
  assert_true(is_rejected([[alef, '0'.to_int(), arabic_indic_digit_zero]]))
  assert_false(is_rejected([[alef, arabic_indic_digit_zero, alef]]))
}

///|
test "an RTL label rejects European and Arabic-Indic digits in either order" {
  assert_true(is_rejected([[alef, arabic_indic_digit_zero, '0'.to_int()]]))
}

///|
test "a label starting with NSM is rejected in a bidi domain" {
  assert_true(is_rejected([[combining_grave, alef]]))
}

///|
test "an LTR label of a bidi domain rejects R, AL and AN characters" {
  assert_true(is_rejected([['a'.to_int(), arabic_indic_digit_zero], [alef]]))
}

///|
test "an LTR label must end with L or EN optionally followed by NSM" {
  assert_true(is_rejected([['a'.to_int(), '-'.to_int()], [alef]]))
  assert_false(is_rejected([['a'.to_int(), '0'.to_int()], [alef]]))
  assert_false(is_rejected([['a'.to_int(), combining_grave], [alef]]))
}

///|
test "a bidi domain accepts a valid label of each direction" {
  assert_false(is_rejected([['a'.to_int(), 'b'.to_int()], [alef, alef]]))
  assert_false(is_rejected([[arabic_alef, arabic_indic_digit_zero]]))
}

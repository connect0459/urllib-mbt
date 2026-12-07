///|
fn encode_pushed_segment(segment : String, is_special : Bool) -> String {
  match segment {
    "." => "%2E"
    ".." => "%2E%2E"
    _ => {
      let buf = StringBuilder()
      for c in segment {
        match c {
          '%' => buf.write_string("%25")
          '/' => buf.write_string("%2F")
          '\\' if is_special => buf.write_string("%5C")
          _ => buf.write_char(c)
        }
      }
      @pe.percent_encode_path_seg(buf.to_string())
    }
  }
}

///|
fn Url::is_drive_letter_segment(self : Url, segment : String) -> Bool {
  self.scheme == "file" &&
  segment.length() == 2 &&
  is_windows_drive_letter(segment)
}

///|
/// Returns a new URL with `segment` appended to the path; returns `self`
/// unchanged for opaque-path URLs.
///
/// The segment is percent-encoded so that `/`, `?`, `#` and `%` stay inside a
/// single segment, and `.` / `..` are encoded as `%2E` / `%2E%2E` instead of
/// navigating. A trailing empty segment (a trailing slash) is replaced by the
/// new segment.
pub fn Url::with_pushed_path_segment(self : Url, segment : String) -> Url {
  self.with_extended_path_segments([segment])
}

///|
/// Returns a new URL with every item of `segments` appended in order, as by
/// repeated `with_pushed_path_segment`; returns `self` unchanged for
/// opaque-path URLs or when `segments` is empty.
pub fn Url::with_extended_path_segments(
  self : Url,
  segments : Array[String],
) -> Url {
  guard segments.length() > 0 else { self }
  match self.path {
    Opaque(_) => self
    Segments(existing) => {
      let is_special = self.is_special()
      let next = existing.copy()
      for segment in segments {
        if next.length() > 0 && next[next.length() - 1] == "" {
          let _ = next.pop()
        }
        next.push(encode_pushed_segment(segment, is_special))
      }
      { ..self, path: UrlPath::Segments(next), }
    }
  }
}

///|
/// Returns a new URL with the last path segment removed.
///
/// A trailing empty segment is dropped first, then one more segment is
/// removed. Returns `self` unchanged for opaque-path URLs, when there is
/// nothing to remove, and for the drive letter of a `file:` URL.
pub fn Url::with_popped_path_segment(self : Url) -> Url {
  match self.path {
    Opaque(_) => self
    Segments(existing) => {
      let next = existing.copy()
      if next.length() > 0 && next[next.length() - 1] == "" {
        let _ = next.pop()
      }
      if next.length() == 0 {
        return self
      }
      if next.length() == 1 && self.is_drive_letter_segment(next[0]) {
        next.push("")
        return { ..self, path: UrlPath::Segments(next), }
      }
      let _ = next.pop()
      if next.length() == 1 && self.is_drive_letter_segment(next[0]) {
        next.push("")
      }
      { ..self, path: UrlPath::Segments(next), }
    }
  }
}

///|
/// Returns a new URL with all path segments removed, leaving the root path
/// (or an empty path for a non-special URL with a host). The drive letter of
/// a `file:` URL is kept. Returns `self` unchanged for opaque-path URLs.
pub fn Url::with_cleared_path_segments(self : Url) -> Url {
  match self.path {
    Opaque(_) => self
    Segments(existing) => {
      let keep_drive = existing.length() > 0 &&
        self.is_drive_letter_segment(existing[0])
      let next : Array[String] = if keep_drive {
        [existing[0], ""]
      } else if self.host != None {
        []
      } else {
        [""]
      }
      { ..self, path: UrlPath::Segments(next), }
    }
  }
}

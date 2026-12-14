///|
/// mooncsv: a small, dependency-free RFC 4180 CSV parser and serializer
/// written in pure MoonBit.
///
/// Design notes (for reviewers):
/// - The parser is a single-pass state machine over the input characters.
/// - It handles quoted fields, escaped quotes (`""`), embedded commas and
///   newlines inside quotes, CRLF / LF / CR line endings, an optional UTF-8
///   BOM, and a missing trailing newline.
/// - Errors carry a 1-based line/column so callers can point at the problem.
/// - No IO happens here: `parse` and `stringify` are pure functions, which
///   keeps the library usable on wasm, JS and native targets alike.

///|
/// A parse error with a human-readable message and 1-based position.
#derive(Debug, Eq)
pub struct CsvError {
  message : String
  line : Int32
  column : Int32
}

///|
/// Parser states for the CSV state machine.
#derive(Eq)
enum State {
  StartField
  InField
  InQuotedField
  QuoteInQuotedField
}

///|
/// Parse CSV text into rows of fields.
///
/// Returns `Err(CsvError)` for an unterminated quoted field or for stray
/// characters after a closing quote. Empty input parses to zero rows.
pub fn parse(input : String) -> Result[Array[Array[String]], CsvError] {
  let chars = input.to_array()
  let rows : Array[Array[String]] = []
  let mut row : Array[String] = []
  let field = StringBuilder()
  let mut state = State::StartField
  let mut line = 1
  let mut column = 1
  let mut i = 0
  // Skip a UTF-8 BOM if present.
  if chars.length() > 0 && chars[0] == '\u{FEFF}' {
    i = 1
    column = 2
  }
  let mut field_started = false
  while i < chars.length() {
    let c = chars[i]
    match state {
      State::StartField =>
        if c == '"' {
          state = State::InQuotedField
          field_started = true
        } else if c == ',' {
          row.push(field.to_string())
          field.reset()
          field_started = false
        } else if c == '\n' || c == '\r' {
          // End of record. A completely empty line yields a one-field row
          // only when it is not the trailing newline of the input; this is
          // handled after the loop, so here we always close the row unless
          // nothing at all has been seen on this line.
          if field_started || row.length() > 0 {
            row.push(field.to_string())
            field.reset()
            rows.push(row)
            row = []
            field_started = false
          }
          if c == '\r' && i + 1 < chars.length() && chars[i + 1] == '\n' {
            i += 1
          }
          line += 1
          column = 0
        } else {
          field.write_char(c)
          state = State::InField
          field_started = true
        }
      State::InField =>
        if c == ',' {
          row.push(field.to_string())
          field.reset()
          state = State::StartField
          field_started = false
        } else if c == '\n' || c == '\r' {
          row.push(field.to_string())
          field.reset()
          rows.push(row)
          row = []
          state = State::StartField
          field_started = false
          if c == '\r' && i + 1 < chars.length() && chars[i + 1] == '\n' {
            i += 1
          }
          line += 1
          column = 0
        } else {
          field.write_char(c)
        }
      State::InQuotedField =>
        if c == '"' {
          state = State::QuoteInQuotedField
        } else {
          field.write_char(c)
          if c == '\n' {
            line += 1
            column = 0
          }
        }
      State::QuoteInQuotedField =>
        if c == '"' {
          field.write_char('"')
          state = State::InQuotedField
        } else if c == ',' {
          row.push(field.to_string())
          field.reset()
          state = State::StartField
          field_started = false
        } else if c == '\n' || c == '\r' {
          row.push(field.to_string())
          field.reset()
          rows.push(row)
          row = []
          state = State::StartField
          field_started = false
          if c == '\r' && i + 1 < chars.length() && chars[i + 1] == '\n' {
            i += 1
          }
          line += 1
          column = 0
        } else {
          return Err({
            message: "unexpected character after closing quote",
            line,
            column,
          })
        }
    }
    i += 1
    column += 1
  }
  match state {
    State::InQuotedField =>
      Err({ message: "unterminated quoted field", line, column, })
    _ => {
      if field_started || row.length() > 0 {
        row.push(field.to_string())
        rows.push(row)
      }
      Ok(rows)
    }
  }
}

///|
/// Whether a field must be quoted when serialized.
fn needs_quotes(field : String) -> Bool {
  for c in field {
    if c == ',' || c == '"' || c == '\n' || c == '\r' {
      return true
    }
  }
  false
}

///|
/// Serialize rows back to CSV text. Fields containing a comma, quote or
/// newline are quoted and inner quotes are doubled. Records are separated
/// by `\n` and the output ends with a trailing newline when non-empty.
pub fn stringify(rows : Array[Array[String]]) -> String {
  let out = StringBuilder()
  for row in rows {
    for index, field in row {
      if index > 0 {
        out.write_char(',')
      }
      if needs_quotes(field) {
        out.write_char('"')
        for c in field {
          if c == '"' {
            out.write_string("\"\"")
          } else {
            out.write_char(c)
          }
        }
        out.write_char('"')
      } else {
        out.write_string(field)
      }
    }
    out.write_char('\n')
  }
  out.to_string()
}

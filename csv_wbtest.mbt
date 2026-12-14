///|
test "parse simple rows" {
  assert_eq(parse("a,b,c\n1,2,3\n"), Ok([["a", "b", "c"], ["1", "2", "3"]]))
}

///|
test "parse without trailing newline" {
  assert_eq(parse("a,b"), Ok([["a", "b"]]))
}

///|
test "parse empty input" {
  assert_eq(parse(""), Ok([]))
}

///|
test "parse quoted fields with comma, quote and newline" {
  let input = "name,note\n\"Li, Lei\",\"said \"\"hi\"\"\nthen left\"\n"
  assert_eq(
    parse(input),
    Ok([["name", "note"], ["Li, Lei", "said \"hi\"\nthen left"]]),
  )
}

///|
test "parse CRLF and BOM" {
  assert_eq(parse("\u{FEFF}a,b\r\n1,2\r\n"), Ok([["a", "b"], ["1", "2"]]))
}

///|
test "parse empty fields" {
  assert_eq(parse("a,,c\n,,\n"), Ok([["a", "", "c"], ["", "", ""]]))
}

///|
test "unterminated quote is an error" {
  match parse("a,\"b\n") {
    Err(e) => assert_eq(e.message, "unterminated quoted field")
    Ok(_) => assert_true(false)
  }
}

///|
test "stray character after closing quote is an error" {
  match parse("\"a\"x,b\n") {
    Err(e) => assert_eq(e.message, "unexpected character after closing quote")
    Ok(_) => assert_true(false)
  }
}

///|
test "stringify quotes only when needed" {
  assert_eq(
    stringify([["a", "b,c"], ["say \"hi\"", "plain"]]),
    "a,\"b,c\"\n\"say \"\"hi\"\"\",plain\n",
  )
}

///|
test "parse/stringify round trip" {
  let rows = [["city", "note"], ["Wuhan", "hot, humid"], ["Beijing", "dry"]]
  assert_eq(parse(stringify(rows)), Ok(rows))
}

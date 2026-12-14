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

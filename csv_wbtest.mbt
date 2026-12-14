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

///|
test "table from_csv pads and truncates rows" {
  match Table::from_csv("a,b,c\n1,2\n3,4,5,6\n") {
    Ok(table) => {
      assert_eq(table.headers, ["a", "b", "c"])
      assert_eq(table.rows, [["1", "2", ""], ["3", "4", "5"]])
    }
    Err(_) => assert_true(false)
  }
}

///|
test "table select, filter, sort, count" {
  let csv = "name,city,score\n" +
    "ann,Wuhan,90\n" +
    "bob,Beijing,80\n" +
    "cat,Wuhan,70\n"
  match Table::from_csv(csv) {
    Ok(table) => {
      let selected = table.select(["city", "name"])
      assert_eq(selected.headers, ["city", "name"])
      assert_eq(selected.rows[0], ["Wuhan", "ann"])
      let wuhan = table.filter_eq("city", "Wuhan")
      assert_eq(wuhan.rows.length(), 2)
      let by_score = table.sort_by("score")
      assert_eq(by_score.rows[0][0], "cat")
      let by_score_desc = table.sort_by("score", ascending=false)
      assert_eq(by_score_desc.rows[0][0], "ann")
      assert_eq(table.count_by("city"), [("Wuhan", 2), ("Beijing", 1)])
      assert_eq(table.column_index("missing"), None)
    }
    Err(_) => assert_true(false)
  }
}

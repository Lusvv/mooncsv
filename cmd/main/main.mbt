///|
/// Runnable demo: parse a small CSV document, run a few table operations,
/// and print the results. Run with `moon run cmd/main` from the project root.
fn main {
  let csv = "name,city,score\n" +
    "ann,Wuhan,90\n" +
    "bob,Beijing,80\n" +
    "\"cat, jr.\",Wuhan,70\n"
  match @mooncsv.Table::from_csv(csv) {
    Err(e) => println("parse error at line \{e.line}: \{e.message}")
    Ok(table) => {
      println("== original ==")
      println(table.to_csv())
      println("== only Wuhan, sorted by score ==")
      println(table.filter_eq("city", "Wuhan").sort_by("score").to_csv())
      println("== count by city ==")
      for pair in table.count_by("city") {
        println("\{pair.0}: \{pair.1}")
      }
    }
  }
}

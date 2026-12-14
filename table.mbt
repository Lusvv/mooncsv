///|
/// A tiny header-aware table layer on top of `parse` / `stringify`.
/// Rows are kept as plain string arrays; every operation returns a new
/// table and never mutates the original.

///|
#derive(Debug, Eq)
pub struct Table {
  headers : Array[String]
  rows : Array[Array[String]]
}

///|
/// Build a table from CSV text whose first row is the header.
/// Rows shorter than the header are padded with empty strings; longer rows
/// are truncated, so every row has exactly `headers.length()` fields.
pub fn Table::from_csv(input : String) -> Result[Table, CsvError] {
  match parse(input) {
    Err(e) => Err(e)
    Ok([]) => Ok({ headers: [], rows: [], })
    Ok([headers, .. rest]) => {
      let width = headers.length()
      let rows = rest.map(row => {
        let normalized : Array[String] = []
        for i in 0..<width {
          normalized.push(if i < row.length() { row[i] } else { "" })
        }
        normalized
      })
      Ok({ headers, rows, })
    }
  }
}

///|
/// Serialize the table (header first) back to CSV text.
pub fn Table::to_csv(self : Table) -> String {
  let all : Array[Array[String]] = [self.headers]
  for row in self.rows {
    all.push(row)
  }
  stringify(all)
}

///|
/// Index of a column by header name, or `None` when absent.
pub fn Table::column_index(self : Table, name : String) -> Int32? {
  for index, header in self.headers {
    if header == name {
      return Some(index)
    }
  }
  None
}

///|
/// Keep only the named columns, in the given order.
/// Unknown column names are ignored.
pub fn Table::select(self : Table, names : Array[String]) -> Table {
  let indices : Array[Int32] = []
  let headers : Array[String] = []
  for name in names {
    match self.column_index(name) {
      Some(index) => {
        indices.push(index)
        headers.push(name)
      }
      None => ()
    }
  }
  let rows = self.rows.map(row => indices.map(index => row[index]))
  { headers, rows, }
}

///|
/// Keep rows whose `column` field equals `value`.
/// An unknown column yields an empty table with the same headers.
pub fn Table::filter_eq(self : Table, column : String, value : String) -> Table {
  match self.column_index(column) {
    None => { headers: self.headers, rows: [], }
    Some(index) => {
      let rows = self.rows.filter(row => row[index] == value)
      { headers: self.headers, rows, }
    }
  }
}

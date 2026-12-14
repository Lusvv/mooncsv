# mooncsv

一个零依赖、纯 MoonBit 实现的 CSV 工具库：RFC 4180 解析/序列化 + 带表头的表格操作（选列、过滤、排序、分组计数）。

A small, dependency-free RFC 4180 CSV parser/serializer and table toolkit written in pure MoonBit. No IO in the library itself, so it works on wasm, JS and native targets.

## 功能 / Features

- `parse(input)`：单遍状态机解析。支持引号字段、`""` 转义、字段内逗号与换行、CRLF/LF/CR、UTF-8 BOM、无尾随换行；错误带 1 起始的行/列位置。
- `stringify(rows)`：序列化回 CSV，仅在必要时加引号，内嵌引号自动双写。
- `Table::from_csv` / `to_csv`：首行为表头，行宽自动补齐/截断。
- `Table::select` / `filter_eq` / `sort_by`（稳定排序）/ `count_by` / `column_index`。

## 快速开始 / Quick start

需要 MoonBit 工具链（`moon`）。安装见 <https://www.moonbitlang.com/download>：

```bash
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash
```

运行示例（解析一小段 CSV，做过滤/排序/计数并打印）：

```bash
moon run cmd/main
```

预期输出（节选）：

```text
== original ==
name,city,score
ann,Wuhan,90
bob,Beijing,80
"cat, jr.",Wuhan,70

== only Wuhan, sorted by score ==
name,city,score
"cat, jr.",Wuhan,70
ann,Wuhan,90

== count by city ==
Wuhan: 2
Beijing: 1
```

运行测试：

```bash
moon test
```

## 用法示例 / Usage

```moonbit
let csv = "name,city\nann,Wuhan\nbob,Beijing\n"
match @mooncsv.Table::from_csv(csv) {
  Ok(table) => println(table.filter_eq("city", "Wuhan").to_csv())
  Err(e) => println("parse error at line \{e.line}: \{e.message}")
}
```

示例数据见 `examples/people.csv`（含引号、转义与多行字段）。

## 项目结构 / Layout

- `csv.mbt`：解析器状态机 + 序列化，核心逻辑约 200 行。
- `table.mbt`：表头感知的表格层。
- `csv_wbtest.mbt`：12 个白盒测试，覆盖引号/转义/CRLF/BOM/错误定位/往返一致性/表格操作。
- `cmd/main/main.mbt`：可运行示例。

## 路线图 / Roadmap

- [ ] 类型推断与数值列（求和/平均）
- [ ] 自定义分隔符（TSV/分号）与引号字符
- [ ] 流式/增量解析 API（大文件分块输入）
- [ ] 命令行工具：`mooncsv select/filter/sort file.csv`
- [ ] 发布到 mooncakes.io

## 许可证 / License

Apache-2.0

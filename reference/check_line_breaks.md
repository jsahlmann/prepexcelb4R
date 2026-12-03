# Find line breaks in cells

Finds line breaks within variable names or text values. In the result,
line breaks in the cell content are made visible as \`\<LF\>\` or
\`\<CR\>\`.

## Usage

``` r
check_line_breaks(file, sheet, variable_row, data_start_row = variable_row + 1)
```

## Arguments

- file:

  Path to the Excel file.

- sheet:

  Sheet name or sheet number.

- variable_row:

  Excel row containing the column names.

- data_start_row:

  First data row.

## Value

A data frame with one row per cell with a line break and the columns
\`Cell_Address\`, \`Variable\`, \`Cell_Content\`, and \`Line_Break\`.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_leerzeichen_2.xlsx",
                    package = "prepexcelb4R")
check_line_breaks(file, "Tabelle1", variable_row = 1)
#> Cells with line breaks: 1
#>   Cell_Address Variable        Cell_Content Line_Break
#> 1           C8       19 Treatment <CR><LF>A       CRLF
```

# Find empty rows

Finds completely empty rows within the data area, limited to the columns
between the first and the last header. Empty trailing rows after the
last content cannot be detected without knowing the end of the table.

## Usage

``` r
check_empty_rows(file, sheet, variable_row, data_start_row = variable_row + 1)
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

A data frame with one row per empty row and the column \`Excel_Row\`.

## Details

The helper function \`.read_check_area()\` is called internally.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_leerzeile.xlsx",
                    package = "prepexcelb4R")
check_empty_rows(file, "Tabelle1", variable_row = 1)
#> Empty rows in the data area: 1
#>   Excel_Row
#> 1        10
```

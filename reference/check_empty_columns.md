# Find completely empty columns

Lists the columns that are completely empty both in the variable row and
in the data area. The result contains the Excel column number; if no
column name is present, a substitute name such as \`Column_3\` appears.

## Usage

``` r
check_empty_columns(
  file,
  sheet,
  variable_row,
  data_start_row = variable_row + 1
)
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

A data frame with one row per empty column and the columns
\`Column_Number\` and \`Variable\`.

## Details

The helper function \`.read_check_area()\` is called internally.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_leerspalte.xlsx",
                    package = "prepexcelb4R")
check_empty_columns(file, "Tabelle1", variable_row = 1)
#> Completely empty columns in the data area: 1
#>   Column_Number Variable
#> 1             5 Column_5
```

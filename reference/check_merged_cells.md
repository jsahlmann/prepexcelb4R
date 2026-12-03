# Find merged cells

Lists the merged cell ranges in a sheet and marks whether a range
touches the variable row. Merged cells in the variable row lead to
problems when the data are imported.

## Usage

``` r
check_merged_cells(file, sheet = 1, variable_row = 1)
```

## Arguments

- file:

  Path to the Excel file.

- sheet:

  Sheet name or sheet number.

- variable_row:

  Excel row containing the column names.

## Value

A data frame with one row per merged range and the columns
\`Cell_Range\`, \`Row_From\`, \`Row_To\`, and \`Variable_Row_Affected\`.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_zellen_verbunden.xlsx",
                    package = "prepexcelb4R")
check_merged_cells(file, "Tabelle1")
#> Merged cell ranges: 1
#> Merges in the variable row: 0
#>                 Cell_Range Row_From Row_To Variable_Row_Affected
#> 1 <mergeCell ref="D4:E4"/>        4      4                 FALSE
```

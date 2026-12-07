# Perform several checks and return a checklist with the results

Performs:

## Usage

``` r
check_all(file, sheet = 1, variable_row = 1, data_start_row = 2)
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

A data frame with one row per check and the columns \`Ok\`, \`Not_Ok\`,
\`Check\`, and \`Action\`.

## Details

\- Check for merged cells - Check for valid variable names - Check for
multiple data types per column

## Examples

``` r
file <- system.file("extdata", "import_beispiel_doppelte_spalte.xlsx",
                    package = "prepexcelb4R")
check_all(file, "Tabelle1")
#> Merged cell ranges: 0
#> Merges in the variable row: 0
#> Invalid variable names: 0
#> Duplicate variable names: 1
#> Variables with more than one data type: 0
#>   Ok Not_Ok          Check                 Action
#> 1 OK          Merged cells                   None
#> 2    Not OK Variable names Repair variable names.
#> 3 OK        Multiple types                   None
```

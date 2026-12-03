# Check variable names

Counts invalid R names and duplicate names in the header row of an Excel
sheet. A name is invalid if it differs from its make.names version, for
example because it contains spaces or special characters.

## Usage

``` r
check_variable_names(file, sheet = 1, variable_row = 1)
```

## Arguments

- file:

  Path to the Excel file.

- sheet:

  Sheet name or sheet number.

- variable_row:

  Excel row containing the column names.

## Value

A data frame with one row per Excel column and the columns \`Position\`,
\`Name\`, \`Invalid\`, \`Duplicate\`, and \`Occurrences\`. \`Invalid\`
marks names that are not valid R names, \`Duplicate\` marks names that
occur more than once.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_doppelte_spalte.xlsx",
                    package = "prepexcelb4R")
check_variable_names(file, "Tabelle1")
#> Invalid variable names: 0
#> Duplicate variable names: 1
#>   Position    Name Invalid Duplicate Occurrences
#> 1        1 USUBJID   FALSE     FALSE           1
#> 2        2  ICFDTC   FALSE     FALSE           1
#> 3        3  ACTTRT   FALSE     FALSE           1
#> 4        4  HEIGHT   FALSE     FALSE           1
#> 5        5  WEIGHT   FALSE     FALSE           1
#> 6        6   STDTC   FALSE      TRUE           2
#> 7        7   SCORE   FALSE     FALSE           1
#> 8        8   STDTC   FALSE      TRUE           2
```

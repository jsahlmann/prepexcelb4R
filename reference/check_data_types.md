# Check data types per column

Counts, per variable, the non-empty values of the detected types:
logical, numeric, date, text, and other. \`Multiple_Types\` is TRUE if a
column contains more than one type.

## Usage

``` r
check_data_types(file, sheet, variable_row = 1, data_start_row = 2)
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

A data frame with one row per variable and the columns \`Variable\`,
\`Count_Logical\`, \`Count_Numeric\`, \`Count_Date\`, \`Count_Text\`,
\`Count_Other\`, and \`Multiple_Types\`.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_errors.xlsx",
                    package = "prepexcelb4R")
check_data_types(file, "Tabelle1", variable_row = 1, data_start_row = 2)
#> Variables with more than one data type: 2
#>   Variable Count_Logical Count_Numeric Count_Date Count_Text Count_Other
#> 1  USUBJID             0             0          0         10           0
#> 2   ICFDTC             0             0          9          1           0
#> 3   ACTTRT             0             0          0         10           0
#> 4   HEIGHT             0            10          0          0           0
#> 5   WEIGHT             0            10          0          0           0
#> 6    STDTC             0             0          0         10           0
#> 7    SCORE             0             9          0          1           0
#>   Multiple_Types
#> 1          FALSE
#> 2           TRUE
#> 3          FALSE
#> 4          FALSE
#> 5          FALSE
#> 6          FALSE
#> 7           TRUE
```

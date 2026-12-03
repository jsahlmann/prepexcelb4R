# Extract variable codings from an Excel file

Extracts coding information from an Excel file in which the first row
contains the variable names and a later row contains the codings. A
coding is a string such as "1=female, 2=male, 3=diverse". The result is
a data frame in long format with one row per code and the respective
label.

## Usage

``` r
extract_codings(file, sheet = 1, coding_row = 2)
```

## Arguments

- file:

  Path to the Excel file.

- sheet:

  Sheet name or sheet number.

- coding_row:

  Excel row containing the codings. The variable names must be in row 1
  and the data must start after the coding row.

## Value

A data frame in long format with the columns \`Variable\`, \`Code\`,
\`Label\`, and \`Duplicate\`. \`Duplicate\` is TRUE for codes that occur
more than once for the same variable. If the file contains no codings,
an empty data frame with these columns is returned.

## Details

Codes must be numeric. Labels must not contain commas or semicolons,
because these characters separate the code-label pairs. Variables
without a coding in the coding row are not included in the result. Codes
that occur more than once for the same variable are flagged in the
column \`Duplicate\`.

## Examples

``` r
file <- system.file("extdata", "data_with_codes.xlsx",
                    package = "prepexcelb4R")
extract_codings(file, "Tabelle1")
#> Duplicate codes: 0
#>   Variable Code     Label Duplicate
#> 1   Gender    1    female     FALSE
#> 2   Gender    2      male     FALSE
#> 3   Gender    3   diverse     FALSE
#> 4     Side    1         l     FALSE
#> 5     Side    2         r     FALSE
#> 6 Surditas    1 one-sided     FALSE
#> 7 Surditas    2 two-sided     FALSE
```

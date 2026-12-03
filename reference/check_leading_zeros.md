# Check leading zeros

Distinguishes text values such as "00123" from numeric cells with a
number format such as 00000, which only displays leading zeros in Excel.
Leading zeros in identifiers can be important; review the hits on their
merits.

## Usage

``` r
check_leading_zeros(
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

A data frame with one row per column and the columns \`Variable\`,
\`Count_Text_Values_With_Leading_Zeros\`,
\`Count_Numbers_With_Display_Zeros\`, \`Suspicion\`, and \`Examples\`.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_fuehrende_nullen.xlsx",
                    package = "prepexcelb4R")
check_leading_zeros(file, "Tabelle1", variable_row = 1)
#> Columns with leading zeros or corresponding number format: 1
#>   Variable Count_Text_Values_With_Leading_Zeros
#> 1  USUBJID                                    0
#> 2   ICFDTC                                    0
#> 3   ACTTRT                                    0
#> 4   HEIGHT                                    0
#> 5   WEIGHT                                    0
#> 6    STDTC                                    0
#> 7    SCORE                                    0
#>   Count_Numbers_With_Display_Zeros Suspicion
#> 1                                0     FALSE
#> 2                                0     FALSE
#> 3                                0     FALSE
#> 4                                0     FALSE
#> 5                               10      TRUE
#> 6                                0     FALSE
#> 7                                0     FALSE
#>                                                                                                                                Examples
#> 1                                                                                                                                      
#> 2                                                                                                                                      
#> 3                                                                                                                                      
#> 4                                                                                                                                      
#> 5 E2 = 65 (Format 00000.00); E3 = 67 (Format 00000.00); E4 = 69 (Format 00000.00); E5 = 57 (Format 00000.00); E6 = 64 (Format 00000.00)
#> 6                                                                                                                                      
#> 7                                                                                                                                      
```

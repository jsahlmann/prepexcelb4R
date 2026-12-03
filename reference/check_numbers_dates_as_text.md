# Check numbers and dates stored as text

Searches column by column for text values that look like numbers or
common date formats. The results are hints for manual review;
identifiers such as "00123" may be text intentionally.

## Usage

``` r
check_numbers_dates_as_text(
  file,
  sheet,
  variable_row = 1,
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
\`Count_Numbers_As_Text\`, \`Count_Dates_As_Text\`, \`Suspicion\`, and
\`Examples\`.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_zahlen_als_text.xlsx",
                    package = "prepexcelb4R")
check_numbers_dates_as_text(file, "Tabelle1", variable_row = 1,
                            data_start_row = 2)
#> Columns with numbers or dates as text: 1
#>   Variable Count_Numbers_As_Text Count_Dates_As_Text Suspicion
#> 1  USUBJID                     0                   0     FALSE
#> 2   ICFDTC                     0                   0     FALSE
#> 3   ACTTRT                     0                   0     FALSE
#> 4   HEIGHT                     0                   0     FALSE
#> 5   WEIGHT                     0                   0     FALSE
#> 6    STDTC                     0                   0     FALSE
#> 7    SCORE                     0                   0     FALSE
#> 8   SCOREC                    10                   0      TRUE
#>                                 Examples
#> 1                                       
#> 2                                       
#> 3                                       
#> 4                                       
#> 5                                       
#> 6                                       
#> 7                                       
#> 8 H2 = 1; H3 = 2; H4 = 2; H5 = 3; H6 = 0
```

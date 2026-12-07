# Display the contents of an Excel file

Shows, for every sheet of the workbook, the number of used columns and
rows as well as the upper left and lower right used cells. Values and
formulas count as used, including formulas that display an empty string.

## Usage

``` r
check_contents(file)
```

## Arguments

- file:

  Path to the Excel file.

## Value

A data frame with one row per sheet and the columns \`Sheet\`,
\`Sheet_Number\`, \`Path\`, \`File_Name\`, \`Column_Count\`,
\`Row_Count\`, \`Upper_Left\`, and \`Lower_Right\`.

## Examples

``` r
file <- system.file("extdata", "import_beispiel.xlsx",
                    package = "prepexcelb4R")
check_contents(file)
#>      Sheet Sheet_Number                                                 Path
#> 1 Tabelle1            1 /home/runner/work/_temp/Library/prepexcelb4R/extdata
#> 2 Tabelle2            2 /home/runner/work/_temp/Library/prepexcelb4R/extdata
#>              File_Name Column_Count Row_Count Upper_Left Lower_Right
#> 1 import_beispiel.xlsx            7        11         A1         G11
#> 2 import_beispiel.xlsx            2         8         A1          B8
```

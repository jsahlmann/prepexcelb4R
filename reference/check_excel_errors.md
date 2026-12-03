# Find Excel error values

Shows the cell addresses and the stored Excel error values such as
\`#N/A\`, \`#VALUE!\`, or \`#REF!\`. Text that merely looks like an
error value is not recognized as an Excel error.

## Usage

``` r
check_excel_errors(file, sheet)
```

## Arguments

- file:

  Path to the Excel file.

- sheet:

  Sheet name or sheet number.

## Value

A data frame with one row per error cell and the columns
\`Cell_Address\` and \`Error_Value\`.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_excel_fehler.xlsx",
                    package = "prepexcelb4R")
check_excel_errors(file, "Tabelle1")
#> Excel error values found: 1
#>   Cell_Address Error_Value
#> 1           D6     #DIV/0!
```

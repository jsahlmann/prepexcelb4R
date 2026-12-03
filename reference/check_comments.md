# Read cell comments

Lists the comments of a sheet with cell address, author, and comment
text. The author is output separately from the comment text.

## Usage

``` r
check_comments(file, sheet = 1)
```

## Arguments

- file:

  Path to the Excel file.

- sheet:

  Sheet name or sheet number.

## Value

A data frame with one row per comment and the columns \`Cell_Address\`,
\`Author\`, and \`Comment\`.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_kommentar.xlsx",
                    package = "prepexcelb4R")
check_comments(file, "Tabelle1")
#> Comments in the sheet: 1
#>   Cell_Address            Author                       Comment
#> 1           D6 Dr. Jörg Sahlmann Beispielkommentar in Zelle D6
```

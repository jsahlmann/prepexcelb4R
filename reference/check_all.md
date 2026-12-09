# Perform all checks and return a checklist with the results

Performs all available checks and returns one row per check:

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
\`Review\`, \`Check\`, and \`Action\`. Exactly one of \`Ok\`,
\`Not_Ok\`, and \`Review\` is filled per row.

## Details

\- Merged cells - Variable names - Empty rows - Empty columns - Multiple
data types per column - Excel error values - Numbers or dates as text -
Leading zeros - Missing value codes - Whitespace - Line breaks -
Comments - Background colors - Font colors

Checks whose findings break the import or corrupt the data are marked
\`Not OK\`. Checks whose findings may be intentional, such as leading
zeros in identifiers, missing value codes, or explanatory comments, are
marked \`Review\`. The checklist gives a global signal per check without
the details; run the individual check functions to see the details.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_doppelte_spalte.xlsx",
                    package = "prepexcelb4R")
check_all(file, "Tabelle1")
#>    Ok Not_Ok Review                    Check                 Action
#> 1  OK                           Merged cells                   None
#> 2     Not OK                  Variable names Repair variable names.
#> 3  OK                             Empty rows                   None
#> 4  OK                          Empty columns                   None
#> 5  OK                         Multiple types                   None
#> 6  OK                     Excel error values                   None
#> 7  OK               Numbers or dates as text                   None
#> 8  OK                          Leading zeros                   None
#> 9  OK                    Missing value codes                   None
#> 10 OK                             Whitespace                   None
#> 11 OK                            Line breaks                   None
#> 12 OK                               Comments                   None
#> 13 OK                      Background colors                   None
#> 14 OK                            Font colors                   None
```

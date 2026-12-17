# Check whether a combination of variables uniquely identifies rows

Checks whether the selected variables together form a unique key for the
rows of a data frame. A combination qualifies when no row combination
occurs more than once and no selected variable contains a missing value
in any row.

## Usage

``` r
check_id_multiple(data, variables)
```

## Arguments

- data:

  Data frame to inspect.

- variables:

  Character vector with the names of the variables that form the key.

## Value

A data frame with one row and the columns \`Variables\`, \`Row_Count\`,
\`Unique_Combinations\`, \`Duplicated_Rows\`, \`Missing_Rows\`, and
\`Is_Unique\`. \`Variables\` contains the selected variable names
separated by commas. \`Duplicated_Rows\` counts rows whose combination
already occurred in an earlier row. \`Missing_Rows\` counts rows with a
missing value in at least one selected variable. \`Is_Unique\` is TRUE
when both counts are zero.

## Examples

``` r
data <- data.frame(
  Site = c("A", "A", "B", "B"),
  Visit = c(1, 2, 1, 1)
)
check_id_multiple(data, c("Site", "Visit"))
#> Selected variables uniquely identify each row: FALSE
#>     Variables Row_Count Unique_Combinations Duplicated_Rows Missing_Rows
#> 1 Site, Visit         4                   3               1            0
#>   Is_Unique
#> 1     FALSE
```

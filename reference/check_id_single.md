# Find a single column that uniquely identifies each row

Checks every column of a data frame for a unique value in each row. A
column qualifies when it contains no missing values and no value occurs
more than once. Such a column can serve as an identifier and is kept
unchanged by \[shuffle_data()\].

## Usage

``` r
check_id_single(data)
```

## Arguments

- data:

  Data frame to inspect.

## Value

A data frame with one row per qualifying column and the columns
\`Variable\`, \`Class\`, \`Unique_Values\`, and \`Missing_Values\`. If
no column qualifies, an empty data frame with these columns is returned.

## Examples

``` r
data <- data.frame(
  Id = c("ID_001", "ID_002", "ID_003"),
  Group = c("A", "A", "B"),
  Value = c(1.5, 2.5, 3.5)
)
check_id_single(data)
#> Columns with a unique value in every row: 2
#>   Variable     Class Unique_Values Missing_Values
#> 1       Id character             3              0
#> 2    Value   numeric             3              0
```

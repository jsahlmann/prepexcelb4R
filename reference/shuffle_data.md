# Shuffle data for anonymization

Replaces the values of non-identifier columns with random values that
preserve the column type and distribution. Identifier columns are kept
unchanged.

## Usage

``` r
shuffle_data(
  data,
  id = NULL,
  seed = NULL,
  max_categories = 10,
  free_text_min_length = 20
)
```

## Arguments

- data:

  Data frame to shuffle.

- id:

  Character vector with the names of the identifier columns that are
  kept unchanged. If \`NULL\` (default), columns that uniquely identify
  each row are detected with \[check_id_single()\] and kept unchanged;
  columns that look like free text are not treated as identifiers. Pass
  \`id\` explicitly if unique measurement columns should be shuffled.
  Use \`character(0)\` to shuffle all columns.

- seed:

  Optional seed for reproducible results.

- max_categories:

  Maximum number of distinct non-missing values for a text or factor
  column to be treated as categorical. Defaults to 10.

- free_text_min_length:

  Minimum length (number of characters) for the free-text heuristic.
  Defaults to 20.

## Value

A data frame with the same columns, classes, and row count as \`data\`,
but with shuffled values in the non-identifier columns. The attribute
\`shuffle_actions\` contains a data frame with one row per column and
the columns \`Variable\`, \`Class\`, and \`Action\`, describing whether
the column was kept, resampled, cleared, or left unchanged.

## Details

The columns are classified by their R type:

- Logical and categorical columns (factors, or text columns with at most
  \`max_categories\` distinct non-missing values) are filled with random
  draws from the observed categories, proportional to their observed
  frequencies.

- Numeric columns are filled with random draws from the observed
  non-missing values.

- Date and date-time columns are filled with random draws from the
  observed non-missing dates.

- Free-text columns are cleared to \`NA\`. A text column is treated as
  free text when at least half of its non-missing values are longer than
  \`free_text_min_length\` characters and more than half of the
  non-missing values are distinct. Text columns that are neither free
  text by this heuristic nor limited categorical columns are also
  cleared.

- Other column types are left unchanged.

Missing values keep their positions in all columns. Values are drawn
with replacement, so the empirical distribution is preserved.

## Examples

``` r
data <- data.frame(
  Id = c("ID_001", "ID_002", "ID_003", "ID_004"),
  Group = c("A", "A", "B", "B"),
  Score = c(10, 20, 30, 40),
  Date = as.Date(c("2024-01-01", "2024-01-02",
                   "2024-01-03", "2024-01-04")),
  Comment = c(
    "This is a long free text comment.",
    "Another long free text comment.",
    "A third long free text comment.",
    "A fourth long free text comment."
  ),
  stringsAsFactors = FALSE
)
shuffle_data(data, seed = 42)
#> Columns shuffled (categorical: 1, numeric: 0, date: 0); free text cleared: 1; ID kept: 3; unchanged: 0
#>       Id Group Score       Date Comment
#> 1 ID_001     A    10 2024-01-01    <NA>
#> 2 ID_002     A    20 2024-01-02    <NA>
#> 3 ID_003     A    30 2024-01-03    <NA>
#> 4 ID_004     A    40 2024-01-04    <NA>
```

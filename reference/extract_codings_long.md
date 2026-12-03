# Extract codings in long format and convert variables to factors

Reads a codebook in long format from an Excel file: the first row
contains the variable names, the following rows contain the code and the
label separated by a separator (default "-\>"), for example "1 -\>
female". The number of rows can differ between variables. Variables of
the data frame with a coding are converted to factors. The coded
variables are moved to the front of the data frame, each followed by its
factor column with the suffix "\_fct".

## Usage

``` r
extract_codings_long(data, file, sheet = 1, separator = "->")
```

## Arguments

- data:

  Data frame with the variables to be converted.

- file:

  Path to the Excel file with the codebook.

- sheet:

  Sheet name or sheet number of the codebook.

- separator:

  Character string that separates the code and the label in an entry.

## Value

A data frame in which the coded variables are converted to factors. The
coded variables are moved to the front of the data frame, each followed
by its factor column with the suffix \`\_fct\`. Variables without a
coding remain unchanged.

## Details

Code and label are trimmed on both sides to remove leading and trailing
white spaces. Entries without the separator are ignored. The separator
is interpreted literally, not as a regular expression. Codes that occur
more than once for the same variable lead to an error, because they
would produce invalid factors.

## Examples

``` r
codebook <- system.file("extdata", "codes_without_data_long.xlsx",
                        package = "prepexcelb4R")
data <- data.frame(
  Id = c("ID_001", "ID_002"),
  Gender = c("1", "2"),
  Age = c(32, 23),
  Side = c("1", "2"),
  Surditas = c("1", "2")
)
extract_codings_long(data, codebook, "Tabelle1")
#>   Gender Gender_fct Side Side_fct Surditas Surditas_fct     Id Age
#> 1      1     female    1     left        1    one-sided ID_001  32
#> 2      2       male    2    right        2    two-sided ID_002  23
```

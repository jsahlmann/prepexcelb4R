# Checking an Excel spreadsheet - Workflow

``` r


library(prepexcelb4R)
```

## How to start

### Some information about your Excel file

What do you know about your Excel file?

- Location in the file directory
- Row number of the row with the variable names / header names
- Row number of the row where the first row with data starts

``` r


my_file <- system.file("extdata", "import_beispiel.xlsx", package = "prepexcelb4R") 
my_header_row <- 1
my_first_data_row <- 2
```

### Check all

The function check_all() gives a global overview of the most important
checks.

``` r


prepexcelb4R::check_all(my_file)
#>    Ok Not_Ok Review                    Check Action
#> 1  OK                           Merged cells   None
#> 2  OK                         Variable names   None
#> 3  OK                             Empty rows   None
#> 4  OK                          Empty columns   None
#> 5  OK                         Multiple types   None
#> 6  OK                     Excel error values   None
#> 7  OK               Numbers or dates as text   None
#> 8  OK                          Leading zeros   None
#> 9  OK                    Missing value codes   None
#> 10 OK                             Whitespace   None
#> 11 OK                            Line breaks   None
#> 12 OK                               Comments   None
#> 13 OK                      Background colors   None
#> 14 OK                            Font colors   None
```

Those checks which show a suspect result, can be examined with the
following checks.

## Checks for single aspects

The sequence of the following individual tests is the same as in the
global table in
[`check_all()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_all.md).

### Merged cells

#### Check

First, you have a look whether there are any merged cells.

``` r


result <- prepexcelb4R::check_merged_cells(file = my_file,
                                 sheet = 1,
                                 variable_row = 1)
#> Merged cell ranges: 0
#> Merges in the variable row: 0

result
#> [1] Cell_Range            Row_From              Row_To               
#> [4] Variable_Row_Affected
#> <0 rows> (or 0-length row.names)
```

If there are no merged cells, you get a data frame with zero rows as a
result.

``` r


my_file_with_problems <- system.file("extdata", "import_beispiel_zellen_verbunden.xlsx", 
                                     package = "prepexcelb4R") 

result <- prepexcelb4R::check_merged_cells(file = my_file_with_problems,
                                 sheet = 1,
                                 variable_row = 1)
#> Merged cell ranges: 1
#> Merges in the variable row: 0

result
#>                 Cell_Range Row_From Row_To Variable_Row_Affected
#> 1 <mergeCell ref="D4:E4"/>        4      4                 FALSE
```

If there are any merged cells, you get a row for each merged cell range.

``` r


my_file_with_problems <- system.file("extdata", "import_beispiel_zellen_verbunden_zeile_1.xlsx", 
                                     package = "prepexcelb4R") 

result <- prepexcelb4R::check_merged_cells(file = my_file_with_problems,
                                 sheet = 1,
                                 variable_row = 1)
#> Merged cell ranges: 2
#> Merges in the variable row: 1

result
#>                 Cell_Range Row_From Row_To Variable_Row_Affected
#> 1 <mergeCell ref="D4:E4"/>        4      4                 FALSE
#> 2 <mergeCell ref="E1:F1"/>        1      1                  TRUE
```

If the row with the variable names is affected, the respective flag in
the last column of the data frame will be set to TRUE.

#### Fix

If you have merged cells in your spreadsheet, remove them directly in
the Excel program and fill the cells which are available now with data,
if necessary.

### File names

#### Check

There are certain assumptions for valid variable names.

A syntactically valid name consists of letters, numbers and the dot or
underline characters and starts with a letter or the dot not followed by
a number.

``` r


result <- prepexcelb4R::check_variable_names(file = my_file,
                                 sheet = 1,
                                 variable_row = 1)
#> Invalid variable names: 0
#> Duplicate variable names: 0

result
#>   Position    Name Invalid Duplicate Occurrences
#> 1        1 USUBJID   FALSE     FALSE           1
#> 2        2  ICFDTC   FALSE     FALSE           1
#> 3        3  ACTTRT   FALSE     FALSE           1
#> 4        4  HEIGHT   FALSE     FALSE           1
#> 5        5  WEIGHT   FALSE     FALSE           1
#> 6        6   STDTC   FALSE     FALSE           1
#> 7        7   SCORE   FALSE     FALSE           1
```

The function returns a data frame with a row for each column and an
indicator which shows whether the variable name is invalid or
duplicated.

#### Fix

Edit the variable names directly in Excel and repeat the function until
all variable names are valid and unique.

### Column data types

Es is very easy in Excel to get columns with different data types.
During the import different data types will be casted to the most
general type, usually character.

Information might get lost in this process.

#### Check

Check the data types of each column with the following function.

``` r


result <- prepexcelb4R::check_data_types(file = my_file,
                                 sheet = 1,
                                 variable_row = 1)
#> Variables with more than one data type: 0

result
#>   Variable Count_Logical Count_Numeric Count_Date Count_Text Count_Other
#> 1  USUBJID             0             0          0         10           0
#> 2   ICFDTC             0             0         10          0           0
#> 3   ACTTRT             0             0          0         10           0
#> 4   HEIGHT             0            10          0          0           0
#> 5   WEIGHT             0            10          0          0           0
#> 6    STDTC             0             0          0         10           0
#> 7    SCORE             0            10          0          0           0
#>   Multiple_Types
#> 1          FALSE
#> 2          FALSE
#> 3          FALSE
#> 4          FALSE
#> 5          FALSE
#> 6          FALSE
#> 7          FALSE
```

#### Fix

If you are not sure which cells have which data type, you can use the
function
[`color_cell_types()`](https://jsahlmann.github.io/prepexcelb4R/reference/color_cell_types.md)
which writes a copy the Excel spreadsheet with different backgroup
colors for each data type of the cells.

After you identified the incorrect cells and edited them you can rerun
the function until each column shows only one data type.

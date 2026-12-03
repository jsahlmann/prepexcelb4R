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

### First checks

#### Look for merged cells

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

#### Fix merged cells

If you have merged cells in your spreadsheet, remove them and fill the
cells which are available now with data, if necessary.

#### Check file names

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

#### Fix file names

#### Check column data types

## Check all

``` r


prepexcelb4R::check_all(my_file)
#> Merged cell ranges: 0
#> Merges in the variable row: 0
#> Invalid variable names: 0
#> Duplicate variable names: 0
#> Variables with more than one data type: 0
#>   ok not_ok          check action
#> 2 OK          Merged cells   None
#> 3 OK        Variable names   None
#> 4 OK        Multiple types   None
```

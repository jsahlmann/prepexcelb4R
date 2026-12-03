# Displays the contents of an Excel file

Displays the contents of an Excel file

## Usage

``` r
check_contents(file)
```

## Arguments

- file:

  Path to the Excel file.

## Value

A data frame with one row per sheet and the columns \`sheet\`,
\`sheetnumber\`,\`path\`, \`filename\`, \`colnum\`, \`rownum\`,
\`upperleft\`, and \`lowerright\`.

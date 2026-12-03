# Find cells with deviating background fill

Finds cells with a direct fill and outputs the cell address, the fill
description, and the foreground and background colors. With a solid
fill, \`Foreground_Color\` corresponds to the visible cell color.
Conditional formatting is not detected.

## Usage

``` r
check_background_colors(file, sheet)
```

## Arguments

- file:

  Path to the Excel file.

- sheet:

  Sheet name or sheet number.

## Value

A data frame with one row per filled cell and the columns
\`Cell_Address\`, \`Fill_Description\`, \`Foreground_Color\`, and
\`Background_Color\`.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_farbig.xlsx",
                    package = "prepexcelb4R")
check_background_colors(file, "Tabelle1")
#> Cells with deviating background fill: 2
#>   Cell_Address                                              Fill_Description
#> 1           F5 solid; fgColor rgb=FFFF0000; bgColor rgb=FFFFFFFF; indexed=65
#> 2           C7 solid; fgColor rgb=FFFFFF00; bgColor rgb=FFFFFFFF; indexed=65
#>   Foreground_Color         Background_Color
#> 1     rgb=FFFF0000 rgb=FFFFFFFF; indexed=65
#> 2     rgb=FFFFFF00 rgb=FFFFFFFF; indexed=65
```

# Find cells with explicit font color

Lists the cells with an explicit font color. To see only deviations from
black, filter out entries whose \`Font_Color\` contains \`FF000000\`.

## Usage

``` r
check_font_colors(file, sheet)
```

## Arguments

- file:

  Path to the Excel file.

- sheet:

  Sheet name or sheet number.

## Value

A data frame with one row per cell with an explicit font color and the
columns \`Cell_Address\` and \`Font_Color\`.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_schriftfarbe.xlsx",
                    package = "prepexcelb4R")
check_font_colors(file, "Tabelle1")
#> Cells with explicit font color: 77
#>    Cell_Address                Font_Color
#> 1            A1 rgb=FF000000; theme=text1
#> 2            B1 rgb=FF000000; theme=text1
#> 3            C1 rgb=FF000000; theme=text1
#> 4            D1 rgb=FF000000; theme=text1
#> 5            E1 rgb=FF000000; theme=text1
#> 6            F1 rgb=FF000000; theme=text1
#> 7            G1 rgb=FF000000; theme=text1
#> 8            A2 rgb=FF000000; theme=text1
#> 9            B2 rgb=FF000000; theme=text1
#> 10           C2 rgb=FF000000; theme=text1
#> 11           D2 rgb=FF000000; theme=text1
#> 12           E2 rgb=FF000000; theme=text1
#> 13           F2 rgb=FF000000; theme=text1
#> 14           G2 rgb=FF000000; theme=text1
#> 15           A3 rgb=FF000000; theme=text1
#> 16           B3 rgb=FF000000; theme=text1
#> 17           C3 rgb=FF000000; theme=text1
#> 18           D3 rgb=FF000000; theme=text1
#> 19           E3 rgb=FF000000; theme=text1
#> 20           F3 rgb=FF000000; theme=text1
#> 21           G3 rgb=FF000000; theme=text1
#> 22           A4 rgb=FF000000; theme=text1
#> 23           B4 rgb=FF000000; theme=text1
#> 24           C4              rgb=FFFF0000
#> 25           D4 rgb=FF000000; theme=text1
#> 26           E4 rgb=FF000000; theme=text1
#> 27           F4 rgb=FF000000; theme=text1
#> 28           G4 rgb=FF000000; theme=text1
#> 29           A5 rgb=FF000000; theme=text1
#> 30           B5 rgb=FF000000; theme=text1
#> 31           C5 rgb=FF000000; theme=text1
#> 32           D5 rgb=FF000000; theme=text1
#> 33           E5 rgb=FF000000; theme=text1
#> 34           F5 rgb=FF000000; theme=text1
#> 35           G5 rgb=FF000000; theme=text1
#> 36           A6 rgb=FF000000; theme=text1
#> 37           B6 rgb=FF000000; theme=text1
#> 38           C6 rgb=FF000000; theme=text1
#> 39           D6 rgb=FF000000; theme=text1
#> 40           E6 rgb=FF000000; theme=text1
#> 41           F6 rgb=FF000000; theme=text1
#> 42           G6 rgb=FF000000; theme=text1
#> 43           A7 rgb=FF000000; theme=text1
#> 44           B7 rgb=FF000000; theme=text1
#> 45           C7 rgb=FF000000; theme=text1
#> 46           D7 rgb=FF000000; theme=text1
#> 47           E7 rgb=FF000000; theme=text1
#> 48           F7 rgb=FF000000; theme=text1
#> 49           G7 rgb=FF000000; theme=text1
#> 50           A8 rgb=FF000000; theme=text1
#> 51           B8 rgb=FF000000; theme=text1
#> 52           C8 rgb=FF000000; theme=text1
#> 53           D8 rgb=FF000000; theme=text1
#> 54           E8 rgb=FF000000; theme=text1
#> 55           F8              rgb=FF00B0F0
#> 56           G8 rgb=FF000000; theme=text1
#> 57           A9 rgb=FF000000; theme=text1
#> 58           B9 rgb=FF000000; theme=text1
#> 59           C9 rgb=FF000000; theme=text1
#> 60           D9 rgb=FF000000; theme=text1
#> 61           E9 rgb=FF000000; theme=text1
#> 62           F9 rgb=FF000000; theme=text1
#> 63           G9 rgb=FF000000; theme=text1
#> 64          A10 rgb=FF000000; theme=text1
#> 65          B10 rgb=FF000000; theme=text1
#> 66          C10 rgb=FF000000; theme=text1
#> 67          D10 rgb=FF000000; theme=text1
#> 68          E10 rgb=FF000000; theme=text1
#> 69          F10 rgb=FF000000; theme=text1
#> 70          G10 rgb=FF000000; theme=text1
#> 71          A11 rgb=FF000000; theme=text1
#> 72          B11 rgb=FF000000; theme=text1
#> 73          C11 rgb=FF000000; theme=text1
#> 74          D11 rgb=FF000000; theme=text1
#> 75          E11 rgb=FF000000; theme=text1
#> 76          F11 rgb=FF000000; theme=text1
#> 77          G11 rgb=FF000000; theme=text1
```

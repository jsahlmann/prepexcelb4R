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
#> Cells with explicit font color: 78
#>    Cell_Address                Font_Color
#> 1            A1 rgb=FF000000; theme=text1
#> 2            B1 rgb=FF000000; theme=text1
#> 3            C1 rgb=FF000000; theme=text1
#> 4            D1 rgb=FF000000; theme=text1
#> 5            E1 rgb=FF000000; theme=text1
#> 6            F1 rgb=FF000000; theme=text1
#> 7            G1 rgb=FF000000; theme=text1
#> 8            H1 rgb=FF000000; theme=text1
#> 9            A2 rgb=FF000000; theme=text1
#> 10           B2 rgb=FF000000; theme=text1
#> 11           C2 rgb=FF000000; theme=text1
#> 12           D2 rgb=FF000000; theme=text1
#> 13           E2 rgb=FF000000; theme=text1
#> 14           F2 rgb=FF000000; theme=text1
#> 15           G2 rgb=FF000000; theme=text1
#> 16           A3 rgb=FF000000; theme=text1
#> 17           B3 rgb=FF000000; theme=text1
#> 18           C3 rgb=FF000000; theme=text1
#> 19           D3 rgb=FF000000; theme=text1
#> 20           E3 rgb=FF000000; theme=text1
#> 21           F3 rgb=FF000000; theme=text1
#> 22           G3 rgb=FF000000; theme=text1
#> 23           A4 rgb=FF000000; theme=text1
#> 24           B4 rgb=FF000000; theme=text1
#> 25           C4              rgb=FFFF0000
#> 26           D4 rgb=FF000000; theme=text1
#> 27           E4 rgb=FF000000; theme=text1
#> 28           F4 rgb=FF000000; theme=text1
#> 29           G4 rgb=FF000000; theme=text1
#> 30           A5 rgb=FF000000; theme=text1
#> 31           B5 rgb=FF000000; theme=text1
#> 32           C5 rgb=FF000000; theme=text1
#> 33           D5 rgb=FF000000; theme=text1
#> 34           E5 rgb=FF000000; theme=text1
#> 35           F5 rgb=FF000000; theme=text1
#> 36           G5 rgb=FF000000; theme=text1
#> 37           A6 rgb=FF000000; theme=text1
#> 38           B6 rgb=FF000000; theme=text1
#> 39           C6 rgb=FF000000; theme=text1
#> 40           D6 rgb=FF000000; theme=text1
#> 41           E6 rgb=FF000000; theme=text1
#> 42           F6 rgb=FF000000; theme=text1
#> 43           G6 rgb=FF000000; theme=text1
#> 44           A7 rgb=FF000000; theme=text1
#> 45           B7 rgb=FF000000; theme=text1
#> 46           C7 rgb=FF000000; theme=text1
#> 47           D7 rgb=FF000000; theme=text1
#> 48           E7 rgb=FF000000; theme=text1
#> 49           F7 rgb=FF000000; theme=text1
#> 50           G7 rgb=FF000000; theme=text1
#> 51           A8 rgb=FF000000; theme=text1
#> 52           B8 rgb=FF000000; theme=text1
#> 53           C8 rgb=FF000000; theme=text1
#> 54           D8 rgb=FF000000; theme=text1
#> 55           E8 rgb=FF000000; theme=text1
#> 56           F8              rgb=FF00B0F0
#> 57           G8 rgb=FF000000; theme=text1
#> 58           A9 rgb=FF000000; theme=text1
#> 59           B9 rgb=FF000000; theme=text1
#> 60           C9 rgb=FF000000; theme=text1
#> 61           D9 rgb=FF000000; theme=text1
#> 62           E9 rgb=FF000000; theme=text1
#> 63           F9 rgb=FF000000; theme=text1
#> 64           G9 rgb=FF000000; theme=text1
#> 65          A10 rgb=FF000000; theme=text1
#> 66          B10 rgb=FF000000; theme=text1
#> 67          C10 rgb=FF000000; theme=text1
#> 68          D10 rgb=FF000000; theme=text1
#> 69          E10 rgb=FF000000; theme=text1
#> 70          F10 rgb=FF000000; theme=text1
#> 71          G10 rgb=FF000000; theme=text1
#> 72          A11 rgb=FF000000; theme=text1
#> 73          B11 rgb=FF000000; theme=text1
#> 74          C11 rgb=FF000000; theme=text1
#> 75          D11 rgb=FF000000; theme=text1
#> 76          E11 rgb=FF000000; theme=text1
#> 77          F11 rgb=FF000000; theme=text1
#> 78          G11 rgb=FF000000; theme=text1
```

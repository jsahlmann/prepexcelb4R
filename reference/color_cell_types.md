# Color worksheet cells by their Excel data type

The first occupied row is treated as the header. Formulas use the type
of their saved result, or a separate fill when there is no saved result.

## Usage

``` r
color_cell_types(file, sheet = 1)
```

## Arguments

- file:

  Path to an .xlsx workbook.

- sheet:

  One worksheet name or one-based worksheet position.

## Value

Invisibly, the absolute path of the new workbook. Repeated calls for the
same file replace its \_colored copy.

## Details

|                                |                                   |
|--------------------------------|-----------------------------------|
| **Cell content**               | **Appearance**                    |
| Header                         | Aa Dark navy with bold white text |
| Text                           | Aa Pale amber                     |
| Number                         | Aa Light blue                     |
| Excel date or date-time        | Aa Lavender                       |
| Logical (TRUE or FALSE)        | Aa Mint                           |
| Excel error                    | Aa Coral                          |
| Formula without a saved result | Aa Light gray                     |

## Examples

``` r
file <- system.file("extdata", "import_beispiel.xlsx",
                    package = "prepexcelb4R")
tmp <- file.path(tempdir(), "import_beispiel.xlsx")
file.copy(file, tmp)
#> [1] TRUE
color_cell_types(tmp, "Tabelle1")
```

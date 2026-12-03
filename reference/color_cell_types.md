# Color worksheet cells by their Excel data type

The first occupied row is treated as the header. Formulas use the type
of their saved result, or a separate fill when there is no saved result.

## Usage

``` r
color_cell_types(file, sheet = 1)
```

## Arguments

- file:

  Path to an .xlsx or .xlsm workbook.

- sheet:

  One worksheet name or one-based worksheet position.

## Value

Invisibly, the absolute path of the new workbook. Repeated calls for the
same file replace its \_colored copy.

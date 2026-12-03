# Worksheet: Reading an Excel Table

## Introduction

This worksheet shows the preparations that are necessary to read an
Excel table into R without great effort.

An Excel table here refers to the rectangular structure on a worksheet.
An Excel file can have several worksheets (or tabs). These can be
addressed separately.

The formatting of the Excel table should be considered before data
entry. Some things can be fixed during import, but not everything.

It is always a good idea to fill an Excel table with dummy data and then
import it, to see whether the data entry works easily.

## Prerequisites

### Software

R and RStudio are installed. Instructions can be found on the internet
and are not repeated here.

The version numbers change regularly.

Further information can be found at

- [R](https://www.r-project.org)
- [RStudio](https://rstudio.com)

### Packages

The R package **readxl** can be used to import Excel files.

It is the package used by the RStudio import wizard.

It is used in the following text and must be installed.

Installation with the command ‘install.packages(“readxl”)’. The command
is executed in the console (subwindow at the bottom left in the default
setting of RStudio). It is only necessary once for the current R
version.

The command ‘library’ prepares the installed package for use. It loads
the package. It must be repeated for every new session (program start).

``` r

# install.packages("readxl")

library(readxl)
```

## Workflow

### Preparing the Excel file

The original file looks as follows:

![Original file](img/excel_01.png)

Original file

#### Checking the assumptions

- The Excel table has the column headers/variable names in the first row
  and only in one row.
- There are no merged cells.
- Colors and other formatting do not carry any information.
- Within a cell there are no hard-coded line breaks ( + ).
- At the bottom end of the table there are no summary functions or text
  rows with additional information that are independent of the raw data.

If these assumptions are not met, this can lead to a faulty import or to
the import being aborted.

An abort is less problematic than an unnoticed faulty import.

#### Adjusting the variable names / column headers

The variable names should be adjusted so that they contain no spaces or
special characters and are so short that they can be written and read as
variable names in the R program without unnecessary effort.

For this purpose, an empty row is inserted after the first row.

![Empty row inserted](img/excel_02.png)

Empty row inserted

  

Meaningful variable names that identify the column in the programs are
entered in this row.

![Table with new variable names](img/excel_03.png)

Table with new variable names

  

The first two rows can be copied into a new worksheet and transposed.
This gives you a mapping table that assigns the original column label to
each variable name.

![Mapping table](img/excel_04.png)

Mapping table

  

In the data table, the first row is deleted, and the column headers are
consistent.

![Table ready for import](img/excel_05a.png)

Table ready for import

#### Plausibility check of the columns

It is advisable to do a first plausibility check in Excel itself, since
many errors during import can be prevented by correct data.

The easiest way is to first apply a filter to all columns and look at
the filter result.

For categorical variables such as the patient identifier USUBJID, you
see a uniform structure when scrolling.

![Excel table with filter](img/excel_06.png)

Excel table with filter

  

For categorical variables with a defined set of values, you see
deviations from this set of values. The deviations can be found in a
separate file **import_beispiel_errors.xlsx** and not in the file we
imported.

![Typo in category](img/excel_07.png)

Typo in category

  

Typos such as O (letter O) instead of 0 (digit 0) can be detected.

![Typo in category](img/excel_08.png)

Typo in category

  

Input errors in date fields in particular are sometimes hard to find.
Filtering can make this easier in advance.

![Typo in date field](img/excel_09.png)

Typo in date field

  

Then you can display these rows specifically and correct the error.

It is worth considering whether to document these corrections in order
to be able to provide evidence of them later if necessary (keywords:
audit trail and reproducibility).

### Import

The import is performed with the function ‘read_excel’ from the package
‘readxl’.

- path: file path and name
- col_types: targeted assignment of variable types if the automatic
  detection does not recognize them correctly. You can also omit this
  option on a trial basis.

#### Import with automatic detection

``` r

ds <- read_excel(path = data_file("import_beispiel.xlsx"))

str(ds)
```

    ## tibble [10 × 7] (S3: tbl_df/tbl/data.frame)
    ##  $ USUBJID: chr [1:10] "ID001" "ID002" "ID003" "ID004" ...
    ##  $ ICFDTC : POSIXct[1:10], format: "2022-03-01" "2022-03-02" "2022-03-03" "2022-03-04" ...
    ##  $ ACTTRT : chr [1:10] "Treatment A" "Treatment B" "Treatment A" "Treatment B" ...
    ##  $ HEIGHT : num [1:10] 170 172 174 162 169 170 172 174 162 169
    ##  $ WEIGHT : num [1:10] 65 67 69 57 64 65 67 69 57 64
    ##  $ STDTC  : chr [1:10] "01:00" "02:00" "03:00" "04:00" ...
    ##  $ SCORE  : num [1:10] 1 2 2 3 0 0 1 2 3 2

#### Import with type assignment

The score is read as text and converted after the import.

``` r

ds <- read_excel(path = data_file("import_beispiel.xlsx"), 
    col_types = c("text", "date", "text", 
        "numeric", "numeric", "text", "text"))

str(ds)
```

    ## tibble [10 × 7] (S3: tbl_df/tbl/data.frame)
    ##  $ USUBJID: chr [1:10] "ID001" "ID002" "ID003" "ID004" ...
    ##  $ ICFDTC : POSIXct[1:10], format: "2022-03-01" "2022-03-02" "2022-03-03" "2022-03-04" ...
    ##  $ ACTTRT : chr [1:10] "Treatment A" "Treatment B" "Treatment A" "Treatment B" ...
    ##  $ HEIGHT : num [1:10] 170 172 174 162 169 170 172 174 162 169
    ##  $ WEIGHT : num [1:10] 65 67 69 57 64 65 67 69 57 64
    ##  $ STDTC  : chr [1:10] "01:00" "02:00" "03:00" "04:00" ...
    ##  $ SCORE  : chr [1:10] "1" "2" "2" "3" ...

This can be useful if you want to prevent the score from being treated
as a number and evaluated numerically. It may be the coding of an item
that still has to be converted into text.

#### Import result

The variable ds contains the imported data.

``` r

ds
```

    ## # A tibble: 10 × 7
    ##    USUBJID ICFDTC              ACTTRT      HEIGHT WEIGHT STDTC SCORE
    ##    <chr>   <dttm>              <chr>        <dbl>  <dbl> <chr> <chr>
    ##  1 ID001   2022-03-01 00:00:00 Treatment A    170     65 01:00 1    
    ##  2 ID002   2022-03-02 00:00:00 Treatment B    172     67 02:00 2    
    ##  3 ID003   2022-03-03 00:00:00 Treatment A    174     69 03:00 2    
    ##  4 ID004   2022-03-04 00:00:00 Treatment B    162     57 04:00 3    
    ##  5 ID005   2022-03-05 00:00:00 Treatment A    169     64 05:00 0    
    ##  6 ID006   2022-03-06 00:00:00 Treatment B    170     65 06:00 0    
    ##  7 ID007   2022-03-07 00:00:00 Treatment A    172     67 07:00 1    
    ##  8 ID008   2022-03-08 00:00:00 Treatment B    174     69 08:00 2    
    ##  9 ID009   2022-03-09 00:00:00 Treatment A    162     57 09:00 3    
    ## 10 ID010   2022-03-10 00:00:00 Treatment B    169     64 10:00 2

Reading the time as text is debatable. This depends on the original data
type in the Excel table. If the cell is formatted as a date there, the
import result can be different. The date value is set to the reference
date. The hours are retained and can be processed further.

The package **lubridate** enables the use of many special text and date
formats and provides the necessary functions for this.

Here the text is converted into a time/period object so that you can
calculate with it.

``` r

# install.packages("lubridate")

library(lubridate)
```

    ## 
    ## Attaching package: 'lubridate'

    ## The following objects are masked from 'package:base':
    ## 
    ##     date, intersect, setdiff, union

``` r

head(ds$STDTC)
```

    ## [1] "01:00" "02:00" "03:00" "04:00" "05:00" "06:00"

``` r

class(ds$STDTC)
```

    ## [1] "character"

``` r

head(lubridate::hm(ds$STDTC))
```

    ## [1] "1H 0M 0S" "2H 0M 0S" "3H 0M 0S" "4H 0M 0S" "5H 0M 0S" "6H 0M 0S"

``` r

class(lubridate::hm(ds$STDTC))
```

    ## [1] "Period"
    ## attr(,"package")
    ## [1] "lubridate"

``` r

lubridate::hm(ds$STDTC[1]) + lubridate::hm(ds$STDTC[2]) 
```

    ## [1] "3H 0M 0S"

### The check functions

#### Checking variable names for validity

##### Duplicate variable names

Check for duplicate variable names

``` r

check <- check_variable_names(data_file("import_beispiel_doppelte_spalte.xlsx"), "Tabelle1")
```

    ## Invalid variable names: 0

    ## Duplicate variable names: 1

``` r

check
```

    ##   Position    Name Invalid Duplicate Occurrences
    ## 1        1 USUBJID   FALSE     FALSE           1
    ## 2        2  ICFDTC   FALSE     FALSE           1
    ## 3        3  ACTTRT   FALSE     FALSE           1
    ## 4        4  HEIGHT   FALSE     FALSE           1
    ## 5        5  WEIGHT   FALSE     FALSE           1
    ## 6        6   STDTC   FALSE      TRUE           2
    ## 7        7   SCORE   FALSE     FALSE           1
    ## 8        8   STDTC   FALSE      TRUE           2

``` r

check %>%
 filter(Duplicate)
```

    ##   Position  Name Invalid Duplicate Occurrences
    ## 1        6 STDTC   FALSE      TRUE           2
    ## 2        8 STDTC   FALSE      TRUE           2

##### Invalid variable names

Check for invalid variable names

``` r

check <- check_variable_names(data_file("import_beispiel_header_ungueltig.xlsx"), "Tabelle1")
```

    ## Invalid variable names: 2

    ## Duplicate variable names: 0

``` r

check
```

    ##   Position    Name Invalid Duplicate Occurrences
    ## 1        1 USUBJID   FALSE     FALSE           1
    ## 2        2 ICF DTC    TRUE     FALSE           1
    ## 3        3  ACTTRT   FALSE     FALSE           1
    ## 4        4  HEIGHT   FALSE     FALSE           1
    ## 5        5  WEIGHT   FALSE     FALSE           1
    ## 6        6   STDTC   FALSE     FALSE           1
    ## 7        7   SCORE   FALSE     FALSE           1
    ## 8        8  STDTC!    TRUE     FALSE           1

``` r

check %>%
 filter(Invalid)
```

    ##   Position    Name Invalid Duplicate Occurrences
    ## 1        2 ICF DTC    TRUE     FALSE           1
    ## 2        8  STDTC!    TRUE     FALSE           1

#### Detecting merged cells

``` r

check <- check_merged_cells(data_file("import_beispiel_zellen_verbunden.xlsx"), "Tabelle1", 1)
```

    ## Merged cell ranges: 1

    ## Merges in the variable row: 0

``` r

check
```

    ##                 Cell_Range Row_From Row_To Variable_Row_Affected
    ## 1 <mergeCell ref="D4:E4"/>        4      4                 FALSE

``` r

check <- check_merged_cells(data_file("import_beispiel_zellen_verbunden_zeile_1.xlsx"), "Tabelle1", 1)
```

    ## Merged cell ranges: 2

    ## Merges in the variable row: 1

``` r

check
```

    ##                 Cell_Range Row_From Row_To Variable_Row_Affected
    ## 1 <mergeCell ref="D4:E4"/>        4      4                 FALSE
    ## 2 <mergeCell ref="E1:F1"/>        1      1                  TRUE

#### Data types per column

``` r

check <- check_data_types(
  data_file("import_beispiel_errors.xlsx"),
  "Tabelle1",
  variable_row = 1,
  data_start_row = 2
)
```

    ## Variables with more than one data type: 2

``` r

check
```

    ##   Variable Count_Logical Count_Numeric Count_Date Count_Text Count_Other Multiple_Types
    ## 1  USUBJID             0             0          0         10           0          FALSE
    ## 2   ICFDTC             0             0          9          1           0           TRUE
    ## 3   ACTTRT             0             0          0         10           0          FALSE
    ## 4   HEIGHT             0            10          0          0           0          FALSE
    ## 5   WEIGHT             0            10          0          0           0          FALSE
    ## 6    STDTC             0             0          0         10           0          FALSE
    ## 7    SCORE             0             9          0          1           0           TRUE

``` r

check %>%
 filter(Multiple_Types)
```

    ##   Variable Count_Logical Count_Numeric Count_Date Count_Text Count_Other Multiple_Types
    ## 1   ICFDTC             0             0          9          1           0           TRUE
    ## 2    SCORE             0             9          0          1           0           TRUE

#### Comments in cells

``` r

check <- check_comments(data_file("import_beispiel_kommentar.xlsx"), "Tabelle1")
```

    ## Comments in the sheet: 1

``` r

check
```

    ##   Cell_Address            Author                       Comment
    ## 1           D6 Dr. Jörg Sahlmann Beispielkommentar in Zelle D6

#### Background colors in cells

Foreground and background color refer to two-color patterns.

If the background is filled with a solid color, this color is stored in
the foreground color.

``` r

check <- check_background_colors(data_file("import_beispiel_farbig.xlsx"), "Tabelle1")
```

    ## Cells with deviating background fill: 2

``` r

check
```

    ##   Cell_Address                                              Fill_Description Foreground_Color         Background_Color
    ## 1           F5 solid; fgColor rgb=FFFF0000; bgColor rgb=FFFFFFFF; indexed=65     rgb=FFFF0000 rgb=FFFFFFFF; indexed=65
    ## 2           C7 solid; fgColor rgb=FFFFFF00; bgColor rgb=FFFFFFFF; indexed=65     rgb=FFFFFF00 rgb=FFFFFFFF; indexed=65

#### Font colors in cells

The function returns the cells whose font does not correspond to the
standard color.

``` r

check <- check_font_colors(data_file("import_beispiel_schriftfarbe.xlsx"), "Tabelle1")
```

    ## Cells with explicit font color: 78

``` r

check %>%
 filter(stringr::str_detect(string = Font_Color, 
                            pattern = "FF000000",
                            negate = TRUE))
```

    ##   Cell_Address   Font_Color
    ## 1           C4 rgb=FFFF0000
    ## 2           F8 rgb=FF00B0F0

``` r

check %>%
 count(Font_Color)
```

    ##                  Font_Color  n
    ## 1 rgb=FF000000; theme=text1 76
    ## 2              rgb=FF00B0F0  1
    ## 3              rgb=FFFF0000  1

#### Excel error values

``` r

check <- check_excel_errors(data_file("import_beispiel_excel_fehler.xlsx"), "Tabelle1")
```

    ## Excel error values found: 1

``` r

check
```

    ##   Cell_Address Error_Value
    ## 1           D6     #DIV/0!

#### Number or date columns as text

``` r

check <- check_numbers_dates_as_text(
  data_file("import_beispiel_zahlen_als_text.xlsx"),
  "Tabelle1",
  variable_row = 1,
  data_start_row = 2
)
```

    ## Columns with numbers or dates as text: 1

``` r

check
```

    ##   Variable Count_Numbers_As_Text Count_Dates_As_Text Suspicion                               Examples
    ## 1  USUBJID                     0                   0     FALSE                                       
    ## 2   ICFDTC                     0                   0     FALSE                                       
    ## 3   ACTTRT                     0                   0     FALSE                                       
    ## 4   HEIGHT                     0                   0     FALSE                                       
    ## 5   WEIGHT                     0                   0     FALSE                                       
    ## 6    STDTC                     0                   0     FALSE                                       
    ## 7    SCORE                     0                   0     FALSE                                       
    ## 8   SCOREC                    10                   0      TRUE H2 = 1; H3 = 2; H4 = 2; H5 = 3; H6 = 0

``` r

check %>%
 filter(Suspicion)
```

    ##   Variable Count_Numbers_As_Text Count_Dates_As_Text Suspicion                               Examples
    ## 1   SCOREC                    10                   0      TRUE H2 = 1; H3 = 2; H4 = 2; H5 = 3; H6 = 0

### Leading zeros in cells

``` r

check <- check_leading_zeros(
  data_file("import_beispiel_fuehrende_nullen.xlsx"),
  "Tabelle1",
  variable_row = 1
)
```

    ## Columns with leading zeros or corresponding number format: 1

``` r

check
```

    ##   Variable Count_Text_Values_With_Leading_Zeros Count_Numbers_With_Display_Zeros Suspicion
    ## 1  USUBJID                                    0                                0     FALSE
    ## 2   ICFDTC                                    0                                0     FALSE
    ## 3   ACTTRT                                    0                                0     FALSE
    ## 4   HEIGHT                                    0                                0     FALSE
    ## 5   WEIGHT                                    0                               10      TRUE
    ## 6    STDTC                                    0                                0     FALSE
    ## 7    SCORE                                    0                                0     FALSE
    ##                                                                                                                                Examples
    ## 1                                                                                                                                      
    ## 2                                                                                                                                      
    ## 3                                                                                                                                      
    ## 4                                                                                                                                      
    ## 5 E2 = 65 (Format 00000.00); E3 = 67 (Format 00000.00); E4 = 69 (Format 00000.00); E5 = 57 (Format 00000.00); E6 = 64 (Format 00000.00)
    ## 6                                                                                                                                      
    ## 7

``` r

check %>%
 filter(Suspicion)
```

    ##   Variable Count_Text_Values_With_Leading_Zeros Count_Numbers_With_Display_Zeros Suspicion
    ## 1   WEIGHT                                    0                               10      TRUE
    ##                                                                                                                                Examples
    ## 1 E2 = 65 (Format 00000.00); E3 = 67 (Format 00000.00); E4 = 69 (Format 00000.00); E5 = 57 (Format 00000.00); E6 = 64 (Format 00000.00)

#### Empty columns and empty rows

##### Empty rows

``` r

leere_zeilen <- check_empty_rows(
  data_file("import_beispiel_leerzeile.xlsx"),
  "Tabelle1",
  variable_row = 1
)
```

    ## Empty rows in the data area: 1

``` r

leere_zeilen
```

    ##   Excel_Row
    ## 1        10

``` r

leere_zeilen <- check_empty_rows(
  data_file("import_beispiel_leerzeilen.xlsx"),
  "Tabelle1",
  variable_row = 1
)
```

    ## Empty rows in the data area: 2

``` r

leere_zeilen
```

    ##   Excel_Row
    ## 1         8
    ## 2        11

##### Empty columns

``` r

leere_spalten <- check_empty_columns(
  data_file("import_beispiel_leerspalte.xlsx"),
  "Tabelle1",
  variable_row = 1
)
```

    ## Completely empty columns in the data area: 1

``` r

leere_spalten
```

    ##   Column_Number Variable
    ## 1             5 Column_5

``` r

leere_spalten <- check_empty_columns(
  data_file("import_beispiel_leerspalten.xlsx"),
  "Tabelle1",
  variable_row = 1
)
```

    ## Completely empty columns in the data area: 2

``` r

leere_spalten
```

    ##   Column_Number Variable
    ## 1             5 Column_5
    ## 2             7 Column_7

``` r

leere_spalten <- check_empty_columns(
  data_file("import_beispiel_leerspalte_mit_ueberschrift.xlsx"),
  "Tabelle1",
  variable_row = 1
)
```

    ## Completely empty columns in the data area: 0

``` r

leere_spalten
```

    ## [1] Column_Number Variable     
    ## <0 rows> (or 0-length row.names)

#### Spaces and line breaks

##### Spaces

``` r

check <- check_whitespace(
  data_file("import_beispiel_leerzeichen_2.xlsx"),
  "Tabelle1",
  variable_row = 1
)
```

    ## Cells with conspicuous whitespace: 2

``` r

check
```

    ##   Cell_Address Variable    Cell_Content                         Issue
    ## 1           C2       19   Treatment A   Leading space; Trailing space
    ## 2          A10       17         ID009                  Trailing space

##### Line breaks within the cell

``` r

check <- check_line_breaks(
  data_file("import_beispiel_leerzeichen_2.xlsx"),
  "Tabelle1",
  variable_row = 1
)
```

    ## Cells with line breaks: 1

``` r

check
```

    ##   Cell_Address Variable        Cell_Content Line_Break
    ## 1           C8       19 Treatment <CR><LF>A       CRLF

### Error possibilities not yet checked

- Formulas: determine which cells contain formulas. During import, only
  the stored formula result may be available; moreover, it can be
  outdated if Excel has not recalculated the formula.
- Hidden content: check whether relevant sheets, rows, or columns are
  hidden. They can still be read in during import.
- Content outside the expected table area: individual values, comments,
  or formatting far to the right or below can enlarge the detected data
  area.
- Spaces and invisible characters: leading or trailing spaces,
  non-breaking spaces, and line breaks in names or values make
  comparisons and merges difficult.
- Inconsistent date and number formats: for example, different decimal
  and thousands separators or date values that are read differently
  depending on the locale.
- Formats that only change values visually: for example, custom number
  formats that display leading zeros or scale values although the stored
  cell value is different.

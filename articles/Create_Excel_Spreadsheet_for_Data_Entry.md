# Create an Excel data-entry workbook from a codebook

[`make_entry_workbook()`](https://jsahlmann.github.io/prepexcelb4R/reference/make_entry_workbook.md)
turns a data frame describing your variables into an Excel workbook. In
this example, one row of the finished workbook represents one
participant visit. The same participant can return for several visits.

## Describe the variables

Give each variable a unique name. The order of the codebook rows
determines the column order on the **Data** sheet. Use
`check.names = FALSE` to preserve the space in `cell type`.

``` r

visit_window <- "2026-01-01 to 2026-12-31"
codebook <- data.frame(
  variablename = c("participant_id", "visit_number", "gender", "visit_date",
                   "discharge_date"),
  `cell type`  = c("id", "integer", "category", "date", "date"),
  coding       = c("", "", "1=female; 2=male", "", ""),
  range        = c("5", "1 to 12", "", visit_window, visit_window),
  required     = c(TRUE, TRUE, FALSE, TRUE, FALSE),
  check.names  = FALSE
)
```

Use `coding` for dropdown fields and `range` for bounds or character
counts. Leave unused cells blank. Both ends of a range are included. The
optional `required` column accepts `TRUE/FALSE`, `yes/no`, or `1/0`. A
blank or omitted flag makes the field optional.

| Cell type | Example specification | Entry on the Data sheet |
|----|----|----|
| `id` | `range = "5"` | Exactly five characters, preserving an ID such as `00127`. |
| `text` | `range = "0 to 200"` | Up to 200 characters. For both text and ID fields, a blank range uses Excel’s character limit. |
| `category` | `coding = "1=female; 2=male"` | A dropdown of integer codes. The Codebook sheet gives their labels. |
| `category_text` | `coding = "01=North; 02=South"` | A dropdown of text codes that retains leading zeros. |
| `integer` | `range = "1 to 12"` | Whole numbers within the specified bounds. |
| `decimal` | `range = "0.1 to 350"` | Numeric values within the specified bounds. |
| `date` | `range = "2026-01-01 to 2026-12-31"` | Excel dates displayed as `DD.MM.YYYY`. |
| `time` | `range = "08:00 to 18:00"` | A 24-hour time displayed as `HH:MM:SS`. A blank range allows the full day. |
| `datetime` | `range = "2026-01-01 08:00 to 2026-01-02 18:00"` | A date and time displayed as `DD.MM.YYYY HH:MM:SS`. |

Supply both bounds for integer, decimal, date, and datetime fields.
Write dates in the codebook as `YYYY-MM-DD`. The Excel display format
applies after Excel recognizes the entered date.

## Create the workbook

``` r

file <- tempfile(fileext = ".xlsx")
make_entry_workbook(
  codebook   = codebook,
  file       = file,
  n_entries  = 100L,
  key        = c("participant_id", "visit_number"),
  date_order = list(c("visit_date", "discharge_date"))
)
stopifnot(file.exists(file))
```

The example writes to a temporary file. To keep the workbook, supply a
path such as `"study_visits.xlsx"`. The function returns the path
invisibly. By default it prepares 1,000 entry rows and protects an
existing output file from replacement. Set `overwrite = TRUE` to replace
it.

## Enter and review a visit

Open **Data** and enter `00127` and visit number `1`. The ID retains its
leading zeros. The empty required visit date is highlighted once the row
has an entry. Select a gender code from the dropdown and consult
**Codebook** for its meaning. To change the allowed codes, edit the
source codebook and generate a fresh template.

Two optional checks highlight entries for review:

- **Duplicate visits.** The example’s `key` flags a repeated combination
  of participant and visit once both fields are filled. Visit `2` for
  participant `00127` is a distinct record.
- **Date order.** Each `date_order` pair lists the earlier field first.
  If discharge precedes the visit, the discharge cell is highlighted.
  Equal dates are allowed. Each pair must contain two dates or two
  datetimes.

Unused rows stay unmarked. Review highlighted cells before using the
data.

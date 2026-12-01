#' Extract codings in long format and convert variables to factors
#'
#' Reads a codebook in long format from an Excel file: the first row
#' contains the variable names, the following rows contain the code
#' and the label separated by a separator (default "->"), for example
#' "1 -> female". The number of rows can differ between variables.
#' Variables of the data frame with a coding are converted to factors.
#' The coded variables are moved to the front of the data frame, each
#' followed by its factor column with the suffix "_fct".
#'
#' Code and label are trimmed on both sides to remove leading and
#' trailing white spaces. Entries without the separator are ignored.
#' The separator is interpreted literally, not as a regular
#' expression. Codes that occur more than once for the same variable
#' lead to an error, because they would produce invalid factors.
#'
#' @param data Data frame with the variables to be converted.
#' @param file Path to the Excel file with the codebook.
#' @param sheet Sheet name or sheet number of the codebook.
#' @param separator Character string that separates the code and the
#'   label in an entry.
#'
#' @return A data frame in which the coded variables are converted to
#'   factors. The coded variables are moved to the front of the data
#'   frame, each followed by its factor column with the suffix `_fct`.
#'   Variables without a coding remain unchanged.
#'
#' @examples
#' codebook <- system.file("extdata", "codes_without_data_long.xlsx",
#'                         package = "prepexcelb4R")
#' data <- data.frame(
#'   Id = c("ID_001", "ID_002"),
#'   Gender = c("1", "2"),
#'   Age = c(32, 23),
#'   Side = c("1", "2"),
#'   Surditas = c("1", "2")
#' )
#' extract_codings_long(data, codebook, "Tabelle1")
#' @importFrom rlang .data
#' @export
extract_codings_long <- function(data, file, sheet = 1, separator = "->") {
 if (length(separator) != 1 ||
     is.na(separator) ||
     !nzchar(separator)) {
  stop("'separator' must be a non-empty character string.")
 }

 # Read the codebook as text so that codes and labels are preserved.
 cb <- readxl::read_excel(
  file,
  sheet = sheet,
  col_names = FALSE,
  col_types = "text",
  .name_repair = "minimal"
 )

 # Variable names from row 1.
 variablen <- unlist(cb[1, ], use.names = FALSE) |>
  as.character()

 # Substitute name for columns without a header entry.
 fehlt <- is.na(variablen) | !nzchar(trimws(variablen))
 variablen[fehlt] <- paste0("Column_", which(fehlt))

 # Codings from row 2 on into long format and split them.
 kodierungen <- cb[-1, ] |>
  rlang::set_names(variablen) |>
  tidyr::pivot_longer(
   cols = dplyr::everything(),
   names_to = "variable",
   values_to = "eintrag"
  ) |>
  dplyr::filter(
   !is.na(.data$eintrag),
   stringr::str_detect(.data$eintrag, stringr::fixed(separator))
  ) |>
  dplyr::mutate(
   code = stringr::str_trim(
    stringr::str_split_fixed(.data$eintrag, stringr::fixed(separator), 2)[, 1]
   ),
   label = stringr::str_trim(
    stringr::str_split_fixed(.data$eintrag, stringr::fixed(separator), 2)[, 2]
   )
  )

 # Duplicated codes within a variable would produce invalid factors.
 if (anyDuplicated(paste(kodierungen$variable, kodierungen$code)) > 0) {
  stop("Duplicated codes within a variable in the codebook.")
 }

 # Codes and labels per variable in table order.
 definitionen <- kodierungen |>
  dplyr::group_by(.data$variable) |>
  dplyr::summarise(
   codes = list(.data$code),
   labels = list(.data$label),
   .groups = "drop"
  )

 # Variables of the data frame for which codings exist.
 code_vars <- intersect(definitionen$variable, names(data))

 # Without coded variables the data frame remains unchanged.
 if (length(code_vars) == 0) {
  return(data)
 }

 data |>
  dplyr::mutate(
   dplyr::across(
    dplyr::all_of(code_vars),
    ~ {
     i <- match(dplyr::cur_column(), definitionen$variable)

     factor(
      as.character(.x),
      levels = definitionen$codes[[i]],
      labels = definitionen$labels[[i]]
     )
    },
    .names = "{.col}_fct"
   )
  ) |>
  dplyr::select(
   !!!rlang::syms(as.vector(rbind(
    code_vars,
    paste0(code_vars, "_fct")
   ))),
   dplyr::everything()
  )
}

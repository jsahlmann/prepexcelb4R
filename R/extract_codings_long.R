extract_codings_long <- function(dat1, path1 = "data/codebook.xlsx") {
 # Codebook als Text einlesen, damit Codes und Labels erhalten bleiben
 cb <- read_excel(path1,
                  sheet = "Codierung",
                  col_names = FALSE,
                  col_types = "text"
 )

 # Variablennamen aus Zeile 1
 variablen <- cb %>%
  slice(1) %>%
  unlist(use.names = FALSE) %>%
  as.character()

 # Kodierungen ab Zeile 3 ins lange Format bringen und zerlegen
 kodierungen <- cb %>%
  slice(-(1:2)) %>%
  set_names(variablen) %>%
  pivot_longer(
   cols = everything(),
   names_to = "variable",
   values_to = "eintrag"
  ) %>%
  filter(!is.na(eintrag), str_detect(eintrag, "->")) %>%
  mutate(
   code = str_trim(str_split_fixed(eintrag, "->", 2)[, 1]),
   label = str_trim(str_split_fixed(eintrag, "->", 2)[, 2])
  )

 # Codes und Labels je Variable in ihrer Tabellenreihenfolge sammeln
 definitionen <- kodierungen %>%
  group_by(variable) %>%
  summarise(
   codes = list(code),
   labels = list(label),
   .groups = "drop"
  )

 # Im Datensatz vorhandene Variablen, für die es Kodierungen gibt
 code_vars <- intersect(definitionen$variable, names(dat1))

 dat_neu <- dat1 %>%
  mutate(
   across(
    all_of(code_vars),
    ~ {
     i <- match(cur_column(), definitionen$variable)

     factor(
      as.character(.x),
      levels = definitionen$codes[[i]],
      labels = definitionen$labels[[i]]
     )
    },
    .names = "{.col}_fct"
   )
  ) %>%
  select(
   !!!syms(as.vector(rbind(
    code_vars,
    paste0(code_vars, "_fct")
   ))),
   everything()
  )
 dat_neu
}

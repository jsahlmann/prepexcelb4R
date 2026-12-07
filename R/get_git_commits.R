#' Search all git repos recursively in a specified path and return the history
#'
#' @param startpfad Start path for searching
#' @param startdatum Start date for searching
#'
#' @returns Data frame with the variables "repository", "commit", "autor", "email", "datum", "betreff"
#' @export
#'
get_git_commits <- function(startpfad, startdatum) {
 # Eingaben prüfen
 if (!dir.exists(startpfad)) {
  stop("Der Startpfad existiert nicht: ", startpfad)
 }

 startdatum <- as.Date(startdatum)

 if (is.na(startdatum)) {
  stop("Das Startdatum muss in ein Datum umwandelbar sein, z. B. '2026-01-01'.")
 }

 if (Sys.which("git") == "") {
  stop("Git wurde nicht gefunden oder ist nicht im PATH verfügbar.")
 }

 startpfad <- normalizePath(startpfad, winslash = "/", mustWork = TRUE)

 # Rekursive Suche, wobei interne .git-Verzeichnisse übersprungen werden
 finde_repositories <- function(pfad) {
  warteschlange <- pfad
  besucht <- character()
  repositories <- character()

  while (length(warteschlange) > 0L) {
   aktueller_pfad <- warteschlange[[1L]]
   warteschlange <- warteschlange[-1L]

   aktueller_pfad <- normalizePath(
    aktueller_pfad,
    winslash = "/",
    mustWork = FALSE
   )

   if (aktueller_pfad %in% besucht) {
    next
   }

   besucht <- c(besucht, aktueller_pfad)

   # .git kann ein Verzeichnis oder, z. B. bei Worktrees, eine Datei sein
   if (file.exists(file.path(aktueller_pfad, ".git"))) {
    repositories <- c(repositories, aktueller_pfad)
   }

   eintraege <- list.files(
    aktueller_pfad,
    full.names = TRUE,
    all.files = TRUE,
    no.. = TRUE
   )

   if (length(eintraege) == 0L) {
    next
   }

   informationen <- file.info(eintraege)
   unterverzeichnisse <- eintraege[
    !is.na(informationen$isdir) &
     informationen$isdir &
     basename(eintraege) != ".git"
   ]

   warteschlange <- c(warteschlange, unterverzeichnisse)
  }

  unique(repositories)
 }

 repositories <- finde_repositories(startpfad)

 if (length(repositories) == 0L) {
  warning("Unterhalb des Startpfads wurden keine Git-Repositories gefunden.")
  return(data.frame())
 }

 format_string <- paste(
  "%H",  # vollständiger Commit-Hash
  "%an", # Name des Autors
  "%ae", # E-Mail des Autors
  "%aI", # Autorendatum im ISO-Format
  "%s",  # Betreffzeile
  sep = "%x1f"
 )

 lese_commits <- function(repository) {
  fehlerdatei <- tempfile()
  on.exit(unlink(fehlerdatei), add = TRUE)

  ausgabe <- system2(
   command = "git",
   args = c(
    "-C",
    shQuote(repository),
    "log",
    shQuote(paste0("--since=", format(startdatum), "T00:00:00")),
    "--date=iso-strict",
    shQuote(paste0("--pretty=format:", format_string))
   ),
   stdout = TRUE,
   stderr = fehlerdatei
  )

  status <- attr(ausgabe, "status")

  if (!is.null(status) && status != 0L) {
   fehlermeldung <- readLines(fehlerdatei, warn = FALSE)

   warning(
    "Git-Log konnte für ", repository, " nicht gelesen werden: ",
    paste(fehlermeldung, collapse = " ")
   )

   return(NULL)
  }

  if (length(ausgabe) == 0L) {
   return(NULL)
  }

  teile <- strsplit(ausgabe, "\x1f", fixed = TRUE)

  gueltig <- lengths(teile) == 5L

  if (!all(gueltig)) {
   warning("Einige Commits konnten in ", repository, " nicht ausgewertet werden.")
   teile <- teile[gueltig]
  }

  if (length(teile) == 0L) {
   return(NULL)
  }

  matrix <- do.call(rbind, teile)

  data.frame(
   repository = repository,
   commit      = matrix[, 1L],
   autor       = matrix[, 2L],
   email       = matrix[, 3L],
   datum       = matrix[, 4L],
   betreff     = matrix[, 5L],
   stringsAsFactors = FALSE
  )
 }

 commits <- lapply(repositories, lese_commits)
 commits <- Filter(Negate(is.null), commits)

 if (length(commits) == 0L) {
  return(data.frame(
   repository = character(),
   commit = character(),
   autor = character(),
   email = character(),
   datum = character(),
   betreff = character()
  ))
 }

 ergebnis <- do.call(rbind, commits)
 rownames(ergebnis) <- NULL
 ergebnis
}

 commits <- get_git_commits(
  startpfad = "C:/Users/sahlmann/Documents/beratung/4973_wesseler",
  startdatum = "2026-01-01"
 )
#
# print(commits)

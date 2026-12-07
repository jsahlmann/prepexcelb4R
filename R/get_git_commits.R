#' Search all git repos recursively in a specified path and return the history
#'
#' @param startpfad Start path for searching
#' @param startdatum Start date for searching
#'
#' @return Data frame with the variables "repository", "commit", "autor", "email", "datum", "betreff"
#' @examples
#' if (nzchar(Sys.which("git"))) {
#'  repo <- file.path(tempdir(), "demo_repo")
#'  dir.create(repo)
#'  invisible(system2("git", c("-C", shQuote(repo), "init"),
#'                    stdout = TRUE, stderr = TRUE))
#'  writeLines("demo", file.path(repo, "demo.txt"))
#'  invisible(system2("git", c("-C", shQuote(repo), "add", "demo.txt"),
#'                    stdout = TRUE, stderr = TRUE))
#'  invisible(system2("git", c("-C", shQuote(repo),
#'                    "-c", "user.name=Tester",
#'                    "-c", "user.email=tester@example.com",
#'                    "commit", "-m", shQuote("First commit")),
#'                    stdout = TRUE, stderr = TRUE))
#'  commits <- get_git_commits(repo, "2000-01-01")
#'  commits[, c("autor", "datum", "betreff")]
#'  unlink(repo, recursive = TRUE)
#' }
#' @export
#'
get_git_commits <- function(startpfad, startdatum) {
 # Validate the inputs.
 if (!dir.exists(startpfad)) {
  stop("The start path does not exist: ", startpfad)
 }

 startdatum <- as.Date(startdatum)

 if (is.na(startdatum)) {
  stop("The start date must be convertible to a date, e.g. '2026-01-01'.")
 }

 if (Sys.which("git") == "") {
  stop("Git was not found or is not available in the PATH.")
 }

 startpfad <- normalizePath(startpfad, winslash = "/", mustWork = TRUE)

 # Recursive search, skipping internal .git directories.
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

   # .git can be a directory or, e.g. for worktrees, a file.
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
  warning("No git repositories were found below the start path.")
  return(data.frame(
   repository = character(),
   commit = character(),
   autor = character(),
   email = character(),
   datum = character(),
   betreff = character()
  ))
 }

 format_string <- paste(
  "%H",  # full commit hash
  "%an", # author name
  "%ae", # author email
  "%aI", # author date in ISO format
  "%s",  # subject line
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
    "Git log could not be read for ", repository, ": ",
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
   warning("Some commits could not be parsed in ", repository, ".")
   teile <- teile[gueltig]
  }

  if (length(teile) == 0L) {
   return(NULL)
  }

  mat <- do.call(rbind, teile)

  data.frame(
   repository = repository,
   commit      = mat[, 1L],
   autor       = mat[, 2L],
   email       = mat[, 3L],
   datum       = mat[, 4L],
   betreff     = mat[, 5L],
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

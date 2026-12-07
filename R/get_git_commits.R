#' Search all git repos recursively in a specified path and return the history
#'
#' @param start_path Start path for searching
#' @param start_date Start date for searching
#'
#' @return Data frame with the variables "repository", "commit", "author", "email", "date", "subject"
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
#'  commits[, c("author", "date", "subject")]
#'  unlink(repo, recursive = TRUE)
#' }
#' @export
#'
get_git_commits <- function(start_path, start_date) {
 # Validate the inputs.
 if (!dir.exists(start_path)) {
  stop("The start path does not exist: ", start_path)
 }

 start_date <- as.Date(start_date)

 if (is.na(start_date)) {
  stop("The start date must be convertible to a date, e.g. '2026-01-01'.")
 }

 if (Sys.which("git") == "") {
  stop("Git was not found or is not available in the PATH.")
 }

 start_path <- normalizePath(start_path, winslash = "/", mustWork = TRUE)

 # Recursive search, skipping internal .git directories.
 find_repositories <- function(path) {
  queue <- path
  visited <- character()
  repositories <- character()

  while (length(queue) > 0L) {
   current_path <- queue[[1L]]
   queue <- queue[-1L]

   current_path <- normalizePath(
    current_path,
    winslash = "/",
    mustWork = FALSE
   )

   if (current_path %in% visited) {
    next
   }

   visited <- c(visited, current_path)

   # .git can be a directory or, e.g. for worktrees, a file.
   if (file.exists(file.path(current_path, ".git"))) {
    repositories <- c(repositories, current_path)
   }

   entries <- list.files(
    current_path,
    full.names = TRUE,
    all.files = TRUE,
    no.. = TRUE
   )

   if (length(entries) == 0L) {
    next
   }

   information <- file.info(entries)
   subdirectories <- entries[
    !is.na(information$isdir) &
     information$isdir &
     basename(entries) != ".git"
   ]

   queue <- c(queue, subdirectories)
  }

  unique(repositories)
 }

 repositories <- find_repositories(start_path)

 if (length(repositories) == 0L) {
  warning("No git repositories were found below the start path.")
  return(data.frame(
   repository = character(),
   commit = character(),
   author = character(),
   email = character(),
   date = character(),
   subject = character()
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

 read_commits <- function(repository) {
  error_file <- tempfile()
  on.exit(unlink(error_file), add = TRUE)

  output <- system2(
   command = "git",
   args = c(
    "-C",
    shQuote(repository),
    "log",
    shQuote(paste0("--since=", format(start_date), "T00:00:00")),
    "--date=iso-strict",
    shQuote(paste0("--pretty=format:", format_string))
   ),
   stdout = TRUE,
   stderr = error_file
  )

  status <- attr(output, "status")

  if (!is.null(status) && status != 0L) {
   error_message <- readLines(error_file, warn = FALSE)

   warning(
    "Git log could not be read for ", repository, ": ",
    paste(error_message, collapse = " ")
   )

   return(NULL)
  }

  if (length(output) == 0L) {
   return(NULL)
  }

  parts <- strsplit(output, "\x1f", fixed = TRUE)

  valid <- lengths(parts) == 5L

  if (!all(valid)) {
   warning("Some commits could not be parsed in ", repository, ".")
   parts <- parts[valid]
  }

  if (length(parts) == 0L) {
   return(NULL)
  }

  mat <- do.call(rbind, parts)

  data.frame(
   repository = repository,
   commit     = mat[, 1L],
   author     = mat[, 2L],
   email      = mat[, 3L],
   date       = mat[, 4L],
   subject    = mat[, 5L],
   stringsAsFactors = FALSE
  )
 }

 commits <- lapply(repositories, read_commits)
 commits <- Filter(Negate(is.null), commits)

 if (length(commits) == 0L) {
  return(data.frame(
   repository = character(),
   commit = character(),
   author = character(),
   email = character(),
   date = character(),
   subject = character()
  ))
 }

 result <- do.call(rbind, commits)
 rownames(result) <- NULL
 result
}

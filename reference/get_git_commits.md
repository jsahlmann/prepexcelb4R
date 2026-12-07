# Search all git repos recursively in a specified path and return the history

Search all git repos recursively in a specified path and return the
history

## Usage

``` r
get_git_commits(start_path, start_date)
```

## Arguments

- start_path:

  Start path for searching

- start_date:

  Start date for searching

## Value

Data frame with the variables "repository", "commit", "author", "email",
"date", "subject"

## Examples

``` r
if (nzchar(Sys.which("git"))) {
 repo <- file.path(tempdir(), "demo_repo")
 dir.create(repo)
 invisible(system2("git", c("-C", shQuote(repo), "init"),
                   stdout = TRUE, stderr = TRUE))
 writeLines("demo", file.path(repo, "demo.txt"))
 invisible(system2("git", c("-C", shQuote(repo), "add", "demo.txt"),
                   stdout = TRUE, stderr = TRUE))
 invisible(system2("git", c("-C", shQuote(repo),
                   "-c", "user.name=Tester",
                   "-c", "user.email=tester@example.com",
                   "commit", "-m", shQuote("First commit")),
                   stdout = TRUE, stderr = TRUE))
 commits <- get_git_commits(repo, "2000-01-01")
 commits[, c("author", "date", "subject")]
 unlink(repo, recursive = TRUE)
}
```

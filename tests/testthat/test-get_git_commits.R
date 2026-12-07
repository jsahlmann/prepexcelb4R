test_that("get_git_commits reads commits from a repository", {
  skip_if_not(nzchar(Sys.which("git")), "git is not available")

  repo <- file.path(tempdir(), "commits_test_repo")
  on.exit(unlink(repo, recursive = TRUE, force = TRUE), add = TRUE)
  dir.create(repo)

  invisible(system2("git", c("-C", shQuote(repo), "init"),
                    stdout = TRUE, stderr = TRUE))
  writeLines("test", file.path(repo, "test.txt"))
  invisible(system2("git", c("-C", shQuote(repo), "add", "test.txt"),
                    stdout = TRUE, stderr = TRUE))
  invisible(system2("git", c("-C", shQuote(repo),
                             "-c", "user.name=Tester",
                             "-c", "user.email=tester@example.com",
                             "commit", "-m", shQuote("First commit")),
                    stdout = TRUE, stderr = TRUE))

  res <- get_git_commits(repo, "2000-01-01")
  expect_equal(nrow(res), 1)
  expect_named(res, c("repository", "commit", "author", "email",
                      "date", "subject"))
  expect_equal(res$subject, "First commit")
  expect_equal(res$author, "Tester")
  expect_match(res$commit, "^[0-9a-f]{40}$")
})

test_that("get_git_commits warns and returns an empty frame without repositories", {
  empty_dir <- file.path(tempdir(), "no_repos_here")
  on.exit(unlink(empty_dir, recursive = TRUE, force = TRUE), add = TRUE)
  dir.create(empty_dir)

  expect_warning(res <- get_git_commits(empty_dir, "2026-01-01"),
                 "No git repositories were found")
  expect_equal(nrow(res), 0)
  expect_named(res, c("repository", "commit", "author", "email",
                      "date", "subject"))
})

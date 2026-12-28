context("remote api registry")

test_that("offline hash archives are not used by default", {
  registries <- Sys.getenv("CONTENTID_REGISTRIES")
  on.exit(Sys.setenv("CONTENTID_REGISTRIES" = registries))
  Sys.unsetenv("CONTENTID_REGISTRIES")
  expect_false(any(grepl("hash-archive", default_registries())))
})

test_that("the hash-archive short name is ignored with a warning", {
  expect_warning(x <- expand_registry_urls(c("hash-archive", "zenodo")),
                 "no longer available")
  expect_identical(x, "https://zenodo.org")
})

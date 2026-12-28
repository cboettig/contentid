context("unavailable services")

## port 9 refuses connections, so these tests do not need the internet
down <- "http://127.0.0.1:9"
id <- paste0("hash://sha256/9412325831dab22aeebdd",
             "674b6eb53ba6b7bdd04bb99a4dbb21ddff646287e37")
repo <- "https://github.com/CSSEGISandData/COVID-19"

## serve a web page with status 200 in place of JSON
html_response <- function(){
  f <- tempfile(fileext = ".html")
  writeLines("<!DOCTYPE html><html></html>", f)
  structure(list(url = "http://example.com", status_code = 200L,
                 headers = httr::insensitive(list(`content-type` = "text/html")),
                 content = readBin(f, "raw", 1000)), class = "response")
}

test_that("registries return no sources if the service is down", {
  skip_on_cran()
  expect_message(x <- sources_dataone(id, host = down))
  expect_equal(nrow(x), 0)
  expect_message(x <- sources_swh(id, host = down), "Software Heritage")
  expect_equal(nrow(x), 0)
  expect_warning(x <- sources_zenodo(id, host = down))
  expect_equal(nrow(x), 0)
})

test_that("Software Heritage functions return empty results if it is down", {
  skip_on_cran()
  expect_message(x <- store_swh(repo, host = down), "request failed")
  expect_identical(x, list())
  expect_message(x <- history_swh(repo, host = down), "request failed")
  expect_identical(x, list())
  expect_message(x <- retrieve_swh(id, host = down), "request failed")
  expect_identical(x, NA_character_)
})

test_that("a web page in place of JSON is not an error", {
  skip_if_not_installed("testthat", "3.2.0")
  testthat::local_mocked_bindings(GET = function(...) html_response(),
                                  POST = function(...) html_response(),
                                  .package = "httr")
  expect_message(x <- store_swh(repo), "not JSON")
  expect_identical(x, list())
  expect_message(x <- history_swh(repo), "not JSON")
  expect_identical(x, list())
})

test_that("register records NA if the source cannot be read", {
  skip_if_not_installed("testthat", "3.2.0")
  tsv <- tempfile(fileext = ".tsv")
  testthat::local_mocked_bindings(
    content_id = function(...) stop("connection lost"))
  expect_warning(x <- register("http://example.com/data", registries = tsv),
                 "connection lost")
  expect_identical(x, NA_character_)
  df <- history_tsv("http://example.com/data", tsv)
  expect_equal(nrow(df), 1)
  expect_true(is.na(df$identifier))
  expect_equal(df$status, 404L)
})

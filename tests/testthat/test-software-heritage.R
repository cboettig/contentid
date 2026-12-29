
context("software heritage")
 

test_that("we can return sources from software heritage", {
  
  skip_if_offline()
  skip_on_cran()
  
  id <- paste0("hash://sha256/9412325831dab22aeebdd",
                "674b6eb53ba6b7bdd04bb99a4dbb21ddff646287e37")
  df <- sources_swh(id)
  expect_is(df, "data.frame")
  
})

test_that("we can use software heritage API fns", {

  skip_if_offline()
  skip_on_cran()
  
  skip_if_down(paste0("https://archive.softwareheritage.org/api/1/origin/",
                      "https://github.com/CSSEGISandData/COVID-19/get/"))

  x<- history_swh("https://github.com/CSSEGISandData/COVID-19")
  expect_is(x, "list")
  

  id <- paste0("hash://sha256/9412325831dab22aeebdd",
                "674b6eb53ba6b7bdd04bb99a4dbb21ddff646287e37")
  x <- retrieve_swh(id)
  expect_is(x, "character")

})

## A live test would submit an archive request on every run
test_that("store_swh requests archiving with POST", {
  skip_if_not_installed("testthat", "3.2.0")
  url <- NULL
  testthat::local_mocked_bindings(
    GET = function(...) stop("GET only checks the status of earlier requests"),
    POST = function(u, ...) {
      url <<- u
      structure(list(url = u, status_code = 200L,
        headers = httr::insensitive(list(`content-type` = "application/json")),
        content = charToRaw('{"save_request_status": "accepted"}')),
        class = "response")
    },
    .package = "httr")
  x <- store_swh("https://github.com/cboettig/contentid")
  expect_equal(x$save_request_status, "accepted")
  expect_equal(url, paste0("https://archive.softwareheritage.org/api/1/origin/",
                           "save/git/url/https://github.com/cboettig/contentid/"))
})

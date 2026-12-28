context("pin")

## A zenodo URL will be stable
url <- "https://zenodo.org/api/files/5967f986-b599-4492-9a08-94ce32323dc2/vostok.icecore.co2"

local <- tempfile(fileext = ".tsv")


test_that("We can access a URL with an unverified pin", {

  skip_if_offline()
  skip_on_cran()
  skip_if_down(url)
  
  path <- pin(url, verify = FALSE, registries = local)
  
  id <- content_id(path)
  expect_equal("hash://sha256/9412325831dab22aeebdd674b6eb53ba6b7bdd04bb99a4dbb21ddff646287e37",
               id)
  ## Should be faster now
  path <- pin(url, verify = FALSE, registries = local)
  
  
})


test_that("We can access a URL with pin", {

  skip_on_os("windows")  
  skip_if_offline()
  skip_on_cran()
  skip_if_down(url)
  
  path <- pin(url, registries = local)
   
  id <- content_id(path)
  expect_equal("hash://sha256/9412325831dab22aeebdd674b6eb53ba6b7bdd04bb99a4dbb21ddff646287e37",
               id)
  
  
})




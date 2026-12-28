## Skip tests of a live service that is not responding
skip_if_down <- function(url) {
  if (!has_resource(url)) testthat::skip(paste(url, "is not available"))
}

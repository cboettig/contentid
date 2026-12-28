
#  See list of endpoints at:
# https://archive.softwareheritage.org/api/1/




#' List software heritage sources for a content identifier  
#' 
#' Software Heritage limits the number of requests from each user, so it is not
#' one of the [default_registries()]. To include it in functions such as
#' [resolve()] and [sources()], add `"https://archive.softwareheritage.org"` to
#' the `registries` argument. Use [swh_ratelimit()] to see how many requests
#' remain.
#' 
#' @inheritParams sources
#' @param host the domain name for the Software Heritage API
#' 
#' @export 
#' @seealso [sources]
#' @examplesIf interactive()
#' 
#'  \donttest{
#' 
#' id <- paste0("hash://sha256/9412325831dab22aeebdd",
#'              "674b6eb53ba6b7bdd04bb99a4dbb21ddff646287e37")
#' sources_swh(id)
#'
#' }
#' 
sources_swh <- function(id, host = "https://archive.softwareheritage.org", ...){
  quiet <- getOption("verbose", FALSE)
  id <- as_hashuri(id)
  if(is.na(id)){
    warning(paste("id", id, "not recognized as a valid identifier"), call. = FALSE)
    return( null_query() )
  }
  if(!grepl("sha256", id)){
    if(!quiet) message(paste("skipping Software Heritage as id is not a SHA256 sum"))
    return( null_query() )
  }

  endpoint <- "/api/1/content/sha256:"
  hash <- strip_prefix(id)
  query <- paste0(host, endpoint, hash)
  
  result <- swh_get(query, quiet_404 = TRUE)
  if(length(result) == 0)
   return( null_query() )
  
  registry_entry(id, 
                 source = result$data_url,
                 date = Sys.time()
                 )
  
  
}

## Parsed JSON from the Software Heritage API, or an empty list with a message
## if the service is unavailable or does not return JSON.
swh_get <- function(url, quiet_404 = FALSE, method = httr::GET){
  tryCatch({
    response <- method(url)
    if(quiet_404 && httr::status_code(response) == 404) return(list())
    httr::stop_for_status(response)
    if(!grepl("json", httr::http_type(response)))
      stop("the response is not JSON", call. = FALSE)
    httr::content(response, "parsed", "application/json")
    },
    error = function(e){
      message("Software Heritage request failed: ", conditionMessage(e))
      list()
    }
  )
}

#' return the history of archive events of a given software repository
#' 
#' Note that unlike the generic [history] method, SWH history is repo-specific
#' rather than content-specific. An archive event adds all content from the repo 
#' to the Software Heritage archival snapshot at once.  Any individual file can still
#' be referenced by its content identifier. 
#' @seealso [history], [store_swh], [sources_swh]
#' 
#' @param origin_url The url address to a GitHub, GitLab, or other recognized repository origin
#' @inheritParams sources_swh
#' @return a list parsed from the API response. If the request fails, an empty
#' list, with a message.
#  @importFrom jsonlite fromJSON
#' @export
#' 
#' @examplesIf interactive()
#' \donttest{
#' history_swh("https://github.com/CSSEGISandData/COVID-19")
#' }
#' 
history_swh <- function(origin_url, host = "https://archive.softwareheritage.org", ...){
  endpoint <- "/api/1/origin/"
  query <- paste0(host, endpoint, origin_url, "/get/")
  result <- swh_get(query)
  if(length(result) == 0) return(list())
  
  swh_get(result$origin_visits_url)
}

# https://archive.softwareheritage.org/api/1/origin/save/doc/
## Note that this does not conform to the standard `register` format, since you register the
## whole repository origin and not individual content.

#' Add content to the Software Heritage Archival Store
#' 
#' Requests that Software Heritage archive a public repository. Archiving takes
#' place later. Use [history_swh()] to see completed visits.
#' 
#' @inheritParams history_swh
#' @param type software repository type, i.e. "git", "svn"
#' @inherit history_swh return
#' @export
#' @examplesIf interactive()
#' \donttest{
#' store_swh("https://github.com/CSSEGISandData/COVID-19")
#' }
#' 
store_swh <- function(origin_url, 
                      host = "https://archive.softwareheritage.org", 
                      type = "git", ...){
  
  endpoint <- "/api/1/origin/save/"
  query <- paste0(host, endpoint, type, "/url/", origin_url,  "/")
  swh_get(query, method = httr::POST)
}


#' retrieve content from Software Heritage given a content identifier
#' 
#' @inheritParams sources_swh
#' @seealso [retrieve], [sources_swh]
#' @return the URL of the content, or `NA` if it is not found.
#' @export
#' 
#' 
#' @examplesIf interactive()
#' \donttest{
#' 
#' id <- paste0("hash://sha256/9412325831dab22aeebdd",
#'              "674b6eb53ba6b7bdd04bb99a4dbb21ddff646287e37")
#' retrieve_swh(id)
#'
#' }
#' 
retrieve_swh <- function(id, host = "https://archive.softwareheritage.org"){
  df <- sources_swh(id, host)
  if(nrow(df) == 0) return(NA_character_)
  df$source[[1]]
}


null_query <- function(){
  registry_entry()[0,]
}


# library(gtrendsR)

#' prepare dataframe interest_over_time
#'
#' @description
#' transform list$interest_over_time into tibble, with appropriate data types.
#'
#' @export
interest_over_time <- function(search_list, less_one = NA) {
  # less_one <- "d1"
  # less_one <- NA

  search_list$interest_over_time |>
    dplyr::mutate(
      hits = gsub("<1", less_one, hits),
      hits = as.numeric(hits),
      date = as.Date(date)
    ) |>
    tibble::as_tibble()
}

#' prepare dataframe interest_by_region
#'
#' @description
#' transform list$interest_by_region into tibble, with appropriate data types
#'
#' @export
#' @param search_list the search list from search_trend
#' @param clean clean the location names, erasing "State of"
#'
interest_by_region <- function(search_list, clean = F) {
  DF <- search_list$interest_by_region |> 
    dplyr::mutate(hits = as.numeric(hits)) |> 
    tibble::as_tibble()

  if (clean){
    DF|> dplyr::mutate(location = gsub("State of", "", location) |> trimws() )
  } else {
    DF
  }
 }


#' prepare dataframe interest_by_city
#' 
#' @export
interest_by_city <- function(search_list) {
  DF <- search_list$interest_by_city  |> 
    dplyr::mutate(hits = as.numeric(hits)) |> 
    tibble::as_tibble() |>
    dplyr::arrange(-hits)

  DF
 }


#' prepare dataframe interest_by_city
#' 
#' @export
interest_by_country <- function(search_list) {
  DF <- search_list$interest_by_country |> 
    dplyr::mutate(hits = as.numeric(hits)) |> 
    tibble::as_tibble() |>
    dplyr::arrange(-hits)

  DF
 }


#' prepare dataframe interest_by_dma
#' 
#' @export
interest_by_dma <- function(search_list) {
  search_list$interest_by_dma |>
    dplyr::mutate(hits = as.numeric(hits)) |> 
    tibble::as_tibble() |>
    dplyr::arrange(-hits)
}

# missing: 
# $interest_by_country
# $interest_by_dma
# $related_topics
# $related_queries

#' search for trends in Google
#'
#' @description
#' search for trends in Google and get a tibble.
#'
#' @export
#' @import gtrendsR
#' @examples
#' pix <- search_trend("PIX", geo = "BR", time = "2020-11-10 2025-01-17")
#' pix <- search_trend("PIX", geo = "BR")
search_trend <- function(...) {
  g_trend <- gtrendsR::gtrends(
    # keyword = keywords,
    # time = time,
    ...
    # geo = geo,
    # gprop = gprop
    # category = 0,
    # hl = "en-US",
    # compared_breakdown = FALSE,
    # low_search_volume = FALSE,
    # cookie_url = "http://trends.google.com/Cookies/NID",
    # tz = 0,
    # onlyInterest = FALSE
  )
  interest_over_time(g_trend)
  # g_trend$interest_over_time |>
  #   dplyr::mutate(
  #     hits = gsub("<1", less_one, hits),
  #     hits = as.numeric(hits),
  #     date = as.Date(date)
  #   ) |> tibble::as_tibble()
}


# library(gtrendsR)

# missing: 

#' search for trends in Google and YouTube
#'
#' @description
#' search for trends in Google or YouTube and get a tibble(datafame).
#'
#' @export
#' @import gtrendsR
#' @examples
#'\dontrun{
#' pix <- search_trend("PIX", geo = "BR")
#' Search using a time range:
#' pix <- search_trend("PIX", geo = "BR", time = "2020-11-10 2025-01-17")
#' }
search_trend <- function(...) {
  # search_trend <- function(keyword, time = "today+5-y", geo = "", gprop = "" ) {
  g_trend <- gtrendsR::gtrends(
     ...,
    # keyword = keywords,
    # time = time,
    # geo = geo,
    # gprop = gprop,
    # category = 0,
    hl = "en-US",
    # compared_breakdown = FALSE,
    # low_search_volume = FALSE,
    # cookie_url = "http://trends.google.com/Cookies/NID",
    # tz = 0,
    # onlyInterest = FALSE
  )
  # interest_over_time(g_trend)
  gtrend
  # g_trend$interest_over_time |>
  #   dplyr::mutate(
  #     hits = gsub("<1", less_one, hits),
  #     hits = as.numeric(hits),
  #     date = as.Date(date)
  #   ) |> tibble::as_tibble()
}

#' @noRd
stop_msg <- function(item_name){
  msg <- paste0('The requested item "', 
    item_name  ,'" do not contain any data.')
  # stop(msg)
  warning(msg)
}

#' prepare dataframe interest_over_time
#'
#' @description
#' transform list$interest_over_time into tibble, with appropriate data types.
#'
#' @param search_list the search list from search_trend (or from gtrend)
#' @param less_one the value to replace "<1". Default is NA
#'
#' @export
#'
#' @examples
#' data("data_capuccino") # loading an exemple of data returned from search_trend()
#' data_capuccino |> interest_over_time()
interest_over_time <- function(search_list, less_one = NA) {
  # less_one <- "d1"
  # less_one <- NA
  item_name = "interest_over_time"

  if(! is_item_empty(search_list, item_name) ) {
 # if(! is.null( search_list[[item_name ]] ) ){ 
    search_list[[item_name]] |>
      dplyr::mutate(
        hits = gsub("<1", less_one, hits),
        hits = as.numeric(hits),
        date = as.Date(date)
      ) |>
      tibble::as_tibble() |>
      dplyr::arrange(-hits)
} else {
    stop_msg(item_name)
  }
}

#' prepare dataframe interest_by_region
#'
#' @description
#' transform list$interest_by_region into tibble, with appropriate data types
#'
#' @export
#' @param search_list the search list from search_trend or gtrendsR::gtrends()
#' @param clean clean the location names, erasing "State of"
#'
#' @examples
#' data("data_capuccino") # loading an exemple of data returned from search_trend()
#' data_capuccino |> interest_by_region()
interest_by_region <- function(search_list, clean = F) {

  item_name = "interest_by_region"

  # if(! is.null( search_list[[item_name]] ) ){
  if(! is_item_empty( search_list, item_name ) ){
    DF <- search_list[[item_name]]  |> 
      dplyr::mutate(hits = as.numeric(hits)) |> 
      tibble::as_tibble() |>
      dplyr::arrange(-hits)

      if (clean){
        DF |> 
        dplyr::mutate(location = gsub("State of", "", location) |> 
          trimws() )
      } else {
        DF
  }

  } else {
    stop_msg(item_name)
  }

 }


#' prepare dataframe interest_by_city
#' 
#' @param search_list the search list from search_trend or gtrendsR::gtrends()
#'
#' @export
#' @examples
#' data("data_capuccino") # loading an exemple of data returned from search_trend()
#' data_capuccino |> interest_by_city()
interest_by_city <- function(search_list) {

  item_name = "interest_by_city"

  if(! is_item_empty(search_list, item_name) ) {
  # if(! is.null( search_list[[item_name ]] ) ){
    search_list[[item_name]]  |> 
      dplyr::mutate(hits = as.numeric(hits)) |> 
      tibble::as_tibble() |>
      dplyr::arrange(-hits)
  } else {
    stop_msg(item_name)
  } 
 }


#' interest_by_country in tibble 
#'
#' @description 
#' prepare dataframe interest_by_country
#'
#' @param search_list the search list from search_trend or gtrendsR::gtrends()
#'
#' @export
#'
#' @examples
#' data("data_capuccino") # loading an exemple of data returned from search_trend()
#' data_capuccino |> interest_by_country()
interest_by_country <- function(search_list) {

  item_name = "interest_by_country"

  if(! is_item_empty(search_list, item_name) ) {
    search_list[[item_name]] |> 
      dplyr::mutate(hits = as.numeric(hits)) |> 
      tibble::as_tibble() |>
      dplyr::arrange(-hits)
  } else {
    # tidytRend:::stop_msg(item_name)
      stop_msg(item_name)
  }
}


#' prepare dataframe interest_by_dma
#' 
#' @param search_list the search list from search_trend or gtrendsR::gtrends()
#' @export
#' @examples
#' data("data_capuccino") # loading an exemple of data returned from search_trend()
#' data_capuccino |> interest_by_dma()
interest_by_dma <- function(search_list) {

  item_name = "interest_by_dma"

  if(! is_item_empty(search_list, item_name) ) {
  # if(! is.null( search_list[[item_name]] ) ){
    search_list[[item_name]] |>
      dplyr::mutate(hits = as.numeric(hits)) |> 
      tibble::as_tibble() |>
      dplyr::arrange(-hits)
  } else {
      stop_msg(item_name)
  }

}

#' related topics
#'
#' @description
#' extract related topics from list object from search_trend()
#' @param search_list the search list from search_trend or gtrendsR::gtrends()
#'
#' @export
#' @examples
#' data("data_capuccino") # loading an exemple of data returned from search_trend()
#' data_capuccino |> related_topics()
related_topics <- function(search_list) {
  item_name = "related_topics"

  if(! is_item_empty(search_list, item_name) ) {

    item <- search_list[[item_name]]

    is_object_matrix <- any(class(item) %in% "matrix")

    if(is_object_matrix){
      cols <- colnames(search_list[[item_name]])
      search_list[[item_name]] |> 
        tibble::as_tibble() |>
        # convert all columns to character
        dplyr::mutate(dplyr::across(dplyr::all_of(cols), as.character)) 
    } else {
      search_list[[item_name]] |> 
        tibble::as_tibble() 
    }

  } else {
    stop_msg(item_name)
  }}


#' related queries 
#'
#' @description
#' extract related topics from list object from search_trend()
#' @param search_list the search list from search_trend or gtrendsR::gtrends()
#'
#' @export
#' @examples
#' data("data_capuccino") # loading an exemple of data returned from search_trend()
#' data_capuccino |> related_queries()
related_queries <- function(search_list) {

  item_name = "related_queries"

  if(! is_item_empty(search_list, item_name) ) {
  # if(! is.null( search_list[[item_name]] ) ){
    search_list[[item_name]] |> tibble::as_tibble()
  } else {
      stop_msg(item_name)
  }
}


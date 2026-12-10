# missing:

#' Search for trends in Google and YouTube
#'
#' @description
#' search for trends in Google or YouTube and get a tibble(datafame).
#' If an error occurs, it will try again by default for a maximum of 10 times
#' (param max_retries), with interval of 60 seconds (param retry_delay).
#' To a better description of the parameters, check
#' https://cran.r-project.org/web/packages/gtrendsR/gtrendsR.pdf
#'
#' @param keyword the keyword to be searched
#' @param time the timespan. Default: "all", that is since 2004 until today.
#' @param geo the location. Let empty to search in the whole world
#' @param gprop the type of search. Options: web, news, images, froogle, youtube.
#' @param max_retries. the maximum number of retries
#' @param retry_delay the delay in seconds between retries
#'
#' @export
#' @import gtrendsR
#'
#' @examples
#'\dontrun{
#' pix <- search_trend("PIX", geo = "BR")
#' Search using a time range:
#' pix <- search_trend("PIX", geo = "BR", time = "2020-11-10 2025-01-17")
#' }
search_trend <- function(
  keyword,
  time = "all",
  geo = "all",
  # gprop = c("web", "news", "images", "froogle", "youtube"),
  gprop = "froogle",
  max_retries = 3,
  retry_delay = 60,
  ...
) {
  # searched_trend <- NULL retry_delay <- 60

  geo <- check_geo(geo)

  for (i in seq_len(max_retries)) {
    tryCatch(
      {
        searched_trend <- gtrendsR::gtrends(
          keyword = keyword,
          time = time,
          geo = geo,
          gprop = gprop,
          ...
        )
        break
      },
      error = function(e) {
        cat(
          "Error occurred on attempt",
          i,
          "of",
          max_retries,
          "at",
          Sys.time() |> format("%Y-%m-%d %H:%M:%S"),
          ". Error message:\n",
          e$message
        )

        if (i == max_retries) {
          stop("\nMaximum retries reached without success.")
        } else {
          cat(".\nRetrying in", retry_delay, "seconds.")
          Sys.sleep(retry_delay)
        }
      }
    )
  }

  return(searched_trend)
}

#' Check if the geo text is valid
check_geo <- function(geo_txt) {
  if (geo_txt == "all") {
    return(geo_txt)
  } else if (nchar(geo_txt) != 2) {
    # return("")
    paste("Invalid geo code:", geo_txt) |> stop()
  } else {
    geo_txt <- geo_txt |> toupper()
    return(geo_txt)
  }
}


#' @noRd
stop_msg <- function(item_name) {
  msg <- paste0('The requested item "', item_name, '" do not contain any data.')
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

  if (!is_item_empty(search_list, item_name)) {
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
  if (!is_item_empty(search_list, item_name)) {
    DF <- search_list[[item_name]] |>
      dplyr::mutate(hits = as.numeric(hits)) |>
      tibble::as_tibble() |>
      dplyr::arrange(-hits)

    if (clean) {
      DF |>
        dplyr::mutate(
          location = gsub("State of", "", location) |>
            trimws()
        )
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

  if (!is_item_empty(search_list, item_name)) {
    # if(! is.null( search_list[[item_name ]] ) ){
    search_list[[item_name]] |>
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

  if (!is_item_empty(search_list, item_name)) {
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

  if (!is_item_empty(search_list, item_name)) {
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

  if (!is_item_empty(search_list, item_name)) {
    item <- search_list[[item_name]]

    is_object_matrix <- any(class(item) %in% "matrix")

    if (is_object_matrix) {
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
  }
}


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

  if (!is_item_empty(search_list, item_name)) {
    # if(! is.null( search_list[[item_name]] ) ){
    search_list[[item_name]] |> tibble::as_tibble()
  } else {
    stop_msg(item_name)
  }
}

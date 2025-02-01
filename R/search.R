# library(gtrendsR)

#' prepare dataframe interest_over_time
#'
#' @description
#' transform list$interest_over_time into tibble, with appropriate data types.
#'
#' @export
tidy_interest_over_time <- function(search_list, less_one = NA) {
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
#' @param search_list
#' @param clean
#'
tidy_interest_by_region <- function(search_list, clean = F) {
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
tidy_interest_by_city <- function(search_list) {
  DF <- search_list$interest_by_city|> 
    dplyr::mutate(hits = as.numeric(hits)) |> 
    tibble::as_tibble() |>
    dplyr::arrange(-hits)

  DF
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
  tidy_interest_over_time(g_trend)
  # g_trend$interest_over_time |>
  #   dplyr::mutate(
  #     hits = gsub("<1", less_one, hits),
  #     hits = as.numeric(hits),
  #     date = as.Date(date)
  #   ) |> tibble::as_tibble()
}

#' generate date sequence to use with geom_rect
#'
#' @export
#'
date_seq <- function(min_date, max_date, seq_by = "month", color = "ligthgrey") {
  # min_date <- min(pix_IOTime$date)
  # max_date <- max(pix_IOTime$date)
  # seq(min_date, max_date, 30)

  # Define the start and end dates
  # start_date <- as.Date("2023-01-15")
  # end_date <- as.Date("2024-07-20")

  # Find the first day of the month for the start date
  # start_month <- as.Date(paste(format(as.Date(min_date), "%Y-%m"), "-01", sep = ""))
  start_month <- as.Date(min_date)
  # Find the first day of the month for the end date
  end_month <- as.Date(paste(format(as.Date(max_date), "%Y-%m"), "-01", sep = ""))

  # Generate a sequence of dates with all first days of months between the start and end months
  date_sequence <- seq(from = start_month, to = end_month, by = seq_by)

  df <- data.frame(date_sequence) |> dplyr::mutate(id = row_number(), is_pair = (id %% 2 == 0))
  pair_seq <- df |>
    dplyr::filter(is_pair) |>
    pull(date_sequence)
  odd_seq <- df |>
    dplyr::filter(!is_pair) |>
    pull(date_sequence)

  n_items <- min(length(pair_seq), length(odd_seq))

  data.frame(
    # xmin = as.Date(c('2023-03-01', '2023-07-01')),
    xmin = odd_seq[1:n_items],
    # xmax = as.Date(c('2023-05-01', '2023-09-01')),
    xmax = pair_seq,
    ymin = 0,
    ymax = 100,
    fill = rep(color, n_items)
  )
}

# date_seq("2024-02-10", "2024-12-03", seq_by = "month")


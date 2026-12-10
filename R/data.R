


#' Dataset: searches for "capuccin" wordlwide
#'
#' A small example dataset for demonstration purposes. searches for "capuccin" wordlwide.
#'
#' @format ## A list object with 10 rows and 2 columns:
#' "interest_over_time"  "interest_by_country" "interest_by_region" [4] "interest_by_dma"     "interest_by_city"    "related_topics"     [7] "related_queries"
#' \describe{
#'   \item{interest_over_time}{description}
#'   \item{interest_by_country}{description}
#'   \item{interest_by_region}{description}
#'   \item{interest_by_dma}{description}
#'   \item{interest_by_city}{description}
#'   \item{related_topics}{description}
#'   \item{related_queries}{description}
#' }
"data_capuccino"


#' Dict of country names to translate between Google Trends and the package rnaturalearth
#'
#' @description
#' Example Dataset: two column country names used in substitution/translation 
#' between country names in Google Trends and the country names in package
#' rnaturalearth
#'
#' @format ## A tibble/dataframe object with 10 rows and 2 columns:
#' \describe{
#'   \item{gtrends}{Country names as returned in Google Trends Search}
#'   \item{rnaturalearth}{Country names as returned in rnaturalearth package}
#' }
"countries_subs"



#' World data to be used in world map
#'
#' @description
#' world data from package rnaturalearth, containing latitude and longitude to
#' plot world maps
#'
"WorldData"


#' Dataset: trending searches in Brazil, as returned by trending_now()
#'
#' @description
#' Example dataset for the trending searches feature. It was captured with
#' \code{trending_now(geo = "BR", period = "now")} and kept as returned by the
#' function, so \code{\link[=tidy_trending]{tidy_trending}()} can be
#' demonstrated without any request to Google.
#'
#' @format ## A list object with the parsed trending payload:
#' \describe{
#'   \item{meta}{\code{NULL}, as returned by Google.}
#'   \item{trends}{a list of trends, one item per trending search, with the
#'   title, search volume, start/end date, category id and related queries.}
#' }
#' Attributes: \code{geo}, \code{period}, \code{hours}, \code{lang},
#' \code{retrieved_at}, \code{source} (\code{"page"}, \code{"batchexecute"}
#' or \code{"rss"}) and \code{categories} (named vector with the category ids
#' and names read from the trending page).
"data_trending_br"

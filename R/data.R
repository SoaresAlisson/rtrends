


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

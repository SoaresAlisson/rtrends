
#' normalize country names to plot maps
#' 
#' @description
#' normalize country names to plot maps
#'
#' @param DF dataframe
#' @param invert_columns invert country names, if FALSE, convert from gtrends 
#' to rnaturalearth standard. If TRUE, convert from rnaturalearth to gtrends.
#'
#' @export
normalize_countries <- function(DF, invert_columns = FALSE) {

  if (invert_columns ){ 
    n_vec <- tibble::deframe(countries_subs) 
  } else {
    n_vec <- countries_subs[,c(2,1)]  |> tibble::deframe()
  }

  DF |>
  dplyr::mutate(location = 
      stringr::str_replace_all(location, n_vec  )) 
}


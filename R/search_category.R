#'  search for the category of the term
#'
#'  @description
#' function to search for the category of the searched term. The results varies
#' with the local of the search. The categories used are Google Knowledge Graph ID.
#'
#' @returns dataframe with type, mid (Machine ID) and title
#'
#' @param term term to be searched
#' @param lang language, like "pt-BR", "en-US", "en", etc.
#' @param tz time zone. 
#'
#' @export
#'
#' @examples
#' \dontrun{
#' search_category("Capuccino")
#' }
search_category <- function(term, lang = "pt-BR", tz = 180) {
# autocomplete <- function(term, lang = "pt-BR", tz = 180) {
  # term <- c("Capuccino", "Fernando Haddad")[2]

  URL <- paste0(
    "https://trends.google.com/trends/api/autocomplete/",
    term, "?hl=", lang, "&tz=", tz
  ) |> gsub(" ", "%20", x = _)
  # message(URL )
  response <- httr2::request(URL) |> httr2::req_perform()
  # message(response$status )
  json_file <- response$body |>
    rawToChar() |>
    strsplit("\n") |>
    unlist()
  json <- json_file[2] |> jsonlite::fromJSON()
  json$default$topics |>
    tibble::as_tibble() |>
    dplyr::select(type, mid, title) |> 
    data.frame()
# TODO. search não retorna nada, como em Pizzagate
}

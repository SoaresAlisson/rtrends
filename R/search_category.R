#'  search for the category of the term
#'
#'  @description
#' function to search for the category of the searched term. The results varies
#' with the local of the search. The categories used are Google Knowledge Graph ID.
#'
#' `term` is the text to autocomplete, not the `mid` returned by a previous
#' search. The `mid` (Machine ID) is an \emph{output}: it is the "thing" that you
#' pass as the `keyword` of [search_trend()], so the search follows the entity
#' instead of the string.
#'
#' @returns dataframe with type, mid (Machine ID) and title. Zero rows when
#'   Google finds no matching category.
#'
#' Google's autocomplete endpoint answers HTTP 500 for some terms (it is a
#' server side failure of that endpoint, not of the url built here). Those
#' terms are reported with an informative error; search for them directly with
#' \code{\link[=search_trend]{search_trend}()}, which does not use autocomplete.
#'
#' @param term term to be searched (a string, not a `mid`)
#' @param lang language, like "pt-BR", "en-US", "en", etc.
#' @param tz time zone: an Olson name (`"America/Sao_Paulo"`), the offset in
#'   minutes east of UTC, or `NULL` (the default) for the machine's time zone.
#'   Note that Brazil is `-180`; a name is safer than a number, because names
#'   carry the daylight saving rules of the zone.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' category <- search_category("Capuccino", tz = "America/Sao_Paulo")
#' category
#' # now search the category ("thing"), not the string
#' search_trend(category$mid[1], geo = "BR")
#' }
search_category <- function(term, lang = "pt-BR", tz = NULL) {
  term <- as.character(term)[1]

  if (is.na(term) || !nzchar(trimws(term))) {
    stop("'term' must be a single, non-empty text.", call. = FALSE)
  }

  URL <- search_category_url(term, lang, tz_offset(tz = tz))

  response <- httr2::request(URL) |>
    httr2::req_error(is_error = function(resp) FALSE) |>
    httr2::req_perform()

  status <- httr2::resp_status(response)

  if (status == 404) {
    stop(
      "Google Trends returned HTTP 404 for \"", term, "\".\n",
      "search_category() expects a search term, like \"capuccino\". A mid, ",
      "like \"/g/11tsxv6qs9\", is an output of this function: it is the ",
      "keyword of search_trend(), not the input of search_category().",
      call. = FALSE
    )
  }

  if (status >= 500) {
    stop(
      "Google Trends autocomplete failed with HTTP ", status, " for \"",
      term, "\".\n",
      "This endpoint answers 500 for some terms, no matter how the request is ",
      "built. Try another term, or search it directly with search_trend(",
      "\"", term, "\").",
      call. = FALSE
    )
  }

  if (status != 200) {
    stop(
      "Google Trends returned HTTP ", status, " for \"", term, "\".",
      call. = FALSE
    )
  }

  json <- response$body |>
    rawToChar() |>
    sub(pattern = "^[^{]*", replacement = "") |>
    jsonlite::fromJSON()

  topics <- json$default$topics

  if (is.null(topics) || length(topics) == 0) {
    if (grepl("^/[a-zA-Z]/[^/]+$", term)) {
      stop(
        "\"", term, "\" looks like a mid (Machine ID), and a mid has no " ,
        "autocomplete. search_category() takes the search term; the mid is " ,
        "used as the keyword of search_trend().",
        call. = FALSE
      )
    }

    return(data.frame(
      type = character(0),
      mid = character(0),
      title = character(0)
    ))
  }

  DF <- tibble::as_tibble(topics)
  DF <- DF[, intersect(c("type", "mid", "title"), names(DF)), drop = FALSE]

  as.data.frame(DF)
}

#' Build the autocomplete URL, encoding the term as a single path segment
#'
#' The term goes into the path of the request, so reserved characters must be
#' encoded: a term like "AC/DC" would otherwise add a path segment and Google
#' answers 404. `tz` is already the offset in minutes, as returned by
#' \code{tz_offset()}.
#' @noRd
search_category_url <- function(term, lang = "pt-BR", tz = 0) {
  paste0(
    "https://trends.google.com/trends/api/autocomplete/",
    utils::URLencode(term, reserved = TRUE),
    "?hl=", lang,
    "&tz=", tz
  )
}

# missing:

#' Search for trends in Google and YouTube
#'
#' @description
#' search for trends in Google or YouTube and get a tibble(datafame).
#' If an error occurs it tries again (3 attempts by default), waiting longer
#' each time, because the usual reason for a failure is Google's rate limit
#' (HTTP 429). See 'retry_delay' for the waits.
#' To a better description of the parameters, check
#' https://cran.r-project.org/web/packages/gtrendsR/gtrendsR.pdf
#'
#' @param keyword the keyword(s) to be searched. Up to 5 keywords can be
#'   compared at once. A Knowledge Graph \emph{mid} from `search_category()`
#'   (\code{"/m/09702"}, \code{"/g/11tsxv6qs9"}) searches the entity (the
#'   "thing"), not the string; it is accepted with or without the leading
#'   slash, because Google only treats the value as a topic when the slash is
#'   there (without it the value becomes a literal text search).
#' @param time the timespan. Default: "all", that is since 2004 until today.
#' @param geo the location: a two letter country code (\code{"BR"}), a region
#'   (\code{"CA-QC"}), a DMA (\code{"US-AL-630"}), or \code{"all"} (the
#'   default) for the whole world. Up to 5 locations can be combined; keywords
#'   and locations are paired position by position, and the shorter vector is
#'   recycled (\code{geo = c("CA", "US")} with one keyword compares the two
#'   countries, but with two keywords it compares each keyword in one country).
#' @param gprop the type of search: \code{"web"} (the default, like
#'   \code{gtrendsR::gtrends()}), \code{"news"}, \code{"images"},
#'   \code{"froogle"} (Google Shopping) or \code{"youtube"}. The default used
#'   to be \code{"froogle"}, which has no series for most topics: a mid like
#'   \code{"/m/02vhjq"} searches fine on the web but returns no data in
#'   Shopping.
#' @param max_retries the maximum number of retries
#' @param retry_delay seconds to wait before each retry. A single number is
#'   used for every retry; a vector is used in order, as a ladder, and the last
#'   value is repeated when there are more retries than values. The default,
#'   \code{c(60, 180, 350, 750)}, grows to about twelve minutes, because
#'   Google's rate limit usually needs minutes to clear. The full ladder is
#'   only used for the rate limit (HTTP 429): errors that waiting cannot fix,
#'   like a query with no data, are retried after the shortest wait.
#' @param ... further arguments for \code{gtrendsR::gtrends()}, like
#'   \code{category} or \code{low_search_volume}. They are passed as they are.
#' @param lang language of the search, like "pt-BR" or "en-US". It is sent to
#'   Google as \code{hl}, and changes the language of the returned labels.
#' @param tz time zone: an Olson name (\code{"America/Sao_Paulo"}) or the
#'   offset in minutes east of UTC. It is sent to Google as \code{tz} and
#'   affects how Google buckets the dates of the series. Left as \code{NULL},
#'   nothing is sent and Google's default is used.
#'
#' @export
#' @import gtrendsR
#'
#' @examples
#'\dontrun{
#' pix <- search_trend("PIX", geo = "BR")
#' Search using a time range:
#' pix <- search_trend("PIX", geo = "BR", time = "2020-11-10 2025-01-17")
#' # in Brazilian Portuguese, bucketed for the Brazilian time zone
#' pix <- search_trend("PIX", geo = "BR", lang = "pt-BR", tz = "America/Sao_Paulo")
#' # one keyword in two countries
#' nhl_ca_us <- search_trend("nhl", geo = c("CA", "US"), gprop = "web")
#' }
search_trend <- function(
  keyword,
  time = "all",
  geo = "all",
  gprop = c("web", "news", "images", "froogle", "youtube"),
  max_retries = 3,
  retry_delay = c(60, 180, 350, 750),
  ...,
  lang = NULL,
  tz = NULL
) {
  # searched_trend <- NULL retry_delay <- 60

  gprop <- search_trend_gprop(gprop)
  geo <- check_geo(geo)

  args <- search_trend_args(
    keyword = keyword,
    time = time,
    geo = geo,
    gprop = gprop,
    lang = lang,
    tz = tz,
    extra = list(...)
  )

  waits <- search_trend_waits(retry_delay, n_retries = max_retries - 1L)

  for (i in seq_len(max_retries)) {
    tryCatch(
      {
        searched_trend <- do.call(gtrendsR::gtrends, args)
        break
      },
      error = function(e) {
        hint <- search_trend_error_hint(e$message)

        cat(
          "Error occurred on attempt ",
          i,
          " of ",
          max_retries,
          " at ",
          format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
          ". Error message:\n  ",
          e$message,
          if (nzchar(hint)) paste0("\n  ", hint) else "",
          sep = ""
        )

        if (i == max_retries) {
          stop(
            "Maximum retries reached without success. Last error: ",
            e$message,
            if (nzchar(hint)) paste0("\n", hint) else "",
            call. = FALSE
          )
        }

        rate_limited <- grepl("status_code == 200", e$message, fixed = TRUE)
        wait <- search_trend_wait(waits, i, rate_limited = rate_limited)

        cat(
          "\nRetrying in ",
          wait,
          if (wait == 1) " second" else " seconds",
          " (attempt ",
          i + 1L,
          " of ",
          max_retries,
          ").\n",
          sep = ""
        )
        Sys.sleep(wait)
      }
    )
  }

  return(searched_trend)
}

#' Validate the gprop argument, with a message that names it
#'
#' `match.arg()` reports the error as "'arg' should be one of...", which does
#' not say which argument of `search_trend()` is wrong.
#'
#' @noRd
search_trend_gprop <- function(gprop) {
  choices <- c("web", "news", "images", "froogle", "youtube")

  if (length(gprop) > 1) {
    gprop <- gprop[1]
  }

  matched <- tryCatch(
    match.arg(gprop, choices),
    error = function(e) NULL
  )

  if (is.null(matched)) {
    stop(
      "'gprop' must be one of: ",
      paste0("\"", choices, "\"", collapse = ", "),
      ". Got: \"",
      paste(gprop, collapse = ", "),
      "\".",
      call. = FALSE
    )
  }

  matched
}

#' Waits (in seconds) before each retry
#'
#' [1, 3, 5] minutes is a ladder (`c(60, 180, 300)`); a single number is a flat
#' wait. A ladder longer than the number of retries is truncated, a shorter one
#' is completed by repeating its last value, so a ladder never drops back to a
#' short wait.
#'
#' @noRd
search_trend_waits <- function(retry_delay, n_retries) {
  if (
    !is.numeric(retry_delay) ||
      length(retry_delay) < 1 ||
      anyNA(retry_delay) ||
      any(!is.finite(retry_delay)) ||
      any(retry_delay < 0)
  ) {
    stop(
      "'retry_delay' must be one or more non-negative numbers of seconds.",
      call. = FALSE
    )
  }

  if (n_retries < 1) {
    return(numeric(0))
  }

  waits <- as.numeric(retry_delay)

  if (length(waits) < n_retries) {
    waits <- c(waits, rep(waits[length(waits)], n_retries - length(waits)))
  }

  waits[seq_len(n_retries)]
}

#' Wait before retry `i`, honouring the ladder only for the rate limit
#'
#' Waiting does not fix a query Google answered with "no data", so those
#' retries use the shortest wait of the ladder instead of the whole schedule.
#'
#' @noRd
search_trend_wait <- function(waits, i, rate_limited = TRUE) {
  if (length(waits) == 0) {
    return(0)
  }

  if (isTRUE(rate_limited)) {
    return(waits[min(i, length(waits))])
  }

  min(waits)
}

#' Explain gtrendsR errors that are really about Google's limits
#'
#' `gtrendsR` raises `stopifnot(widget$status_code == 200)`, so a rate limit
#' (HTTP 429) or a rejected query reaches the user as "widget$status_code ==
#' 200 is not TRUE", which looks like a bug in rtrends. This turns the opaque
#' message into the actual cause and the way out.
#'
#' @noRd
search_trend_error_hint <- function(message) {
  if (grepl("status_code == 200", message, fixed = TRUE)) {
    return(paste0(
      "Google Trends refused the request, which is usually its rate limit ",
      "(HTTP 429). Wait a few minutes before trying again, raise ",
      "'retry_delay', or ask for fewer keywords/locations at once."
    ))
  }

  if (grepl("No data returned", message, fixed = TRUE)) {
    return(paste0(
      "Google Trends returned no data for these parameters; try another time ",
      "window, another geo, or keywords with more search volume."
    ))
  }

  ""
}

#' Normalise Knowledge Graph mids so they always reach Google as entities
#'
#' Google's explore API decides how to read a keyword from its value: with a
#' leading slash (`/m/09702`) it is an ENTITY (the topic), without it
#' (`m/09702`) it is BROAD (a search for that literal string). `search_category()`
#' returns the slash form, and users often drop it, so the slash is added back
#' here. Values copied from an explore URL arrive percent-encoded (`%2Fm%2F…`)
#' and are decoded.
#'
#' @noRd
normalize_keyword <- function(keyword) {
  vapply(
    as.character(keyword),
    normalize_one_keyword,
    character(1),
    USE.NAMES = FALSE
  )
}

#' @noRd
normalize_one_keyword <- function(keyword) {
  if (is.na(keyword)) {
    return(NA_character_)
  }

  keyword <- trimws(keyword)
  mid <- "[A-Za-z0-9_]+"

  if (grepl(paste0("^(?i)%2F[mg]%2F", mid, "$"), keyword, perl = TRUE)) {
    return(utils::URLdecode(keyword))
  }

  if (grepl(paste0("^(?i)[mg]/", mid, "$"), keyword, perl = TRUE)) {
    return(paste0("/", tolower(substr(keyword, 1, 1)), substring(keyword, 2)))
  }

  keyword
}

#' Assemble the arguments of a gtrends() call
#'
#' `lang`/`tz` are translated to Google's `hl`/`tz`. When they are given they
#' win over the same names inside `...`, which is why those entries are
#' dropped first; when they are `NULL` nothing is added, so `...` keeps
#' working exactly as before. `tz` is converted to the minute offset that
#' Google expects.
#'
#' @noRd
search_trend_args <- function(
  keyword,
  time,
  geo,
  gprop,
  lang = NULL,
  tz = NULL,
  extra = list()
) {
  keyword <- normalize_keyword(keyword)

  if (length(keyword) > 5) {
    stop(
      "At most 5 keywords can be compared at once, not ",
      length(keyword),
      ".",
      call. = FALSE
    )
  }

  args <- c(
    list(keyword = keyword, time = time, geo = geo, gprop = gprop),
    extra
  )

  if (!is.null(lang)) {
    search_trend_has_arg("hl")
    args$hl <- NULL
    args$hl <- lang
  }

  if (!is.null(tz)) {
    search_trend_has_arg("tz")
    args$tz <- NULL
    args$tz <- tz_offset(tz = tz)
  }

  args
}

#' Fail early when the installed gtrendsR lacks an argument
#' @noRd
search_trend_has_arg <- function(arg) {
  available <- names(formals(gtrendsR::gtrends))

  if (!arg %in% available) {
    stop(
      "This version of gtrendsR does not accept the '",
      arg,
      "' argument, ",
      "which rtrends needs to send '",
      if (arg == "hl") "lang" else "tz",
      "'. Update the gtrendsR package ",
      "(devtools::install_github(\"PMassicotte/gtrendsR\")).",
      call. = FALSE
    )
  }

  invisible(TRUE)
}

#' Check and normalise the geo argument
#'
#' Accepts one or more locations, the way `gtrendsR::gtrends()` does: a two
#' letter country code, a region ("CA-QC"), a DMA ("US-AL-630"), or the
#' worldwide shortcut ("all", or "", which is what Google expects). The check
#' is vectorised: comparing countries is a normal use of `gtrendsR`, so
#' `geo = c("CA", "US")` has to survive.
#'
#' @noRd
check_geo <- function(geo_txt) {
  if (!is.character(geo_txt) || length(geo_txt) == 0) {
    stop(
      "'geo' must be a character vector of country codes, like \"BR\".",
      call. = FALSE
    )
  }

  if (anyNA(geo_txt)) {
    stop("'geo' cannot contain NA.", call. = FALSE)
  }

  geo_txt <- trimws(geo_txt)
  worldwide <- tolower(geo_txt) %in% c("all", "")

  if (any(worldwide)) {
    if (length(geo_txt) > 1) {
      stop(
        "\"all\" searches the whole world and cannot be combined with ",
        "country codes.",
        call. = FALSE
      )
    }

    # gtrendsR uses "" to mean the whole world
    return("")
  }

  geo_txt <- toupper(geo_txt)
  valid <- grepl("^[A-Z]{2}(-[A-Z0-9]{1,3})?(-[0-9]{1,3})?$", geo_txt)

  if (!all(valid)) {
    stop(
      "Invalid geo code: ",
      paste0("\"", geo_txt[!valid], "\"", collapse = ", "),
      ". Use a two letter ISO 3166-1 code (\"BR\"), a region ",
      "(\"CA-QC\"), a DMA (\"US-AL-630\"), or \"all\" for the whole world.",
      call. = FALSE
    )
  }

  if (length(geo_txt) > 5) {
    stop(
      "At most 5 locations can be compared at once, not ",
      length(geo_txt),
      ".",
      call. = FALSE
    )
  }

  geo_txt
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

#' normalize hits
#'
#' @example
#' data_capuccino['interest_by_country'][[1]] |> dplyr::mutate(hits = normalize_hits(hits) )
#'
#' @noRd
normalize_hits <- function(df) {
  # df <- data_capuccino['interest_by_country']
  # df |>
  #   dplyr::mutate(hits = stringr::str_replace(hits, "\\<", "-")) |>
  #   dplyr::mutate(hits = as.numeric(hits))
  df |>
    stringr::str_replace("\\<", "-") |>
    as.numeric()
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
  item_name <- "interest_by_country"

  if (!is_item_empty(search_list, item_name)) {
    search_list[[item_name]] |>
      dplyr::mutate(hits = normalize_hits(hits)) |>
      # dplyr::mutate(hits = as.numeric(hits)) |>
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
      # dplyr::mutate(hits = as.numeric(hits)) |>
      dplyr::mutate(hits = normalize_hits(hits)) |>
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

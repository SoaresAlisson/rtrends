# Trending searches ("Trending Now") -------------------------------------
#
# Google Trends' trending page is rendered from a payload with the following
# shape (one trend = a 13 element list):
#
#   [[1]]  trend title (character)
#   [[2]]  unused (NULL)
#   [[3]]  geo (character)
#   [[4]]  started, epoch seconds, as a length one list
#   [[5]]  ended,   epoch seconds, as a length one list (NULL while open)
#   [[6]]  unused (NULL)
#   [[7]]  search volume (numeric, e.g. 1000000)
#   [[8]]  unused (NULL)
#   [[9]]  internal volume bucket (not exposed)
#   [[10]] related queries (list of character)
#   [[11]] category id, as a length one list (matches the page menu values)
#   [[12]] spread matrix: list of list(timestamp, lang, place)
#   [[13]] normalized title (no accents, lower case)
#
# The very same payload is embedded in the page (AF_initDataCallback 'ds:0')
# and returned by the internal 'i0OFE' batchexecute RPC. Both are accepted by
# trending_now(); the RSS feed is the last resort.

# The trending endpoints hand the same payload to browsers and to plain
# requests; a common browser user agent keeps the page markup stable.
trending_user_agent <- "Mozilla/5.0 (X11; Linux x86_64; rv:134.0) Gecko/20100101 Firefox/134.0"

# The batchexecute RPC started answering with an empty payload (error code 3)
# even with a valid session, while the page keeps the very same payload
# embedded. Once the RPC fails in a session it is not attempted again, so
# repeated calls do not pay for a request that is known to be useless.
trending_state <- new.env(parent = emptyenv())
trending_state$rpc_available <- TRUE

#' Periods (time windows) accepted by the trending page
#'
#' The windows and their hour values were read from the page's own filter menu
#' (`<li role="menuitemradio" data-value="...">`), where the value is the
#' number of hours. `rpc_field` is the same value: the fourth element of the
#' batchexecute `f.req` argument also takes the hour count (the `0` seen in
#' `dev/em_alta.Rmd` was accepted by the server at that time, but hour values
#' are what the page sends).
#'
#' @noRd
trending_period_code <- function(period) {
  codes <- tibble::tribble(
    ~period, ~hours,
    "now",   24,
    "4h",     4,
    "48h",   48,
    "7d",    168
  )

  row <- codes[codes$period == period, ]

  if (nrow(row) != 1) {
    stop(
      "'period' must be one of: ",
      paste(codes$period, collapse = ", "),
      call. = FALSE
    )
  }

  list(hours = row$hours, rpc_field = row$hours)
}

#' Validate the geo argument for trending searches
#' @noRd
check_trending_geo <- function(geo) {
  if (length(geo) != 1 || is.na(geo)) {
    stop("'geo' must be a single country code, like \"BR\".", call. = FALSE)
  }

  if (tolower(geo) == "all") {
    stop(
      "Trending searches are only defined per country: 'geo' cannot be \"all\".",
      call. = FALSE
    )
  }

  geo <- check_geo(geo)

  if (!grepl("^[A-Z]{2}$", geo)) {
    stop(
      "Invalid geo code: \"", geo,
      "\". Use a two letter ISO 3166-1 code, like \"BR\" or \"US\".",
      call. = FALSE
    )
  }

  geo
}

#' Retry a function, waiting 'retry_delay' seconds between attempts
#' @noRd
with_retries <- function(fn, max_retries = 3, retry_delay = 60, what = "request") {
  last_error <- NULL

  for (i in seq_len(max_retries)) {
    result <- tryCatch(
      fn(),
      error = function(e) {
        last_error <<- e
        NULL
      }
    )

    if (!is.null(result)) {
      return(result)
    }

    message(
      what, " failed on attempt ", i, " of ", max_retries,
      " at ", format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
      ". Error message: ", conditionMessage(last_error)
    )

    if (i < max_retries) {
      message("Retrying in ", retry_delay, " seconds.")
      Sys.sleep(retry_delay)
    }
  }

  stop(
    what, " failed after ", max_retries, " attempts. Last error: ",
    conditionMessage(last_error),
    call. = FALSE
  )
}

#' Fetch the trending page and keep the session needed by batchexecute
#' @noRd
trending_session <- function(geo, lang, hours) {
  jar <- tempfile(fileext = ".cookies")

  resp <- httr2::request(trending_page_url(geo, lang, hours)) |>
    httr2::req_user_agent(trending_user_agent) |>
    httr2::req_headers(`Accept-Language` = lang) |>
    httr2::req_cookie_preserve(jar) |>
    httr2::req_perform()

  status <- httr2::resp_status(resp)

  if (status >= 400) {
    stop("The trending page returned HTTP ", status, ".", call. = FALSE)
  }

  html <- httr2::resp_body_string(resp)

  list(
    html = html,
    jar = jar,
    f_sid = trending_extract(html, '"FdrFJe":"(-?[0-9]+)"'),
    bl = trending_extract(html, '"cfb2h":"([^"]+)"'),
    geo = geo,
    lang = lang,
    hours = hours
  )
}

#' @noRd
trending_page_url <- function(geo, lang, hours) {
  paste0(
    "https://trends.google.com/trending?geo=", geo,
    "&hl=", lang,
    "&hours=", hours
  )
}

#' @noRd
trending_rss_url <- function(geo, hours) {
  paste0("https://trends.google.com/trending/rss?geo=", geo, "&hours=", hours)
}

#' Return the first capture group of 'pattern' in 'txt', NA when absent
#' @noRd
trending_extract <- function(txt, pattern) {
  hit <- regmatches(txt, regexpr(pattern, txt))

  if (length(hit) == 0) {
    return(NA_character_)
  }

  sub(pattern, "\\1", hit)
}

#' Call the internal 'i0OFE' batchexecute RPC and return the parsed payload
#' @noRd
trending_batchexecute <- function(session, geo, lang, hours) {
  if (is.na(session$f_sid) || is.na(session$bl)) {
    stop(
      "Could not read 'f.sid'/'bl' from the trending page.",
      call. = FALSE
    )
  }

  args <- sprintf(
    '[null,null,"%s",%d,"%s",48,1]',
    geo, hours, substr(lang, 1, 2)
  )

  f_req <- jsonlite::toJSON(
    list(list(list("i0OFE", args, NULL, "generic"))),
    auto_unbox = TRUE,
    null = "null"
  )

  resp <- httr2::request("https://trends.google.com/_/TrendsUi/data/batchexecute") |>
    httr2::req_url_query(
      rpcids = "i0OFE",
      `source-path` = "/trending",
      f.sid = session$f_sid,
      bl = session$bl,
      hl = lang,
      `_reqid` = as.character(sample.int(999999, 1)),
      rt = "c"
    ) |>
    httr2::req_user_agent(trending_user_agent) |>
    httr2::req_headers(
      `Accept-Language` = lang,
      `X-Same-Domain` = "1",
      Origin = "https://trends.google.com",
      Referer = "https://trends.google.com/trending"
    ) |>
    httr2::req_cookie_preserve(session$jar) |>
    httr2::req_body_raw(
      paste0("f.req=", utils::URLencode(f_req, reserved = TRUE)),
      type = "application/x-www-form-urlencoded"
    ) |>
    httr2::req_perform()

  if (httr2::resp_status(resp) >= 400) {
    stop(
      "batchexecute returned HTTP ", httr2::resp_status(resp), ".",
      call. = FALSE
    )
  }

  trending_parse_rpc_body(httr2::resp_body_string(resp))
}

#' Parse the batchexecute response body into the trends payload
#' @noRd
trending_parse_rpc_body <- function(body) {
  lines <- strsplit(body, "\n", fixed = TRUE)[[1]]
  lines <- lines[nzchar(trimws(lines))]
  payload_line <- lines[grepl('^\\[\\["wrb.fr"', lines)]

  if (length(payload_line) == 0) {
    stop("batchexecute did not return a payload.", call. = FALSE)
  }

  entry <- jsonlite::fromJSON(payload_line[1], simplifyVector = FALSE)[[1]]

  if (length(entry) < 3 || is.null(entry[[3]])) {
    error_code <- if (length(entry) >= 6) entry[[6]] else NULL
    stop(
      "batchexecute returned an empty payload (error code: ",
      paste(unlist(error_code), collapse = ", "), ").",
      call. = FALSE
    )
  }

  jsonlite::fromJSON(entry[[3]], simplifyVector = FALSE)
}

#' Read the payload embedded in the trending page (AF_initDataCallback 'ds:0')
#' @noRd
trending_page_payload <- function(session) {
  html <- session$html
  anchor <- regexpr("AF_initDataCallback\\(\\{key: *'ds:0'", html)

  if (anchor < 0) {
    stop(
      "Could not find the trending data embedded in the page.",
      call. = FALSE
    )
  }

  chunk <- substr(html, anchor, anchor + 2000000L)
  data_start <- regexpr("data:", chunk, fixed = TRUE)

  if (data_start < 0) {
    stop("Could not locate the 'data' field in the page payload.", call. = FALSE)
  }

  json <- extract_json_array(substr(chunk, data_start, nchar(chunk)))

  if (!nzchar(json)) {
    stop("Could not read the JSON array of the page payload.", call. = FALSE)
  }

  jsonlite::fromJSON(json, simplifyVector = FALSE)
}

#' Return the first complete JSON array found in 'txt'
#' @noRd
extract_json_array <- function(txt) {
  chars <- strsplit(txt, "", fixed = TRUE)[[1]]
  depth <- 0L
  in_string <- FALSE
  escaped <- FALSE
  start <- NA_integer_
  end <- NA_integer_

  for (i in seq_along(chars)) {
    ch <- chars[i]

    if (in_string) {
      if (escaped) {
        escaped <- FALSE
      } else if (ch == "\\") {
        escaped <- TRUE
      } else if (ch == '"') {
        in_string <- FALSE
      }
      next
    }

    if (ch == '"') {
      in_string <- TRUE
    } else if (ch == "[") {
      depth <- depth + 1L
      if (is.na(start)) start <- i
    } else if (ch == "]") {
      depth <- depth - 1L
      if (!is.na(start) && depth == 0L) {
        end <- i
        break
      }
    }
  }

  if (is.na(start) || is.na(end)) {
    return("")
  }

  paste(chars[start:end], collapse = "")
}

#' Map category ids to names using the page filter menu
#'
#' Google's trending taxonomy has no public name table, but the page menu
#' carries `<li role="menuitemradio" data-value="<id>">` with the label in a
#' `span[jsname="K4r5Ff"]`. The same menu also lists time windows, which come
#' before the categories and share some ids (4 is both "4 hours" and
#' "Entertainment"), so only the items from the "all categories" (id 0) row
#' onward are kept.
#'
#' @noRd
trending_categories <- function(html) {
  doc <- xml2::read_html(html)
  items <- xml2::xml_find_all(
    doc,
    "//li[@data-value][@role='menuitemradio']"
  )

  if (length(items) == 0) {
    return(NULL)
  }

  ids <- xml2::xml_attr(items, "data-value")
  labels <- vapply(
    items,
    function(item) {
      label <- xml2::xml_find_first(item, ".//span[@jsname='K4r5Ff']")
      if (inherits(label, "xml_missing")) NA_character_ else xml2::xml_text(label)
    },
    character(1)
  )

  first_category <- match("0", ids)

  if (is.na(first_category)) {
    return(NULL)
  }

  keep <- seq.int(first_category, length(ids))
  labels <- labels[keep]
  names(labels) <- ids[keep]

  labels
}

#' Trending searches from the RSS feed (fallback source)
#' @noRd
trending_rss <- function(geo, hours) {
  resp <- httr2::request(trending_rss_url(geo, hours)) |>
    httr2::req_user_agent(trending_user_agent) |>
    httr2::req_headers(`Accept-Language` = "en-US") |>
    httr2::req_perform()

  if (httr2::resp_status(resp) >= 400) {
    stop(
      "The trending RSS feed returned HTTP ", httr2::resp_status(resp), ".",
      call. = FALSE
    )
  }

  trending_parse_rss(httr2::resp_body_string(resp))
}

#' Parse the trending RSS feed
#' @noRd
trending_parse_rss <- function(body) {
  doc <- xml2::read_xml(body)
  xml2::xml_ns_strip(doc)
  items <- xml2::xml_find_all(doc, "//item")

  if (length(items) == 0) {
    stop("The trending RSS feed returned no items.", call. = FALSE)
  }

  list(items = lapply(items, trending_rss_item))
}

#' @noRd
trending_rss_item <- function(item) {
  children <- xml2::xml_children(item)
  values <- xml2::xml_text(children)
  names(values) <- xml2::xml_name(children)

  pick <- function(name) {
    hit <- values[names(values) == name]
    if (length(hit) == 0) NA_character_ else hit[1]
  }

  list(
    title = pick("title"),
    approx_traffic = pick("approx_traffic"),
    pub_date = pick("pubDate"),
    link = pick("link")
  )
}

#' Structural guard for the trends payload
#' @noRd
validate_trending_payload <- function(payload) {
  if (!is.list(payload) || length(payload) < 2 || !is.list(payload[[2]])) {
    stop("Unexpected trending payload: missing the list of trends.", call. = FALSE)
  }

  items <- payload[[2]]

  if (length(items) == 0) {
    stop("The trending payload contains no trends.", call. = FALSE)
  }

  sample_items <- items[unique(c(1L, length(items)))]

  for (item in sample_items) {
    if (!is.list(item) || length(item) < 11) {
      stop(
        "Unexpected trending payload: a trend item is too short to be a " ,
        "trend. Falling back.",
        call. = FALSE
      )
    }

    title_ok <- is.character(item[[1]]) && length(item[[1]]) == 1
    volume_ok <- is.numeric(item[[7]]) || is.null(item[[7]])
    related_ok <- is.list(item[[10]]) || is.null(item[[10]])

    if (!title_ok || !volume_ok || !related_ok) {
      stop(
        "Unexpected trending payload: a trend item does not match the ",
        "expected layout. Falling back.",
        call. = FALSE
      )
    }
  }

  invisible(TRUE)
}

#' Search trending topics in Google Trends
#'
#' @description
#' Retrieve the searches that Google is currently showing on its
#' \href{https://trends.google.com/trending}{trending page} for a country and
#' time window. The data is fetched from the same payload the page uses, so it
#' includes the search volume, when the trend started and ended, its category
#' and the related queries.
#'
#' Three sources are tried, in this order: the internal \code{batchexecute}
#' RPC, the payload embedded in the trending page, and the public
#' \href{https://trends.google.com/trending/rss}{RSS feed}. The RSS feed is
#' lossy (no category and no related queries), so the returned object records
#' which source was used in \code{attr(x, "source")}.
#'
#' At the time of writing the RPC answers with an empty payload and the page
#' payload is used; the RPC is still attempted first, once per session.
#'
#' The function returns the parsed payload, not a tibble. Use
#' \code{\link[=tidy_trending]{tidy_trending}()} to get a ready to use tibble.
#'
#' @param geo the country to search, as a two letter code (\code{"BR"},
#'   \code{"US"}...). Unlike \code{\link[=search_trend]{search_trend}()},
#'   \code{"all"} is not accepted: trending searches are defined per country.
#' @param period the time window. One of \code{"now"} (last 24 hours, the
#'   default), \code{"4h"}, \code{"48h"} or \code{"7d"} (last seven days).
#' @param lang language of the request, like \code{"pt-BR"} or \code{"en-US"}.
#'   It also controls the language of the category names.
#' @param max_retries maximum number of attempts per source.
#' @param retry_delay seconds to wait between attempts.
#' @param tz time zone used to display the timestamps, as an Olson name
#'   (\code{"America/Sao_Paulo"}). The trending endpoints do not take a time
#'   zone, so it only affects how \code{started}/\code{ended} are printed by
#'   \code{\link[=tidy_trending]{tidy_trending}()}; the default keeps UTC.
#'
#' @returns a list with the parsed payload. Attributes: \code{geo},
#'   \code{period}, \code{hours}, \code{lang}, \code{tz}, \code{retrieved_at},
#'   \code{source} (\code{"batchexecute"}, \code{"page"} or \code{"rss"}) and
#'   \code{categories} (named vector of category ids and names, when available).
#'
#' @export
#'
#' @examples
#'\dontrun{
#' trending_now(geo = "BR")
#' trending_now(geo = "US", period = "7d", lang = "en-US")
#' trending_now(geo = "BR", tz = "America/Sao_Paulo") |> tidy_trending()
#' }
trending_now <- function(
  geo = "BR",
  period = c("now", "4h", "48h", "7d"),
  lang = "pt-BR",
  max_retries = 3,
  retry_delay = 60,
  tz = "UTC"
) {
  period <- match.arg(period)
  geo <- check_trending_geo(geo)
  tz <- tz_name(tz)
  code <- trending_period_code(period)
  hours <- code$hours

  session <- tryCatch(
    with_retries(
      function() trending_session(geo, lang, hours),
      max_retries = max_retries,
      retry_delay = retry_delay,
      what = "Fetching the trending page"
    ),
    error = function(e) {
      message(
        "Fetching the trending page failed (", conditionMessage(e),
        "); trying the RSS feed."
      )
      NULL
    }
  )

  payload <- NULL
  source <- NA_character_

  if (!is.null(session)) {
    if (isTRUE(trending_state$rpc_available)) {
      payload <- trending_try(
        function() trending_batchexecute(session, geo, lang, hours),
        what = "batchexecute"
      )

      if (!is.null(payload)) {
        source <- "batchexecute"
      } else {
        trending_state$rpc_available <- FALSE
      }
    }

    if (is.null(payload)) {
      payload <- trending_try(
        function() trending_page_payload(session),
        what = "page payload"
      )

      if (!is.null(payload)) {
        source <- "page"
      }
    }
  }

  if (is.null(payload)) {
    payload <- with_retries(
      function() trending_rss(geo, hours),
      max_retries = max_retries,
      retry_delay = retry_delay,
      what = "Fetching the trending RSS feed"
    )
    source <- "rss"
  }

  categories <- if (is.null(session)) {
    NULL
  } else {
    trending_try(
      function() trending_categories(session$html),
      what = "categories",
      validate = FALSE
    )
  }

  trending_new(
    payload = payload,
    source = source,
    geo = geo,
    period = period,
    hours = hours,
    lang = lang,
    tz = tz,
    categories = categories
  )
}

#' Attach the trending metadata and class to a payload
#' @noRd
trending_new <- function(payload, source, geo, period, hours, lang,
                         tz = "UTC", categories = NULL,
                         retrieved_at = Sys.time()) {
  attr(payload, "geo") <- geo
  attr(payload, "period") <- period
  attr(payload, "hours") <- hours
  attr(payload, "lang") <- lang
  attr(payload, "tz") <- tz
  attr(payload, "retrieved_at") <- retrieved_at
  attr(payload, "source") <- source
  attr(payload, "categories") <- categories
  class(payload) <- c("trending_now", "list")

  payload
}

#' Run a trending extraction step, returning NULL (with a message) on failure
#' @noRd
trending_try <- function(fn, what, validate = TRUE) {
  tryCatch(
    {
      result <- fn()
      if (validate) {
        validate_trending_payload(result)
      }
      result
    },
    error = function(e) {
      message(
        "The ", what, " source failed (", conditionMessage(e),
        "); trying the next source."
      )
      NULL
    }
  )
}

#' Turn the output of trending_now() into a tibble
#'
#' @description
#' Convert the object returned by
#' \code{\link[=trending_now]{trending_now}()} (or a payload saved with
#' \code{saveRDS()}) into a tibble with one row per trending search.
#'
#' The tibble has the columns \code{trend}, \code{search_volume},
#' \code{search_volume_label}, \code{started}, \code{ended},
#' \code{category_id}, \code{category}, \code{related_queries},
#' \code{explore_url}, \code{geo}, \code{period}, \code{source} and
#' \code{retrieved_at}.
#'
#' \code{search_volume} is the number of searches, and
#' \code{search_volume_label} keeps the original label when the source provides
#' one (the RSS feed sends labels like \code{"200+"}, the page payload sends a
#' number). Because Google sometimes lists the same search twice, with
#' different start times and volumes, only the occurrence with the biggest
#' volume is kept.
#'
#' @param x an object returned by
#'   \code{\link[=trending_now]{trending_now}()}.
#' @param tz time zone used to display \code{started}, \code{ended} and
#'   \code{retrieved_at}, as an Olson name (\code{"America/Sao_Paulo"}).
#'   \code{NULL} (the default) uses the zone stored in \code{x} by
#'   \code{trending_now()}, which is \code{"UTC"} unless another one was asked
#'   for. The instants are not changed, only how they print.
#'
#' @returns a \code{\link[tibble:tibble]{tibble}} sorted by
#'   \code{search_volume}, in descending order.
#'
#' @export
#'
#' @examples
#' data("data_trending_br")
#' data_trending_br |> tidy_trending()
tidy_trending <- function(x, tz = NULL) {
  source <- attr(x, "source")

  if (is.null(source) || length(source) != 1 || is.na(source)) {
    stop(
      "This object has no 'source' attribute. ",
      "Use the output of trending_now().",
      call. = FALSE
    )
  }

  if (is.null(tz)) {
    tz <- attr(x, "tz")
  }

  tz <- tz_name(tz)

  rows <- switch(
    source,
    batchexecute = trending_rows_payload(x),
    page = trending_rows_payload(x),
    rss = trending_rows_rss(x),
    stop(
      "Unknown 'source' attribute: \"", source, "\". ",
      "Use the output of trending_now().",
      call. = FALSE
    )
  )

  categories <- attr(x, "categories")
  geo <- attr(x, "geo")
  period <- attr(x, "period")
  retrieved_at <- attr(x, "retrieved_at")
  geo <- if (is.null(geo)) NA_character_ else geo
  period <- if (is.null(period)) NA_character_ else period
  retrieved_at <- if (is.null(retrieved_at)) as.POSIXct(NA, tz = "UTC") else retrieved_at

  order_by <- order(-rows$search_volume, rows$trend, na.last = TRUE)

  if (length(order_by) > 0) {
    rows <- lapply(rows, function(value) value[order_by])
  }

  rows <- trending_dedupe(rows)
  n <- length(rows$trend)

  tibble::tibble(
    trend = rows$trend,
    search_volume = rows$search_volume,
    search_volume_label = rows$search_volume_label,
    started = tz_display(rows$started, tz),
    ended = tz_display(rows$ended, tz),
    category_id = rows$category_id,
    category = trending_category_name(rows$category_id, categories),
    related_queries = rows$related_queries,
    explore_url = trending_explore_url(rows$trend, geo, attr(x, "lang")),
    geo = rep(geo, n),
    period = rep(period, n),
    source = rep(source, n),
    retrieved_at = rep(tz_display(retrieved_at, tz), n)
  )
}

#' Extract rows from a payload shaped like the page/RPC data
#' @noRd
trending_rows_payload <- function(x) {
  items <- x[[2]]

  list(
    trend = vapply(items, function(item) item[[1]], character(1)),
    search_volume = vapply(
      items,
      function(item) trending_first_numeric(item[[7]]),
      numeric(1)
    ),
    search_volume_label = rep(NA_character_, length(items)),
    started = trending_first_time(items, 4),
    ended = trending_first_time(items, 5),
    category_id = vapply(
      items,
      function(item) {
        id <- trending_first_numeric(item[[11]])
        if (is.na(id)) NA_character_ else format(id, scientific = FALSE)
      },
      character(1)
    ),
    related_queries = lapply(
      items,
      function(item) {
        related <- item[[10]]
        if (is.null(related)) character(0) else as.character(unlist(related))
      }
    )
  )
}

#' Extract rows from the RSS payload
#' @noRd
trending_rows_rss <- function(x) {
  items <- x$items

  labels <- vapply(items, function(item) item$approx_traffic, character(1))

  list(
    trend = vapply(items, function(item) item$title, character(1)),
    search_volume = vapply(labels, parse_volume, numeric(1)),
    search_volume_label = labels,
    started = trending_parse_rss_date(
      vapply(items, function(item) item$pub_date, character(1))
    ),
    ended = rep(as.POSIXct(NA, tz = "UTC"), length(items)),
    category_id = rep(NA_character_, length(items)),
    related_queries = rep(list(character(0)), length(items))
  )
}

#' First element of a length one numeric field
#' @noRd
trending_first_numeric <- function(value) {
  value <- suppressWarnings(as.numeric(unlist(value)))

  if (length(value) == 0 || all(is.na(value))) {
    return(NA_real_)
  }

  value[1]
}

#' Timestamps stored as epoch seconds (or milliseconds) in a field
#' @noRd
trending_first_time <- function(items, field) {
  values <- vapply(
    items,
    function(item) trending_first_numeric(item[[field]]),
    numeric(1)
  )

  trending_parse_epoch(values)
}

#' Convert epoch values to POSIXct, guessing seconds or milliseconds
#' @noRd
trending_parse_epoch <- function(x) {
  x <- as.numeric(x)

  if (length(x) == 0) {
    return(as.POSIXct(numeric(0), origin = "1970-01-01", tz = "UTC"))
  }

  milliseconds <- !is.na(x) & x > 1e11
  x[milliseconds] <- x[milliseconds] / 1000

  as.POSIXct(x, origin = "1970-01-01", tz = "UTC")
}

#' Parse RSS pubDate (RFC 822, always in English) as POSIXct in UTC
#' @noRd
trending_parse_rss_date <- function(x) {
  old_locale <- Sys.getlocale("LC_TIME")
  on.exit(Sys.setlocale("LC_TIME", old_locale), add = TRUE)

  suppressWarnings(Sys.setlocale("LC_TIME", "C"))

  parsed <- strptime(x, format = "%a, %d %b %Y %H:%M:%S %z", tz = "UTC")

  as.POSIXct(parsed, tz = "UTC")
}

#' Parse a search volume label ("1 mi+", "200 mil+", "1,000+") into a number
#' @noRd
parse_volume <- function(label) {
  if (length(label) == 0 || is.na(label[1])) {
    return(NA_real_)
  }

  text <- tolower(trimws(label[1]))

  if (!nzchar(text)) {
    return(NA_real_)
  }

  text <- gsub("[[:space:]\u00a0]", "", text)
  text <- gsub("\\+", "", text)

  multiplier <- 1

  if (grepl("mil", text, fixed = TRUE)) {
    multiplier <- 1e3
  } else if (grepl("mi", text, fixed = TRUE) || grepl("m", text, fixed = TRUE)) {
    multiplier <- 1e6
  } else if (grepl("k", text, fixed = TRUE)) {
    multiplier <- 1e3
  }

  digits <- gsub("[^0-9.,]", "", text)

  if (!nzchar(digits)) {
    return(NA_real_)
  }

  number <- trending_parse_number(digits)

  if (is.na(number)) {
    return(NA_real_)
  }

  number * multiplier
}

#' Parse "1,000", "1.000", "1.5" and "1,5" into numbers
#' @noRd
trending_parse_number <- function(digits) {
  has_dot <- grepl(".", digits, fixed = TRUE)
  has_comma <- grepl(",", digits, fixed = TRUE)

  if (has_dot && has_comma) {
    if (regexpr(".", digits, fixed = TRUE) < regexpr(",", digits, fixed = TRUE)) {
      digits <- gsub(".", "", digits, fixed = TRUE)
      digits <- sub(",", ".", digits, fixed = TRUE)
    } else {
      digits <- gsub(",", "", digits, fixed = TRUE)
    }
  } else if (has_comma) {
    if (grepl(",[0-9]{3}$", digits)) {
      digits <- gsub(",", "", digits, fixed = TRUE)
    } else {
      digits <- sub(",", ".", digits, fixed = TRUE)
    }
  } else if (has_dot && grepl("\\.[0-9]{3}$", digits)) {
    digits <- gsub(".", "", digits, fixed = TRUE)
  }

  suppressWarnings(as.numeric(digits))
}

#' Keep the first row of each trend
#'
#' Google occasionally lists the same search twice, with different start
#' times and volumes (a trend that came back). The rows are ordered by volume
#' before this step, so the strongest occurrence is kept.
#' @noRd
trending_dedupe <- function(rows) {
  keep <- !duplicated(rows$trend)

  lapply(rows, function(value) value[keep])
}

#' Look up category names by id
#' @noRd
trending_category_name <- function(ids, categories) {
  if (is.null(categories)) {
    return(rep(NA_character_, length(ids)))
  }

  unname(categories[ids])
}

#' Build an "explore" URL for each trend
#' @noRd
trending_explore_url <- function(terms, geo, lang) {
  geo <- if (is.null(geo) || is.na(geo)) "" else geo
  lang <- if (is.null(lang) || is.na(lang)) "" else lang

  paste0(
    "https://trends.google.com/trends/explore?q=",
    utils::URLencode(terms, reserved = TRUE),
    "&geo=", geo,
    "&hl=", lang
  )
}

#' Print method for trending_now objects
#' @noRd
#' @export
print.trending_now <- function(x, ...) {
  source <- attr(x, "source")
  n <- if (identical(source, "rss")) length(x$items) else length(x[[2]])

  cat("<trending_now> ", n, " trends", sep = "")
  cat("\n  geo:  ", attr(x, "geo"), " | period: ", attr(x, "period"),
      " (", attr(x, "hours"), " hours)", sep = "")
  cat("\n  source: ", source, sep = "")
  cat("\n  tz: ", if (is.null(attr(x, "tz"))) "UTC" else attr(x, "tz"), sep = "")
  cat("\n  retrieved_at: ", format(attr(x, "retrieved_at")), sep = "")
  cat("\n  use tidy_trending() to get a tibble\n")

  invisible(x)
}

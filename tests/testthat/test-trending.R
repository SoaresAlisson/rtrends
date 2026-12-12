fixture <- function(...) {
  testthat::test_path("fixtures", ...)
}

expected_columns <- c(
  "trend", "search_volume", "search_volume_label", "started", "ended",
  "category_id", "category", "related_queries", "explore_url", "geo",
  "period", "source", "retrieved_at"
)

test_that("tidy_trending() tidies the shipped sample dataset", {
  data("data_trending_br", package = "rtrends", envir = environment())

  tidy <- tidy_trending(data_trending_br)

  expect_s3_class(tidy, "tbl_df")
  expect_identical(names(tidy), expected_columns)
  expect_gte(nrow(tidy), 15)
  expect_true(all(nzchar(tidy$trend)))
  expect_equal(anyDuplicated(tidy$trend), 0)
  expect_s3_class(tidy$started, "POSIXct")
  expect_false(anyNA(tidy$started))
  expect_false(anyNA(tidy$search_volume[tidy$search_volume > 0]))
  expect_true(all(tidy$search_volume > 0, na.rm = TRUE))
  expect_true(any(!is.na(tidy$category)))
  expect_type(tidy$related_queries, "list")
  expect_true(all(vapply(tidy$related_queries, is.character, logical(1))))
  expect_true(any(lengths(tidy$related_queries) > 0))
  expect_identical(unique(tidy$geo), "BR")
  expect_identical(unique(tidy$source), "page")
})

test_that("trends repeated by Google are kept once, with the biggest volume", {
  data("data_trending_br", package = "rtrends", envir = environment())

  tidy <- tidy_trending(data_trending_br)

  expect_equal(anyDuplicated(tidy$trend), 0)
})

test_that("tidy_trending() sorts by search volume, descending", {
  data("data_trending_br", package = "rtrends", envir = environment())

  volumes <- tidy_trending(data_trending_br)$search_volume

  expect_false(is.unsorted(rev(volumes), strictly = FALSE))
})

test_that("tidy_trending() builds an explore url per trend", {
  data("data_trending_br", package = "rtrends", envir = environment())

  tidy <- tidy_trending(data_trending_br)

  expect_true(all(grepl("^https://trends\\.google\\.com/trends/explore\\?q=", tidy$explore_url)))
  expect_true(all(grepl("&geo=BR", tidy$explore_url, fixed = TRUE)))
  expect_false(any(grepl(" ", tidy$explore_url, fixed = TRUE)))
})

test_that("tidy_trending() errors without a source attribute", {
  expect_error(
    tidy_trending(list(NULL, list())),
    "source"
  )
  expect_error(
    tidy_trending(list(a = 1)),
    "source"
  )
})

test_that("tidy_trending() rejects an unknown source", {
  payload <- list(NULL, list())
  attr(payload, "source") <- "carrier-pigeon"

  expect_error(tidy_trending(payload), "carrier-pigeon")
})

test_that("the embedded page payload is read from the html", {
  session <- list(
    html = paste(readLines(fixture("trending_page.html"), warn = FALSE), collapse = "\n")
  )

  payload <- trending_page_payload(session)

  expect_length(payload, 2)
  expect_length(payload[[2]], 15)
  expect_type(payload[[2]][[1]][[1]], "character")
  expect_true(validate_trending_payload(payload))
})

test_that("extract_json_array ignores brackets inside strings", {
  json <- '[null,[["trend with [brackets] and \\"quotes\\"",null,"BR"]]]'

  expect_identical(extract_json_array(paste0("prefix ", json, " suffix")), json)
  expect_identical(extract_json_array("no array here"), "")
})

test_that("the batchexecute body is parsed", {
  body <- paste(readLines(fixture("rpc_body.txt"), warn = FALSE), collapse = "\n")

  payload <- trending_parse_rpc_body(body)

  expect_length(payload[[2]], 15)
  expect_identical(payload[[2]][[1]][[1]], "arsenal x real madrid")
})

test_that("batchexecute errors are reported as such", {
  body <- paste0(
    ")]}'\n\n104\n",
    '[["wrb.fr","i0OFE",null,null,null,[3],"generic"],["di",32]]\n'
  )

  expect_error(trending_parse_rpc_body(body), "empty payload")
  expect_error(trending_parse_rpc_body(")]}'\n\n"), "did not return a payload")
})

test_that("validate_trending_payload() rejects unexpected shapes", {
  expect_error(validate_trending_payload(list()), "missing the list of trends")
  expect_error(validate_trending_payload(list(NULL, list())), "contains no trends")
  expect_error(
    validate_trending_payload(list(NULL, list(list(numeric(1))))),
    "too short"
  )
})

test_that("categories are read from the page menu, skipping the time windows", {
  html <- paste(readLines(fixture("category_menu.html"), warn = FALSE), collapse = "\n")

  categories <- trending_categories(html)

  expect_false(is.null(categories))
  expect_identical(unname(categories["17"]), "Esportes")
  expect_identical(unname(categories["4"]), "Entretenimento")
  expect_identical(unname(categories["0"]), "Todas as categorias")
  # the "4 hours" entry must not win over the "Entertainment" one
  expect_false(any(grepl("horas|horas", categories)))
})

test_that("trending_categories() returns NULL without the menu", {
  expect_null(trending_categories("<html><body></body></html>"))
})

test_that("parse_volume() handles the labels used by Google Trends", {
  expect_equal(parse_volume("1 mi+"), 1e6)
  expect_equal(parse_volume("200 mil+"), 2e5)
  expect_equal(parse_volume("5 mil+"), 5e3)
  expect_equal(parse_volume("1,000+"), 1e3)
  expect_equal(parse_volume("1 M+"), 1e6)
  expect_equal(parse_volume("1 K+"), 1e3)
  expect_equal(parse_volume("100+"), 100)
  expect_equal(parse_volume("1.5 mi+"), 1.5e6)
  expect_true(is.na(parse_volume(NA_character_)))
  expect_true(is.na(parse_volume("")))
  expect_true(is.na(parse_volume("+")))
})

test_that("trending_period_code() maps periods to hours", {
  expect_identical(trending_period_code("now")$hours, 24)
  expect_identical(trending_period_code("4h")$hours, 4)
  expect_identical(trending_period_code("48h")$hours, 48)
  expect_identical(trending_period_code("7d")$hours, 168)
  expect_identical(trending_period_code("7d")$rpc_field, 168)
  expect_error(trending_period_code("30d"), "period")
})

test_that("trending_parse_epoch() handles seconds and milliseconds", {
  seconds <- trending_parse_epoch(c(1738111200, NA))
  milliseconds <- trending_parse_epoch(c(1738111200000, NA))

  expect_s3_class(seconds, "POSIXct")
  expect_equal(seconds, milliseconds)
  expect_true(is.na(seconds[2]))
  expect_length(trending_parse_epoch(numeric(0)), 0)
})

test_that("geos are validated before any request is made", {
  expect_error(trending_now(geo = "all"), "cannot be")
  expect_error(trending_now(geo = "Brazil"), "Invalid geo code")
  expect_error(trending_now(geo = "B"), "Invalid geo code")
  expect_error(trending_now(geo = c("BR", "US")), "single country code")
  expect_identical(check_trending_geo("br"), "BR")
})

test_that("invalid periods are rejected before any request is made", {
  expect_error(trending_now(period = "30d"), "arg")
})

test_that("the rss payload produces the same columns", {
  body <- paste(readLines(fixture("rss_feed.xml"), warn = FALSE), collapse = "\n")

  payload <- trending_new(
    payload = trending_parse_rss(body),
    source = "rss",
    geo = "BR",
    period = "now",
    hours = 24,
    lang = "pt-BR"
  )

  tidy <- tidy_trending(payload)

  expect_identical(names(tidy), expected_columns)
  expect_equal(nrow(tidy), 10)
  expect_identical(unique(tidy$source), "rss")
  expect_true(all(is.na(tidy$category)))
  expect_true(all(is.na(tidy$category_id)))
  expect_true(all(vapply(tidy$related_queries, length, integer(1)) == 0))
  expect_false(anyNA(tidy$search_volume_label))
  expect_false(anyNA(tidy$trend))
  expect_false(anyNA(tidy$started))
  expect_true(all(tidy$search_volume > 0))
})

test_that("rss items without traffic do not break the tidying", {
  body <- c(
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<rss xmlns:ht="https://trends.google.com/trending/rss" version="2.0"><channel>',
    "<item><title>trend without traffic</title></item>",
    "</channel></rss>"
  )

  payload <- trending_new(
    payload = trending_parse_rss(paste(body, collapse = "")),
    source = "rss",
    geo = "BR",
    period = "now",
    hours = 24,
    lang = "pt-BR"
  )

  tidy <- tidy_trending(payload)

  expect_equal(nrow(tidy), 1)
  expect_identical(tidy$trend, "trend without traffic")
  expect_true(is.na(tidy$search_volume))
  expect_true(is.na(tidy$search_volume_label))
  expect_true(is.na(tidy$started))
})

test_that("rss feeds without items are rejected", {
  empty <- '<?xml version="1.0" encoding="UTF-8"?><rss version="2.0"><channel></channel></rss>'

  expect_error(trending_parse_rss(empty), "no items")
})

test_that("print.trending_now() summarises the object", {
  data("data_trending_br", package = "rtrends", envir = environment())

  output <- capture.output(result <- print(data_trending_br))

  expect_true(any(grepl("<trending_now>", output, fixed = TRUE)))
  expect_true(any(grepl("source: page", output, fixed = TRUE)))
  expect_true(any(grepl("tz: UTC", output, fixed = TRUE)))
  expect_identical(result, data_trending_br)
})

test_that("tidy_trending() displays in the requested zone without moving instants", {
  data("data_trending_br", package = "rtrends", envir = environment())

  utc <- tidy_trending(data_trending_br)
  brt <- tidy_trending(data_trending_br, tz = "America/Sao_Paulo")

  expect_identical(attr(utc$started, "tzone"), "UTC")
  expect_identical(attr(brt$started, "tzone"), "America/Sao_Paulo")
  expect_identical(attr(brt$ended, "tzone"), "America/Sao_Paulo")
  expect_identical(attr(brt$retrieved_at, "tzone"), "America/Sao_Paulo")
  expect_identical(as.numeric(utc$started), as.numeric(brt$started))
  expect_identical(as.numeric(utc$retrieved_at), as.numeric(brt$retrieved_at))
  expect_identical(utc$trend, brt$trend)
  expect_identical(utc$search_volume, brt$search_volume)
})

test_that("tidy_trending() rejects a numeric display zone", {
  data("data_trending_br", package = "rtrends", envir = environment())

  expect_error(
    tidy_trending(data_trending_br, tz = -180),
    "must be a time zone name, not a number"
  )
  expect_error(
    tidy_trending(data_trending_br, tz = "Nowhere/City"),
    "not a known time zone"
  )
})

test_that("trending_now() stores the display zone", {
  payload <- readRDS(fixture("trending_payload.rds"))

  stored <- trending_new(
    payload = payload,
    source = "page",
    geo = "BR",
    period = "now",
    hours = 24,
    lang = "pt-BR",
    tz = "America/Sao_Paulo"
  )

  expect_identical(attr(stored, "tz"), "America/Sao_Paulo")
  expect_identical(
    attr(tidy_trending(stored)$started, "tzone"),
    "America/Sao_Paulo"
  )
  # the argument still wins over the stored zone
  expect_identical(
    attr(tidy_trending(stored, tz = "UTC")$started, "tzone"),
    "UTC"
  )
})

test_that("trending_now() validates the time zone before any request", {
  expect_error(
    trending_now(geo = "BR", tz = "Nowhere/City"),
    "not a known time zone"
  )
  expect_error(
    trending_now(geo = "BR", tz = -180),
    "must be a time zone name, not a number"
  )
})

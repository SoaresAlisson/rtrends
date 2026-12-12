test_that("search_trend_args() builds the gtrends() call", {
  args <- search_trend_args("PIX", "all", "BR", "web")

  expect_identical(
    args,
    list(keyword = "PIX", time = "all", geo = "BR", gprop = "web")
  )
})

test_that("search_trend_args() translates lang to hl and tz to minutes", {
  args <- search_trend_args(
    "PIX", "all", "BR", "web",
    lang = "pt-BR", tz = "America/Sao_Paulo"
  )

  expect_identical(args$hl, "pt-BR")
  expect_identical(args$tz, -180L)
})

test_that("search_trend_args() keeps ... working when lang/tz are NULL", {
  args <- search_trend_args(
    "PIX", "all", "BR", "web",
    extra = list(category = 20, low_search_volume = TRUE)
  )

  expect_identical(args$category, 20)
  expect_true(args$low_search_volume)
  expect_null(args$hl)
  expect_null(args$tz)
})

test_that("explicit lang/tz win over the same names in ...", {
  args <- search_trend_args(
    "PIX", "all", "BR", "web",
    lang = "pt-BR", tz = "UTC",
    extra = list(hl = "en-US", tz = 999)
  )

  expect_identical(args$hl, "pt-BR")
  expect_identical(args$tz, 0L)
  expect_identical(sum(names(args) == "hl"), 1L)
  expect_identical(sum(names(args) == "tz"), 1L)
})

test_that("search_trend() validates the geo and the time zone before any request", {
  expect_error(search_trend("PIX", geo = "Brazil"), "Invalid geo code")
  expect_error(
    search_trend("PIX", geo = "BR", tz = "Nowhere/City", max_retries = 1),
    "not a known time zone"
  )
})

test_that("search_trend() keeps lang/tz as named-only arguments", {
  formals <- names(formals(search_trend))
  dots <- match("...", formals)

  expect_identical(formals[seq_along(formals) > dots], c("lang", "tz"))
})

test_that("check_geo() accepts several locations", {
  expect_identical(check_geo(c("CA", "US")), c("CA", "US"))
  expect_identical(check_geo(c("br", "us")), c("BR", "US"))
  expect_identical(check_geo("CA-QC"), "CA-QC")
  expect_identical(check_geo("us-al-630"), "US-AL-630")
  expect_identical(check_geo(c("BR", "US", "CA", "GB", "JP")),
                   c("BR", "US", "CA", "GB", "JP"))
})

test_that("check_geo() maps the worldwide shortcut to gtrendsR's empty geo", {
  expect_identical(check_geo("all"), "")
  expect_identical(check_geo("ALL"), "")
  expect_identical(check_geo(""), "")
})

test_that("check_geo() rejects bad input", {
  expect_error(check_geo(c("BR", "Narnia")), "Invalid geo code")
  expect_error(check_geo("Narnia"), "Invalid geo code")
  expect_error(check_geo("B"), "Invalid geo code")
  expect_error(check_geo(c("all", "BR")), "cannot be combined")
  expect_error(check_geo(c("BR", "US", "CA", "GB", "JP", "DE")), "At most 5")
  expect_error(check_geo(character(0)), "character vector")
  expect_error(check_geo(1), "character vector")
  expect_error(check_geo(c("BR", NA)), "NA")
})

test_that("search_trend() rejects more than five keywords", {
  expect_error(
    search_trend(paste0("k", 1:6), geo = "BR"),
    "At most 5 keywords"
  )
})

test_that("mid keywords get the leading slash Google needs for entities", {
  expect_identical(normalize_keyword("m/09702"), "/m/09702")
  expect_identical(normalize_keyword("g/11tsxv6qs9"), "/g/11tsxv6qs9")
  expect_identical(normalize_keyword("M/09702"), "/m/09702")
  expect_identical(normalize_keyword("  m/09702  "), "/m/09702")
  # already canonical
  expect_identical(normalize_keyword("/m/09702"), "/m/09702")
  expect_identical(normalize_keyword("/g/11tsxv6qs9"), "/g/11tsxv6qs9")
  # copied from an explore url
  expect_identical(normalize_keyword("%2Fm%2F09702"), "/m/09702")
  expect_identical(normalize_keyword("%2fm%2f09702"), "/m/09702")
})

test_that("normalize_keyword() leaves ordinary keywords alone", {
  expect_identical(normalize_keyword("capuccino"), "capuccino")
  expect_identical(normalize_keyword("AC/DC"), "AC/DC")
  expect_identical(normalize_keyword("PIX"), "PIX")
  expect_identical(normalize_keyword("café"), "café")
  expect_true(is.na(normalize_keyword(NA_character_)))
})

test_that("normalize_keyword() vectorises and keeps order", {
  expect_identical(
    normalize_keyword(c("m/09702", "nba", "/g/11tsxv6qs9")),
    c("/m/09702", "nba", "/g/11tsxv6qs9")
  )
})

test_that("search_trend_args() normalises mid keywords", {
  args <- search_trend_args("m/09702", "all", "BR", "web")
  expect_identical(args$keyword, "/m/09702")

  args2 <- search_trend_args(c("m/09702", "nba"), "all", "BR", "web")
  expect_identical(args2$keyword, c("/m/09702", "nba"))
})

test_that("gtrendsR errors are explained instead of shown raw", {
  rate_limit <- search_trend_error_hint("widget$status_code == 200 não é TRUE")
  expect_match(rate_limit, "rate limit")
  expect_match(rate_limit, "retry_delay")

  no_data <- search_trend_error_hint(
    "No data returned by the query. Consider changing search parameters."
  )
  expect_match(no_data, "no data")

  expect_identical(search_trend_error_hint("something else"), "")
})

test_that("retry waits follow the ladder, one per retry", {
  expect_identical(search_trend_waits(c(60, 180, 300), 2), c(60, 180))
  expect_identical(search_trend_waits(c(60, 180, 300), 3), c(60, 180, 300))
})

test_that("a ladder longer than the retries is truncated", {
  expect_identical(search_trend_waits(c(10, 20, 30, 40), 2), c(10, 20))
})

test_that("a ladder shorter than the retries keeps its last value", {
  expect_identical(search_trend_waits(c(60, 180, 300), 5), c(60, 180, 300, 300, 300))
})

test_that("a single retry_delay is a flat wait", {
  expect_identical(search_trend_waits(60, 3), c(60, 60, 60))
  expect_identical(search_trend_waits(0, 2), c(0, 0))
})

test_that("no retries means no waits", {
  expect_length(search_trend_waits(60, 0), 0)
  expect_length(search_trend_waits(c(60, 180), -1), 0)
})

test_that("retry_delay is validated", {
  expect_error(search_trend_waits(-5, 2), "non-negative numbers")
  expect_error(search_trend_waits(NA_real_, 2), "non-negative numbers")
  expect_error(search_trend_waits(Inf, 2), "non-negative numbers")
  expect_error(search_trend_waits("60", 2), "non-negative numbers")
  expect_error(search_trend_waits(numeric(0), 2), "non-negative numbers")
})

test_that("only the rate limit honours the whole ladder", {
  waits <- c(60, 180, 300)

  expect_identical(search_trend_wait(waits, 1, rate_limited = TRUE), 60)
  expect_identical(search_trend_wait(waits, 2, rate_limited = TRUE), 180)
  expect_identical(search_trend_wait(waits, 3, rate_limited = TRUE), 300)
  # a query with no data will not fix itself, so do not wait minutes
  expect_identical(search_trend_wait(waits, 1, rate_limited = FALSE), 60)
  expect_identical(search_trend_wait(waits, 3, rate_limited = FALSE), 60)
  expect_identical(search_trend_wait(numeric(0), 1), 0)
})

test_that("search_trend() exposes a staggered retry_delay by default", {
  default <- eval(formals(search_trend)$retry_delay)

  expect_type(default, "double")
  expect_gte(length(default), 2)
  expect_true(all(default > 0))
  expect_true(all(diff(default) > 0))
  expect_identical(search_trend_waits(default, 2), default[1:2])
})

test_that("gprop defaults to web, like gtrendsR", {
  expect_identical(eval(formals(search_trend)$gprop)[1], "web")
  expect_identical(
    eval(formals(search_trend)$gprop),
    c("web", "news", "images", "froogle", "youtube")
  )
})

test_that("gprop is validated before any request", {
  expect_error(search_trend("PIX", geo = "BR", gprop = "shopping"), "gprop")
  expect_error(
    search_trend("PIX", geo = "BR", gprop = "shopping"),
    "web.*news.*images.*froogle.*youtube"
  )
})

test_that("search_trend_gprop() keeps match.arg semantics", {
  expect_identical(search_trend_gprop(c("web", "news", "images", "froogle", "youtube")), "web")
  expect_identical(search_trend_gprop("youtube"), "youtube")
  expect_identical(search_trend_gprop("new"), "news")
  expect_error(search_trend_gprop("video"), "'gprop' must be one of")
})

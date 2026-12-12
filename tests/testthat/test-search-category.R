test_that("search_category_url() encodes the term as one path segment", {
  expect_identical(
    search_category_url("capuccino"),
    "https://trends.google.com/trends/api/autocomplete/capuccino?hl=pt-BR&tz=0"
  )
  expect_identical(
    search_category_url("sao paulo", tz = tz_offset("America/Sao_Paulo")),
    "https://trends.google.com/trends/api/autocomplete/sao%20paulo?hl=pt-BR&tz=-180"
  )
  # reserved characters must not create extra path segments
  path <- sub("^.*/autocomplete/", "", search_category_url("AC/DC"))
  expect_false(grepl("/", path, fixed = TRUE))
  expect_match(search_category_url("AC/DC"), "AC%2FDC", fixed = TRUE)
  expect_match(search_category_url("café"), "caf%C3%A9", fixed = TRUE)
  expect_match(search_category_url("a&b"), "a%26b", fixed = TRUE)
  expect_identical(
    search_category_url("pix", lang = "en-US", tz = 0),
    "https://trends.google.com/trends/api/autocomplete/pix?hl=en-US&tz=0"
  )
})

test_that("search_category() accepts a time zone name", {
  # the offset is resolved before the request, so a bad zone fails offline
  expect_error(
    search_category("capuccino", tz = "Nowhere/City"),
    "not a known time zone"
  )
  expect_identical(tz_offset(tz = "America/Sao_Paulo"), -180L)
})

test_that("search_category() rejects empty terms before any request", {
  expect_error(search_category(""), "non-empty")
  expect_error(search_category("   "), "non-empty")
  expect_error(search_category(NA_character_), "non-empty")
})

test_that("tz_offset() converts Olson names to minutes east of UTC", {
  expect_identical(tz_offset(tz = "America/Sao_Paulo"), -180L)
  expect_identical(tz_offset(tz = "UTC"), 0L)
})

test_that("tz_offset() computes the offset at the given instant (DST)", {
  winter <- as.POSIXct("2024-01-15 12:00:00", tz = "UTC")
  summer <- as.POSIXct("2024-07-15 12:00:00", tz = "UTC")

  expect_identical(tz_offset("Europe/Lisbon", winter), 0L)
  expect_identical(tz_offset("Europe/Lisbon", summer), 60L)
})

test_that("tz_offset() passes numbers through", {
  expect_identical(tz_offset(tz = -180), -180L)
  expect_identical(tz_offset(tz = 180), 180L)
  expect_identical(tz_offset(tz = 0), 0L)
  expect_identical(tz_offset(tz = 330), 330L)
})

test_that("tz_offset() falls back to the system zone", {
  system_zone <- Sys.timezone()

  skip_if(
    length(system_zone) != 1 ||
      is.na(system_zone) ||
      !nzchar(system_zone) ||
      !system_zone %in% OlsonNames(),
    "system time zone is not an Olson name"
  )

  expect_identical(tz_offset(), tz_offset(tz = system_zone))
})

test_that("unknown time zones are rejected with suggestions", {
  expect_error(tz_offset(tz = "America/Sao_Paolo"), "not a known time zone")
  expect_error(tz_offset(tz = "America/Sao_Paolo"), "America/Sao_Paulo")
  expect_error(tz_offset(tz = "Mars/Olympus"), "OlsonNames")
  expect_error(tz_offset(tz = NA_character_), "single time zone name")
  expect_error(tz_offset(tz = c("UTC", "UTC")), "single time zone name")
  expect_error(tz_offset(tz = ""), "single time zone name")
})

test_that("tz_name() validates names and rejects numbers", {
  expect_identical(tz_name(NULL), "UTC")
  expect_identical(tz_name("America/Sao_Paulo"), "America/Sao_Paulo")
  expect_error(tz_name(180), "must be a time zone name, not a number")
  expect_error(tz_name("Nope/Nope"), "not a known time zone")
})

test_that("tz_display() keeps the instant and only changes the zone", {
  instant <- as.POSIXct("2024-01-15 12:00:00", tz = "UTC")

  converted <- tz_display(instant, "America/Sao_Paulo")

  expect_identical(as.numeric(converted), as.numeric(instant))
  expect_identical(attr(converted, "tzone"), "America/Sao_Paulo")
  expect_identical(format(converted, "%H:%M"), "09:00")
})

test_that("tz_display() leaves empty vectors alone", {
  empty <- as.POSIXct(numeric(0), origin = "1970-01-01", tz = "UTC")

  expect_length(tz_display(empty, "America/Sao_Paulo"), 0)
})

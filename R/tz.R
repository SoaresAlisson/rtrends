# Time zones -------------------------------------------------------------
#
# Google's `tz` parameter is a fixed offset in minutes east of UTC, while R
# (and users) work with Olson names, which carry daylight saving rules. The
# helpers below bridge the two without ever caching an offset: an offset is
# only meaningful for a given instant.

#' Offset of a time zone, in minutes east of UTC, at a given instant
#'
#' Accepts an Olson name (like "America/Sao_Paulo"), a number (returned as is,
#' so existing callers that already pass minutes keep working) or `NULL`
#' (the machine's time zone). Google's `tz` parameter wants minutes, so this is
#' the conversion used before building any request.
#'
#' @param tz Olson name, minutes east of UTC, or `NULL` for the system zone.
#' @param x instant at which the offset is computed. Daylight saving rules make
#'   the offset time dependent, so it is computed per call.
#'
#' @noRd
tz_offset <- function(tz = NULL, x = Sys.time()) {
  if (is.null(tz)) {
    tz <- tz_system_name()
  }

  if (is.numeric(tz)) {
    return(as.integer(tz))
  }

  tz <- tz_validate(tz)
  instant <- as.POSIXct(x, tz = "UTC")
  tz_offset_parse(format(instant, "%z", tz = tz), tz)
}

#' Validate an Olson time zone name
#' @noRd
tz_validate <- function(tz, arg = "tz") {
  if (length(tz) != 1 || is.na(tz) || !nzchar(trimws(tz))) {
    stop("'", arg, "' must be a single time zone name.", call. = FALSE)
  }

  if (tz %in% OlsonNames()) {
    return(tz)
  }

  suggestions <- utils::head(
    agrep(tz, OlsonNames(), max.distance = 0.25, value = TRUE),
    3
  )

  hint <- if (length(suggestions) > 0) {
    paste0(" Did you mean: ", paste0("\"", suggestions, "\"", collapse = ", "), "?")
  } else {
    ""
  }

  stop(
    "'", arg, "' is not a known time zone: \"", tz, "\".", hint,
    "\nUse OlsonNames() to list the valid names, ",
    "e.g. grep(\"Sao\", OlsonNames(), value = TRUE).",
    call. = FALSE
  )
}

#' Turn "+hhmm"/"-hhmm" into signed minutes
#' @noRd
tz_offset_parse <- function(value, tz) {
  if (length(value) != 1 || is.na(value) || !nzchar(value)) {
    stop(
      "Could not compute the UTC offset of \"", tz, "\".",
      call. = FALSE
    )
  }

  sign <- if (substr(value, 1, 1) == "-") -1L else 1L
  digits <- gsub("[^0-9]", "", value)

  if (nchar(digits) < 4) {
    stop(
      "Could not compute the UTC offset of \"", tz, "\" (got \"", value, "\").",
      call. = FALSE
    )
  }

  hours <- as.integer(substr(digits, 1, 2))
  minutes <- as.integer(substr(digits, 3, 4))

  sign * (hours * 60L + minutes)
}

#' Name of the system time zone, falling back to UTC
#' @noRd
tz_system_name <- function() {
  name <- Sys.timezone()

  if (length(name) == 1 && !is.na(name) && nzchar(name) && name %in% OlsonNames()) {
    return(name)
  }

  name <- Sys.getenv("TZ", unset = "")

  if (nzchar(name) && name %in% OlsonNames()) {
    return(name)
  }

  message("Could not determine the system time zone; using \"UTC\".")

  "UTC"
}

#' Validate a time zone name used to display timestamps
#'
#' Fixed offsets are rejected here: a POSIXct needs a named zone to be
#' formatted, and the `Etc/GMT` names that would represent an offset invert its
#' sign, which is more confusing than helpful.
#'
#' @noRd
tz_name <- function(tz = "UTC", arg = "tz") {
  if (is.null(tz)) {
    return("UTC")
  }

  if (is.numeric(tz)) {
    stop(
      "'", arg, "' must be a time zone name, not a number, when it is used to ",
      "display timestamps (Google's minute offsets are fine for requests, ",
      "not for formatting). Use a name from OlsonNames(), like ",
      "\"America/Sao_Paulo\".",
      call. = FALSE
    )
  }

  tz_validate(tz, arg)
}

#' Set the display time zone of a POSIXct vector, keeping the instant
#' @noRd
tz_display <- function(x, tz) {
  if (length(x) == 0) {
    return(x)
  }

  as.POSIXct(x, tz = tz)
}

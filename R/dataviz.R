#' plot timeseries barplot
#'
#' @description
#' plot timeseries barplot
#'
#' @param DF dataframe
#'
#' @export
g_bar <- function(DF, color = "purple", alpha = 0.5) {
  DF |>
    # dplyr::mutate(year = lubridate::year(date) |> as.character()) |>
    # tidyr::pivot_wider(names_from = "keyword", values_from = "hits") |>
    # ggplot2::ggplot(aes(x = date, y = hits, fill = year)) +
    ggplot2::ggplot(ggplot2::aes(
      x = date,
      y = hits,
      color = color,
      alpha = alpha
    )) +
    ggplot2::geom_col() +
    # geom_text(aes(label = Wielki.Reset), vjust = -0.5, size = 3) +
    # ggplot2::labs(x = "", y = "", size = "", fill = "Year", title = 'Google Trends data') +
    ggplot2::labs(
      x = "date",
      y = "hits",
      size = "",
      title = "Google Trends data"
    ) +
    ggplot2::theme(
      legend.key = element_blank(),
      axis.text.x = element_text(
        colour = "black",
        size = 10,
        face = "bold",
        angle = 90,
        vjust = 0.3,
        hjust = 1
      ),
      axis.text.y = element_text(colour = "black", face = "bold", size = 11),
      legend.position = "bottom"
    )
}


#' Add vertical line and/or text near it to comment the graph
#'
#' @description
#' Add vertical line and/or text near it
#'
#' @param ggp ggplot object
#' @param x_data date to add vertical line and text
#' @param color color of line and text
#' @param alpha alpha of line and text
#' @param linetype linetype of line
#' @param lab_txt text to add near line
#' @param angle_txt angle of text
#' @param size size of text
#' @param y_txt position of text in y axis
#' @param x_dist distance between line and text in x axis
#'
#'
#' @export
v_line <- function(
  x_data,
  color = "red",
  alpha = 0.9,
  lab_txt = "",
  angle_txt = 0,
  size = 8,
  alpha_txt = 0.7,
  y_dist = 40,
  x_dist = 20,
  add_line = FALSE,
  linetype = c("dotted", "dashed")[1]
) {
  list(
    ggplot2::annotate(
      "text",
      x = (as.Date(x_data) + x_dist),
      y = y_dist,
      label = lab_txt,
      angle = angle_txt,
      size = size,
      color = color,
      alpha = alpha_txt
    ),
    if (add_line) {
      ggplot2::geom_segment(
        x = as.Date(x_data),
        ggplot2::aes(
          y = 0,
          yend = 100,
          alpha = 0.9
        ),
        color = color,
        linetype = linetype
      )
    }
  )
}
# v_line <- function(ggp, x_data, color = "red", alpha = 0.9,
#                    linetype = c("dotted", "dashed")[1],
#                    lab_txt, angle_txt = 0, size = 8,
#                    y_txt = 40, x_dist = 20,
#                    alpha_txt = 0.7, add_line = FALSE) {
#
#   ggp <- ggp +
#     ggplot2::annotate("text",
#       x = (as.Date(x_data) + x_dist), y = y_txt,
#       label = lab_txt, angle = angle_txt, size = size, color = color, alpha = alpha_txt
#     )
#   if (add_line) {
#     ggp + ggplot2::geom_segment(x = as.Date(x_data), aes(
#       y = 0, yend = 100,
#       alpha = 0.9
#     ), color = color, linetype = linetype)
#   } else {
#     return(ggp)
#   }
# }

# TODO, usar o DF date_column ao inves de min e max date
#' generate date sequence to use with geom_rect
#'
#' @description
#' generate date sequence to use with geom_rect or geom_bg_dates().
#'
#'
#' @export
#'
date_seq <- function(
  DF = NA,
  seq_by = "month",
  color = "ligthgrey",
  date_col = "date",
  first_date = NA,
  last_date = NA
) {
  if (any(class(DF) %in% c("tbl_df", "tbl", "data.frame"))) {
    # Define the start and end dates
    date_vec <- DF[date_col] |> unlist()
    start_date <- min(date_vec, na.rm = TRUE)
    start_date <- paste(format(as.Date(start_date), "%Y-01"), "-01", sep = "")
    last_date <- max(date_vec, na.rm = TRUE)
  }

  # Generate a sequence of dates with all first days of months between the start and end months
  # date_sequence <- seq(from = start_month, to = end_month, by = seq_by)
  # date_sequence <- seq(from = start_date, to = last_date, by = seq_by)
  date_sequence <- seq(
    from = as.Date(start_date),
    to = as.Date(last_date),
    by = seq_by
  )

  df <- data.frame(date_sequence) |>
    dplyr::mutate(id = row_number(), is_pair = (id %% 2 == 0))
  pair_seq <- df |>
    dplyr::filter(is_pair) |>
    dplyr::pull(date_sequence)
  odd_seq <- df |>
    dplyr::filter(!is_pair) |>
    dplyr::pull(date_sequence)

  n_items <- min(length(pair_seq), length(odd_seq))

  data.frame(
    # xmin = as.Date(c('2023-03-01', '2023-07-01')),
    xmin = odd_seq[1:n_items],
    # xmax = as.Date(c('2023-05-01', '2023-09-01')),
    xmax = pair_seq,
    ymin = 0,
    ymax = 100,
    fill = rep(color, n_items)
  )
}

# date_seq("2024-02-10", "2024-12-03", seq_by = "month")

#' return the peaks of dataframe generated with tidy_interest_over_time
#'
#' @description
#' return the peaks of dataframe generated with tidy_interest_over_time, using
#' the index of the peak.
#'
#' @param DF dataframe generated with tidy_interest_over_time
#' @param idx index of peaks. E.g. idx = 1 returns the first peak, idx = 2
#' returns the second peak, etc.
#'
#' @export
#'
#' @examples
#' data("data_capuccino")
#' pix_IOTime <- data_capuccino |> interest_over_time()
#' peaks(pix_IOTime)
#' peaks(pix_IOTime, 1)
peaks <- function(DF, idx = NA) {
  DF <- DF |> dplyr::arrange(-hits)

  if (is.na(idx)) {
    DF |>
      # add number by peak order,
      dplyr::mutate(peak_nth = dplyr::row_number())
  } else {
    dplyr::slice(DF, idx) |> dplyr::pull(date)
  }
}


#' geom to color background by date
#'
#' @description
#' generate geom_rect to use with ggplot2
#'
#' @param date_df dataframe generated with date_seq()
#' @param alpha transparency
#'
#' @export
geom_bg_dates <- function(date_df, alpha = 0.15, fill = "lightgrey") {
  ggplot2::geom_rect(
    data = date_df,
    ggplot2::aes(
      xmin = xmin,
      xmax = xmax,
      ymin = ymin,
      ymax = ymax,
      fill = fill
    ),
    alpha = alpha,
    inherit.aes = FALSE,
    show.legend = FALSE
  )
}

#' Plot line and dots time series
#'
#' @description
#' plot line and dots time series
#'
#' @param df dataframe
#' @param color color. Default: "purple4"
#' @param line_size line size. Default: 1
#' @param dot_size dot size. Default: 1.5
#' @param alpha transparency. Default: 0.6
#'
#' @export
#'
#' @examples
#' data_capuccino |> interest_over_time() |> g_line()
g_line <- function(
  df,
  color = "purple4",
  line_size = 1,
  dot_size = 1.5,
  alpha = 0.6
) {
  years <- lubridate::year(df$date)
  x_min <- as.Date(c("2021-01-01", "2023-01-01", "2025-01-01"))
  color_vec <- rep("lightgray", length(x_min))

  # Define periods to highlight
  highlight_periods <- data.frame(
    # xmin = as.Date(c('2023-03-01', '2023-07-01')),
    xmin = x_min,
    # xmax = as.Date(c('2023-05-01', '2023-09-01')),
    # xmax = as.Date(c("2022-01-01", "2024-01-01", max(pix_IOTime$date))),
    xmax = as.Date(c("2022-01-01", "2024-01-01", max(df$date))),
    ymin = 0,
    ymax = 100,
    fill = color_vec
  )

  df |>
    ggplot2::ggplot(ggplot2::aes(x = date, y = hits, fill = keyword)) +
    ggplot2::geom_line(alpha = alpha, linewidth = line_size, color = color) +
    ggplot2::geom_point(alpha = alpha, size = dot_size, color = color) +
    ggplot2::geom_rect(
      data = highlight_periods,
      ggplot2::aes(
        xmin = xmin,
        xmax = xmax,
        ymin = ymin,
        ymax = ymax,
        fill = fill
      ),
      alpha = 0.15,
      inherit.aes = FALSE,
      na.rm = TRUE
    ) +
    # scale_fill_manual(values = c("lightblue", "lightgreen")) +
    ggplot2::scale_fill_manual(values = color_vec) +
    ggplot2::theme_minimal() +
    ggplot2::theme(legend.position = "none")
}

#' Plot line and dots time series
#'
#' @description
#' plot line and dots time series, as outputed by interest_over_time()
#'
#' @param DF dataframe
#' @param line_size line size. Default: 1.7
#' @param dot_size dot size. Default: 2.5
#' @param alpha transparency. Default: 1.3
#' @export
#'
#' @examples
#' data_capuccino |> interest_over_time() |> g_lines()
g_lines <- function(DF, line_size = 1.7, dot_size = 2.5, alpha = 1.3) {
  # Ensure data is a data frame
  if (!is.data.frame(DF) && !is.tbl(DF)) {
    stop("Input must be a data frame.")
  }

  # Background stripes by date. TODO
  dates <- DF$date
  min_date <- min(dates)
  # lubridate::year(min_date)
  max_date <- max(dates)
  # years <- lubridate::year()
  x_min <- as.Date(c("2025-01-01", "2025-02-01", "2025-03-01"))
  color_vec <- rep("lightgray", length(x_min))

  # Define periods to highlight
  highlight_periods <- data.frame(
    xmin = x_min,
    xmax = as.Date(c("2025-01-01", "2025-01-01", max(DF$date))),
    ymin = 0,
    ymax = 100,
    fill = color_vec
  )

  # column title = "title" or "keyword"
  col_title <- ifelse("title" %in% colnames(DF), "title", "keyword")

  DF |>
    dplyr::mutate(
      col_title = !!rlang::ensym(col_title)
    ) |>
    # ggplot2::ggplot(ggplot2::aes(x = date, y = hits)) +
    ggplot2::ggplot(ggplot2::aes(x = date, y = hits, fill = keyword)) +
    ggplot2::geom_line(
      alpha = alpha,
      linewidth = line_size,
      ggplot2::aes(color = col_title)
    ) +
    # ggplot2::geom_line(alpha = alpha , size = line_size, color= title )+
    # ggplot2::geom_line(alpha = alpha , size = line_size)
    # ggplot2::geom_line(alpha = alpha , size = line_size, fill = DF$keyword) +
    ggplot2::geom_point(
      alpha = alpha,
      size = dot_size,
      ggplot2::aes(color = col_title)
    ) +
    # ggplot2::geom_point(alpha = alpha , size = dot_size) +
    # ggplot2::geom_rect( data = highlight_periods,
    #   ggplot2::aes(
    #   xmin = xmin, xmax = xmax,
    #   ymin = ymin, ymax = ymax, fill = fill),
    # alpha = 0.15, inherit.aes = FALSE) +
    # scale_fill_manual(values = c("lightblue", "lightgreen")) +
    # ggplot2::scale_fill_manual(values = color_vec) +
    # ggplot2::scale_fill_manual(values = color_vec) +
    # ggplot2::scale_color_manual("o ") +
    ggplot2::theme_minimal() +
    # ggplot2::theme(legend.position = "none")
    ggplot2::theme(
      legend.position = "top",
      legend.title = ggplot2::element_blank()
    )
}

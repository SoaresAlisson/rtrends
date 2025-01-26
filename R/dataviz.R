g_bar <- function(DF) {
  DF
  tidyr::pivot_wider(names_from = "keyword", values_from = "hits") |>
    ggplot(aes(x = date, y = `Wielki Reset`, fill = year)) +
    geom_col() +
    # geom_text(aes(label = Wielki.Reset), vjust = -0.5, size = 3) +
    labs(x = "", y = "", size = "", fill = "Year", title = 'Google Trends data with "Great Reset" ("Wielki Reset") in polish') +
    theme(
      legend.key = element_blank(),
      axis.text.x = element_text(colour = "black", size = 10, face = "bold", angle = 90, vjust = 0.3, hjust = 1),
      axis.text.y = element_text(colour = "black", face = "bold", size = 11),
      legend.position = "bottom"
    )
}


#' Add vertical line and/or text near it
v_line <- function(ggp, x_data, color = "red", alpha = 0.9,
                   linetype = c("dotted", "dashed")[1],
                   lab_txt, angle_txt = 0, size = 8,
                   y_txt = 40, x_dist = 20,
                   alpha_txt = 0.7, add_line = FALSE) {
  ggp <- ggp +
    ggplot2::annotate("text",
      x = (as.Date(x_data) + x_dist), y = y_txt,
      label = lab_txt, angle = angle_txt, size = size, color = color, alpha = alpha_txt
    )
  if (add_line) {
    ggp + ggplot2::geom_segment(x = as.Date(x_data), aes(
      y = 0, yend = 100,
      alpha = 0.9
    ), color = color, linetype = linetype)
  } else {
    return(ggp)
  }
}

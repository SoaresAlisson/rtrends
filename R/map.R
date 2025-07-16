
#' plot world map
#'
#' @description
#' plot world map from gtrend data
#'
#' @param gtrend dataframe with gtrend data
#' @param text_legend if TRUE, add text legend
#'
#' @export
plot_map <- function( gtrend, text_legend = FALSE) {
  country_hits <- interest_by_country(gtrend)

  map_df <- left_join(country_hits , WorldData, by = join_by("location" == "name_en")) |>
    dplyr::rename(name = location) |>
    dplyr::select(name, hits, geometry)

   map_df |> 
    sf::st_as_sf() |>
    ggplot2::ggplot() +
    geom_sf(color = "white", aes(fill = hits)) +
    # { if text_legend  } + # TODO
    ggplot2::scale_fill_continuous(low = "thistle2", high = "darkred", guide = "colorbar") +
    # https://r-charts.com/spatial/maps-ggplot2/
    # geom_sf_label(aes(label = name), size = 2)
    # geom_text_repel(aes(label = name, geometry = geometry), stat = "sf_coordinates", size = 3) +
    ggplot2::theme_bw() +
    #theme_padrao +
    ggplot2::theme(
      legend.position = c(.09, .3),
      # legend.position = "top", 
      axis.text.x = element_blank(),
      axis.text.y = element_blank()
      # legend.title = element_text("hits")
    ) +
    # theme(legend.position = "bottom", , legend.title  = "hits") +
    ggplot2::labs(fill = "Hits", 
      # title = f('Googe Searches'), 
      title = f('Googe Searches for "{term}"'), 
      # x = "", y = "" 
    ) 
}

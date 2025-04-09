

#' plot world map
#'
#' @description
#' plot world map from gtrend data
#'
#' @param gtrend dataframe
#'
#' @export
plot_wmap <- function( gtrend) {

  map_df <- left_join(DF, WorldData, by = join_by("location" == "name_en")) |>
    dplyr::rename(name = location) |>
    dplyr::select(name, hits, geometry)

  worldmap <- map_df |> 
    sf::st_as_sf() |>
      ggplot2::ggplot() +
    geom_sf(color = "white", aes(fill = hits)) +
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
      title = f('Googe Searches for "{term}"'), 
      # x = "", y = "" 
    ) 
}

# Plotting the data

The package rtrends also comes with a function to plot the data. They
are all ggplot based, making it easier to customize using grammar of
graphics.

``` r
data("data_capuccino")
data_capuccino |> interest_over_time() |> g_line()
```

![](plotting_files/figure-html/plot-g-line-1.png)

With more parameters and customizations with ggplot2

``` r
data_capuccino |>
  interest_over_time() |>
  g_line(color = "darkblue", line_size = 2, dot_size = 2.5, alpha = 0.3) +
  # using normal ggplot functions
  ggplot2::labs(
    title = 'Searches in Google for "Capuccino"',
    x = "Years",
    y = "Hits: Relative Values (0 to 100)"
  )
```

![](plotting_files/figure-html/plot-g-line-2-1.png)

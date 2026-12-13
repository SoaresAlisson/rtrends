# Plot line and dots time series

plot line and dots time series

## Usage

``` r
g_line(df, color = "purple4", line_size = 1, dot_size = 1.5, alpha = 0.6)
```

## Arguments

- df:

  dataframe

- color:

  color. Default: "purple4"

- line_size:

  line size. Default: 1

- dot_size:

  dot size. Default: 1.5

- alpha:

  transparency. Default: 0.6

## Examples

``` r
data_capuccino |> interest_over_time() |> g_line()
```

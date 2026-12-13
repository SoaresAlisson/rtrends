# Plot line and dots time series

plot line and dots time series, as outputed by interest_over_time()

## Usage

``` r
g_lines(DF, line_size = 1.7, dot_size = 2.5, alpha = 1.3)
```

## Arguments

- DF:

  dataframe

- line_size:

  line size. Default: 1.7

- dot_size:

  dot size. Default: 2.5

- alpha:

  transparency. Default: 1.3

## Examples

``` r
data_capuccino |> interest_over_time() |> g_lines()
```

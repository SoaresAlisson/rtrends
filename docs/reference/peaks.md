# return the peaks of dataframe generated with tidy_interest_over_time

return the peaks of dataframe generated with tidy_interest_over_time,
using the index of the peak.

## Usage

``` r
peaks(DF, idx = NA)
```

## Arguments

- DF:

  dataframe generated with tidy_interest_over_time

- idx:

  index of peaks. E.g. idx = 1 returns the first peak, idx = 2 returns
  the second peak, etc.

## Examples

``` r
data("data_capuccino")
pix_IOTime <- data_capuccino |> interest_over_time()
peaks(pix_IOTime)
#> # A tibble: 262 × 8
#>    date        hits keyword   geo   time      gprop category peak_nth
#>    <date>     <dbl> <chr>     <chr> <chr>     <chr>    <int>    <int>
#>  1 2020-05-24   100 capuccino world today+5-y web          0        1
#>  2 2020-05-31    91 capuccino world today+5-y web          0        2
#>  3 2022-05-15    91 capuccino world today+5-y web          0        3
#>  4 2020-05-10    89 capuccino world today+5-y web          0        4
#>  5 2020-06-21    89 capuccino world today+5-y web          0        5
#>  6 2022-06-05    87 capuccino world today+5-y web          0        6
#>  7 2020-06-28    84 capuccino world today+5-y web          0        7
#>  8 2023-06-11    84 capuccino world today+5-y web          0        8
#>  9 2020-05-17    79 capuccino world today+5-y web          0        9
#> 10 2022-06-26    79 capuccino world today+5-y web          0       10
#> # ℹ 252 more rows
peaks(pix_IOTime, 1)
#> [1] "2020-05-24"
```

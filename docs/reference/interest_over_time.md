# prepare dataframe interest_over_time

transform list\$interest_over_time into tibble, with appropriate data
types.

## Usage

``` r
interest_over_time(search_list, less_one = NA)
```

## Arguments

- search_list:

  the search list from search_trend (or from gtrend)

- less_one:

  the value to replace "\<1". Default is NA

## Examples

``` r
data("data_capuccino") # loading an exemple of data returned from search_trend()
data_capuccino |> interest_over_time()
#> # A tibble: 262 × 7
#>    date        hits keyword   geo   time      gprop category
#>    <date>     <dbl> <chr>     <chr> <chr>     <chr>    <int>
#>  1 2020-05-24   100 capuccino world today+5-y web          0
#>  2 2020-05-31    91 capuccino world today+5-y web          0
#>  3 2022-05-15    91 capuccino world today+5-y web          0
#>  4 2020-05-10    89 capuccino world today+5-y web          0
#>  5 2020-06-21    89 capuccino world today+5-y web          0
#>  6 2022-06-05    87 capuccino world today+5-y web          0
#>  7 2020-06-28    84 capuccino world today+5-y web          0
#>  8 2023-06-11    84 capuccino world today+5-y web          0
#>  9 2020-05-17    79 capuccino world today+5-y web          0
#> 10 2022-06-26    79 capuccino world today+5-y web          0
#> # ℹ 252 more rows
```

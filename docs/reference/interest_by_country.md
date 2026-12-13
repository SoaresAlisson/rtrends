# interest_by_country in tibble

prepare dataframe interest_by_country

## Usage

``` r
interest_by_country(search_list)
```

## Arguments

- search_list:

  the search list from search_trend or gtrendsR::gtrends()

## Examples

``` r
data("data_capuccino") # loading an exemple of data returned from search_trend()
data_capuccino |> interest_by_country()
#> # A tibble: 250 × 5
#>    location            hits keyword   geo   gprop
#>    <chr>              <dbl> <chr>     <chr> <chr>
#>  1 Brazil               100 capuccino world web  
#>  2 Portugal              27 capuccino world web  
#>  3 Chile                 23 capuccino world web  
#>  4 Uruguay               21 capuccino world web  
#>  5 Peru                  20 capuccino world web  
#>  6 Paraguay              18 capuccino world web  
#>  7 Spain                 16 capuccino world web  
#>  8 Costa Rica            15 capuccino world web  
#>  9 Dominican Republic    15 capuccino world web  
#> 10 Panama                14 capuccino world web  
#> # ℹ 240 more rows
```

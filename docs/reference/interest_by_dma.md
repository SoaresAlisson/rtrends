# prepare dataframe interest_by_dma

prepare dataframe interest_by_dma

## Usage

``` r
interest_by_dma(search_list)
```

## Arguments

- search_list:

  the search list from search_trend or gtrendsR::gtrends()

## Examples

``` r
data("data_capuccino") # loading an exemple of data returned from search_trend()
data_capuccino |> interest_by_dma()
#> # A tibble: 306 × 5
#>    location             hits keyword   geo   gprop
#>    <chr>               <dbl> <chr>     <chr> <chr>
#>  1 Pyrénées-Orientales   100 capuccino world web  
#>  2 Hautes-Alpes           65 capuccino world web  
#>  3 Haute-Corse            64 capuccino world web  
#>  4 Indre-et-Loire         51 capuccino world web  
#>  5 Corse-du-Sud           47 capuccino world web  
#>  6 Seine-et-Marne         43 capuccino world web  
#>  7 Alpes-Maritimes        42 capuccino world web  
#>  8 Aube                   38 capuccino world web  
#>  9 Paris                  36 capuccino world web  
#> 10 Haute-Saône            36 capuccino world web  
#> # ℹ 296 more rows
```

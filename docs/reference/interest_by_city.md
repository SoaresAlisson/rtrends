# prepare dataframe interest_by_city

prepare dataframe interest_by_city

## Usage

``` r
interest_by_city(search_list)
```

## Arguments

- search_list:

  the search list from search_trend or gtrendsR::gtrends()

## Examples

``` r
data("data_capuccino") # loading an exemple of data returned from search_trend()
data_capuccino |> interest_by_city()
#> # A tibble: 200 × 5
#>    location       hits keyword   geo   gprop
#>    <chr>         <dbl> <chr>     <chr> <chr>
#>  1 Franca          100 capuccino world web  
#>  2 Borzęcin         NA capuccino world web  
#>  3 Szczurowa        NA capuccino world web  
#>  4 Jastarnia        NA capuccino world web  
#>  5 Bady Bassitt     NA capuccino world web  
#>  6 Viradouro        NA capuccino world web  
#>  7 Ilha Solteira    NA capuccino world web  
#>  8 Amambaí          NA capuccino world web  
#>  9 Barrinha         NA capuccino world web  
#> 10 Paranaíba        NA capuccino world web  
#> # ℹ 190 more rows
```

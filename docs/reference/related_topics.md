# related topics

extract related topics from list object from search_trend()

## Usage

``` r
related_topics(search_list)
```

## Arguments

- search_list:

  the search list from search_trend or gtrendsR::gtrends()

## Examples

``` r
data("data_capuccino") # loading an exemple of data returned from search_trend()
data_capuccino |> related_topics()
#> # A tibble: 1 × 2
#>   keyword   category
#>   <chr>     <chr>   
#> 1 capuccino 0       
```

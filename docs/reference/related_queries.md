# related queries

extract related topics from list object from search_trend()

## Usage

``` r
related_queries(search_list)
```

## Arguments

- search_list:

  the search list from search_trend or gtrendsR::gtrends()

## Examples

``` r
data("data_capuccino") # loading an exemple of data returned from search_trend()
data_capuccino |> related_queries()
#> Warning: The requested item "related_queries" do not contain any data.
```

# prepare dataframe interest_by_region

transform list\$interest_by_region into tibble, with appropriate data
types

## Usage

``` r
interest_by_region(search_list, clean = F)
```

## Arguments

- search_list:

  the search list from search_trend or gtrendsR::gtrends()

- clean:

  clean the location names, erasing "State of"

## Examples

``` r
data("data_capuccino") # loading an exemple of data returned from search_trend()
data_capuccino |> interest_by_region()
#> Warning: The requested item "interest_by_region" do not contain any data.
```

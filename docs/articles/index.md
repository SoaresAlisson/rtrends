# First steps: rtrends package

After installing the package:

``` r
library(rtrends)
```

Make a search

``` r
# live API call — run it in your console to get fresh results
data_capuccino <- search_trend("capuccino", geo = "BR")
```

``` r
# result displayed from the sample data shipped with the package (no API call):
# search_trend() returns an object like this data_capuccino example
# (here for the keyword "capuccino", since that is the saved sample)
typeof(data_capuccino)
```

    [1] "list"

``` r
data_capuccino |> interest_over_time()
```

    # A tibble: 262 × 7
       date        hits keyword   geo   time      gprop category
       <date>     <dbl> <chr>     <chr> <chr>     <chr>    <int>
     1 2020-05-24   100 capuccino world today+5-y web          0
     2 2020-05-31    91 capuccino world today+5-y web          0
     3 2022-05-15    91 capuccino world today+5-y web          0
     4 2020-05-10    89 capuccino world today+5-y web          0
     5 2020-06-21    89 capuccino world today+5-y web          0
     6 2022-06-05    87 capuccino world today+5-y web          0
     7 2020-06-28    84 capuccino world today+5-y web          0
     8 2023-06-11    84 capuccino world today+5-y web          0
     9 2020-05-17    79 capuccino world today+5-y web          0
    10 2022-06-26    79 capuccino world today+5-y web          0
    # ℹ 252 more rows

If the request fails,
[`search_trend()`](https://soaresalisson.github.io/rtrends/reference/search_trend.md)
retries and names the real cause: Google Trends limits how many requests
it accepts and answers the rest with `429`, which `gtrendsR` reports as
`widget$status_code == 200 is not TRUE`. The waits grow between
attempts, because a rate limit needs minutes to clear: the default
ladder is 1 min, 3 min, about 6 min and about 12 min.

``` r
# live API call — run it in your console to get fresh results;
# when the search succeeds, the result is the same object as above
# the default ladder: c(60, 180, 350, 750), the last value repeated
search_trend("PIX", geo = "BR", max_retries = 4)

# a flat wait, or your own ladder
search_trend("PIX", geo = "BR", retry_delay = 90)
search_trend("PIX", geo = "BR", retry_delay = c(60, 300))
```

ISO3166-2 country code

The next chapters cover time zones, searching by keywords and by
categories, plotting the data, and trending searches.

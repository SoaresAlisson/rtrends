# Turn the output of trending_now() into a tibble

Convert the object returned by
[`trending_now()`](https://soaresalisson.github.io/rtrends/reference/trending_now.md)
(or a payload saved with
[`saveRDS()`](https://rdrr.io/r/base/readRDS.html)) into a tibble with
one row per trending search.

The tibble has the columns `trend`, `search_volume`,
`search_volume_label`, `started`, `ended`, `category_id`, `category`,
`related_queries`, `explore_url`, `geo`, `period`, `source` and
`retrieved_at`.

`search_volume` is the number of searches, and `search_volume_label`
keeps the original label when the source provides one (the RSS feed
sends labels like `"200+"`, the page payload sends a number). Because
Google sometimes lists the same search twice, with different start times
and volumes, only the occurrence with the biggest volume is kept.

## Usage

``` r
tidy_trending(x, tz = NULL)
```

## Arguments

- x:

  an object returned by
  [`trending_now()`](https://soaresalisson.github.io/rtrends/reference/trending_now.md).

- tz:

  time zone used to display `started`, `ended` and `retrieved_at`, as an
  Olson name (`"America/Sao_Paulo"`). `NULL` (the default) uses the zone
  stored in `x` by
  [`trending_now()`](https://soaresalisson.github.io/rtrends/reference/trending_now.md),
  which is `"UTC"` unless another one was asked for. The instants are
  not changed, only how they print.

## Value

a [`tibble`](https://tibble.tidyverse.org/reference/tibble.html) sorted
by `search_volume`, in descending order.

## Examples

``` r
data("data_trending_br")
data_trending_br |> tidy_trending()
#> # A tibble: 290 × 13
#>    trend                   search_volume search_volume_label started            
#>    <chr>                           <dbl> <chr>               <dttm>             
#>  1 champions                      100000 NA                  2026-12-09 20:10:00
#>  2 liga dos campeões              100000 NA                  2026-12-09 20:30:00
#>  3 proximo jogo palmeiras         100000 NA                  2026-12-09 18:40:00
#>  4 real madrid                    100000 NA                  2026-12-09 20:00:00
#>  5 exército convoca reser…         50000 NA                  2026-12-10 01:10:00
#>  6 liverpool x porto               50000 NA                  2026-12-09 19:00:00
#>  7 borussia x inter                20000 NA                  2026-12-09 19:00:00
#>  8 calendário pis 2027             20000 NA                  2026-12-09 21:50:00
#>  9 clima extremo                   20000 NA                  2026-12-10 14:50:00
#> 10 danilo botafogo palmei…         20000 NA                  2026-12-10 11:40:00
#> # ℹ 280 more rows
#> # ℹ 9 more variables: ended <dttm>, category_id <chr>, category <chr>,
#> #   related_queries <list>, explore_url <chr>, geo <chr>, period <chr>,
#> #   source <chr>, retrieved_at <dttm>
```

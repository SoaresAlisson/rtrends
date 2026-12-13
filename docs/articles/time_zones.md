# Time zones

Searches accept a language and a time zone, both sent to Google. The
time zone is an Olson name, the same names R uses;
[`OlsonNames()`](https://rdrr.io/r/base/timezones.html) lists them.

``` r
library(rtrends)

OlsonNames() |>
  # restricting the total amount of results just to be displayed here in example
  head(10)
```

     [1] "Africa/Abidjan"     "Africa/Accra"       "Africa/Addis_Ababa"
     [4] "Africa/Algiers"     "Africa/Asmara"      "Africa/Asmera"
     [7] "Africa/Bamako"      "Africa/Bangui"      "Africa/Banjul"
    [10] "Africa/Bissau"     

``` r
# filtering by the name
grep(OlsonNames(), pattern = "ame.*Sao", ignore.case = TRUE, value = TRUE)
```

    [1] "America/Sao_Paulo"

Now we have the name of the time zone to be used.

``` r
# live API call — run it in your console to get fresh results
# in Brazilian Portuguese, bucketed for the Brazilian time zone

search_category("capuccino", tz = "America/Sao_Paulo")
```

    # A tibble: 5 × 3
      type             mid           title
      <chr>            <chr>         <chr>
    1 Bebida           /m/09702      Cappuccino
    2 Assunto          /g/11zy1cvn9y Bala Cappuccino Kopiko
    3 Assunto          /g/11p387yt6n BioTechUSA Biotech USA Biotech Hyper Mass 5000g
    4 Rapper alemão    /m/01p01c4    Capuccino
    5 Telefone celular /g/11np_j1wgh 1 PPG16-04 Capuccino Interior Paint with Primer

A name is safer than a number: Google’s `tz` is a fixed offset in
minutes east of UTC (Brazil is `-180`, so it is easy to get the sign
wrong), while a name follows the daylight saving rules of the zone.
Numbers are still accepted.

Trending searches are not requested with a time zone, but they accept
one for showing the dates in local time:

``` r
# live API call — run it in your console to get fresh results
data_trending_br <- trending_now(tz = "America/Sao_Paulo")

data_trending_br |> tidy_trending(tz = "America/Sao_Paulo")
```

    # A tibble: 290 × 13
       trend                   search_volume search_volume_label started
       <chr>                           <dbl> <chr>               <dttm>
     1 champions                      100000 <NA>                2026-12-09 20:10:00
     2 liga dos campeões              100000 <NA>                2026-12-09 20:30:00
     3 proximo jogo palmeiras         100000 <NA>                2026-12-09 18:40:00
     4 real madrid                    100000 <NA>                2026-12-09 20:00:00
     5 exército convoca reser…         50000 <NA>                2026-12-10 01:10:00
     6 liverpool x porto               50000 <NA>                2026-12-09 19:00:00
     7 borussia x inter                20000 <NA>                2026-12-09 19:00:00
     8 calendário pis 2027             20000 <NA>                2026-12-09 21:50:00
     9 clima extremo                   20000 <NA>                2026-12-10 14:50:00
    10 danilo botafogo palmei…         20000 <NA>                2026-12-10 11:40:00
    # ℹ 280 more rows
    # ℹ 9 more variables: ended <dttm>, category_id <chr>, category <chr>,
    #   related_queries <list>, explore_url <chr>, geo <chr>, period <chr>,
    #   source <chr>, retrieved_at <dttm>

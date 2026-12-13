# Trending topics

Besides searching for a term, you can ask what Google is showing as
trending in a country. A live search, for the last 24 hours (the default
window):
[`trending_now()`](https://soaresalisson.github.io/rtrends/reference/trending_now.md)
fetches the data and
[`tidy_trending()`](https://soaresalisson.github.io/rtrends/reference/tidy_trending.md)
turns it into a tibble.

``` r
# live API call — run it in your console to get fresh results
data_trending_br <- trending_now()
```

``` r
# live API call — run it in your console to get fresh results
trending <- data_trending_br |> tidy_trending()
# getting column names
names(trending)
```

     [1] "trend"               "search_volume"       "search_volume_label"
     [4] "started"             "ended"               "category_id"
     [7] "category"            "related_queries"     "explore_url"
    [10] "geo"                 "period"              "source"
    [13] "retrieved_at"       

``` r
# Viewing the tibble
trending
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

``` r
# result displayed from the sample data shipped with the package (no API call)
trending |> dplyr::select(trend, search_volume, category)
```

    # A tibble: 290 × 3
       trend                        search_volume category
       <chr>                                <dbl> <chr>
     1 champions                           100000 Esportes
     2 liga dos campeões                   100000 Esportes
     3 proximo jogo palmeiras              100000 Esportes
     4 real madrid                         100000 Esportes
     5 exército convoca reservistas         50000 Legislação e governo
     6 liverpool x porto                    50000 Esportes
     7 borussia x inter                     20000 Esportes
     8 calendário pis 2027                  20000 Legislação e governo
     9 clima extremo                        20000 Outra opção
    10 danilo botafogo palmeiras            20000 Esportes
    # ℹ 280 more rows

``` r
# Counting each category
trending |> dplyr::count(category, sort = TRUE)
```

    # A tibble: 14 × 2
       category                  n
       <chr>                 <int>
     1 Esportes                120
     2 Entretenimento           45
     3 Legislação e governo     38
     4 Outra opção              28
     5 Negócios e finanças      16
     6 Jogos                    14
     7 Clima                     7
     8 Política                  6
     9 Tecnologia                5
    10 Saúde                     4
    11 Empregos e educação       3
    12 Automóveis e veículos     2
    13 Compras                   1
    14 Hobbies e lazer           1

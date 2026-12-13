# Search using keywords

``` r
# live API call — run it in your console to get fresh results
data_capuccino <- search_trend("capuccino")
```

    [1] "list"

    List of 7
     $ interest_over_time :'data.frame':    262 obs. of  7 variables:
     $ interest_by_country:'data.frame':    250 obs. of  5 variables:
     $ interest_by_region : NULL
     $ interest_by_dma    :'data.frame':    306 obs. of  5 variables:
     $ interest_by_city   :'data.frame':    200 obs. of  5 variables:
     $ related_topics     :List of 2
      ..- attr(*, "dim")= int [1:2] 1 2
      ..- attr(*, "dimnames")=List of 2
     $ related_queries    : NULL
     - attr(*, "class")= chr [1:2] "gtrends" "list"

Looking the items of the sample data (list object). The function names
are exactly the same as the list items from search_trend()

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

``` r
data_capuccino |> interest_by_country()
```

    # A tibble: 250 × 5
       location            hits keyword   geo   gprop
       <chr>              <dbl> <chr>     <chr> <chr>
     1 Brazil               100 capuccino world web
     2 Portugal              27 capuccino world web
     3 Chile                 23 capuccino world web
     4 Uruguay               21 capuccino world web
     5 Peru                  20 capuccino world web
     6 Paraguay              18 capuccino world web
     7 Spain                 16 capuccino world web
     8 Costa Rica            15 capuccino world web
     9 Dominican Republic    15 capuccino world web
    10 Panama                14 capuccino world web
    # ℹ 240 more rows

``` r
data_capuccino |> interest_by_dma()
```

    # A tibble: 306 × 5
       location             hits keyword   geo   gprop
       <chr>               <dbl> <chr>     <chr> <chr>
     1 Pyrénées-Orientales   100 capuccino world web
     2 Hautes-Alpes           65 capuccino world web
     3 Haute-Corse            64 capuccino world web
     4 Indre-et-Loire         51 capuccino world web
     5 Corse-du-Sud           47 capuccino world web
     6 Seine-et-Marne         43 capuccino world web
     7 Alpes-Maritimes        42 capuccino world web
     8 Aube                   38 capuccino world web
     9 Paris                  36 capuccino world web
    10 Haute-Saône            36 capuccino world web
    # ℹ 296 more rows

``` r
data_capuccino |> interest_by_city()
```

    # A tibble: 200 × 5
       location       hits keyword   geo   gprop
       <chr>         <dbl> <chr>     <chr> <chr>
     1 Franca          100 capuccino world web
     2 Borzęcin         NA capuccino world web
     3 Szczurowa        NA capuccino world web
     4 Jastarnia        NA capuccino world web
     5 Bady Bassitt     NA capuccino world web
     6 Viradouro        NA capuccino world web
     7 Ilha Solteira    NA capuccino world web
     8 Amambaí          NA capuccino world web
     9 Barrinha         NA capuccino world web
    10 Paranaíba        NA capuccino world web
    # ℹ 190 more rows

``` r
data_capuccino |> related_topics()
```

    # A tibble: 1 × 2
      keyword   category
      <chr>     <chr>
    1 capuccino 0       

``` r
data_capuccino |> related_queries()
```

    Warning in stop_msg(item_name): The requested item "related_queries" do not
    contain any data.

``` r
data_capuccino |> interest_by_region()
```

    Warning in stop_msg(item_name): The requested item "interest_by_region" do not
    contain any data.

``` r
data_capuccino |> interest_by_region(clean = TRUE)
```

    Warning in stop_msg(item_name): The requested item "interest_by_region" do not
    contain any data.

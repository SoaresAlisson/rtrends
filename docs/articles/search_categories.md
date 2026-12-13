# Search using categories

It is possible to search using strings, but also search using
categories: you search by “things, not strings”. Searching by categories
allows capture orthographic variations of the same term, as well as
translations of the term into different languages.

It searches for categories without the need of an API key. The
categories follows the Google Knowledge Graph ID and returns mid
(Machine ID).

``` r
# live API call — run it in your console to get fresh results
category <- search_category("capuccino")
category
```

    # A tibble: 5 × 3
      type             mid           title
      <chr>            <chr>         <chr>
    1 Bebida           /m/09702      Cappuccino
    2 Assunto          /g/11zy1cvn9y Bala Cappuccino Kopiko
    3 Assunto          /g/11p387yt6n BioTechUSA Biotech USA Biotech Hyper Mass 5000g
    4 Rapper alemão    /m/01p01c4    Capuccino
    5 Telefone celular /g/11np_j1wgh 1 PPG16-04 Capuccino Interior Paint with Primer

The `mid` (Machine ID) is an **output** of
[`search_category()`](https://soaresalisson.github.io/rtrends/reference/search_category.md):
it is the “thing” you use as the `keyword` of
[`search_trend()`](https://soaresalisson.github.io/rtrends/reference/search_trend.md),
not an input of
[`search_category()`](https://soaresalisson.github.io/rtrends/reference/search_category.md).

``` r
# the mid is what you search: the entity ("thing"), not the string

search_trend(category$mid[1], geo = "BR")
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

The leading slash of the `mid` matters to Google: `/m/09702` is read as
an entity (the topic), while `m/09702` would be read as a literal search
for that text. To make that hard to get wrong,
[`search_trend()`](https://soaresalisson.github.io/rtrends/reference/search_trend.md)
accepts either form and adds the slash back:

``` r
# live API call — run it in your console; both calls return the same
# object as the search shown above
search_trend("m/09702", geo = "BR") # sent as "/m/09702"
search_trend("/m/09702", geo = "BR") # same search
```

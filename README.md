
<!-- README.md is generated from README.Rmd. Please edit that file -->

# rtrends

<!-- badges: start -->
<!-- badges: end -->

The package {rtrends} returns aggregated data from user searches in
Google and YouTube. The goal of rtrends is to capture data from Google
Trends and return it in tibble format, ready to use. It relies on
[gtrendsR](https://cran.r-project.org/web/packages/gtrendsR/), that
returns all data as pure text. The package rtrends makes life a little
easier, <!-- repeating the search in case of error, and  --> doing some
of the post processing. Rrends transform text columns into proper data
type (integers and dates) so is ready to use in tibble instead of
traditional data frame. It also comes with some ggplot2 based
visualization tools, so the user can customize it further.

## Installation

We will install development versions of the gtrendsR packages, instead
of the CRAN version, since the first has some bug fixes. To do so, we
can use at least two packages: `pak` or `devtools`. We advise to use
pak, but devtools also works.

First, install gtrendsR. We strongly recommend to use the development
version instead of that from CRAN. If you want to install the CRAN
version anyway, use:

``` r
# check if pak is already installed. If note, install it
if (!require('pak')) {
  install.packages('pak')
}
# and then install the desired package
pak::pkg_install("PMassicotte/gtrendsR")
```

And to install the development version

``` r
# check if pak is already installed. If note, install it
if (!require('devtools')) {
  install.packages('devtools')
}
# and then install the desired package
devtools::install_github("PMassicotte/gtrendsR")
```

Option 1: install using
[{pak}](https://pak.r-lib.org/reference/pkg_install.html) package

``` r
pak::pkg_install("SoaresAlisson/rtrends")
```

Option 2: using
[devtools](https://devtools.r-lib.org/reference/install.html)

``` r
# if not installed yet, install devtools first
# install.packages("devtools")
# and then install the desired package
devtools::install_github("SoaresAlisson/rtrends")
```

## Example

``` r
library(rtrends)
```

Searching for the keyword

``` r
# live API call — run it in your console to get fresh results
trend <- search_trend("capuccino")
trend |> interest_over_time()
```

    #> # A tibble: 262 × 7
    #>    date        hits keyword   geo   time      gprop category
    #>    <date>     <dbl> <chr>     <chr> <chr>     <chr>    <int>
    #>  1 2020-05-24   100 capuccino world today+5-y web          0
    #>  2 2020-05-31    91 capuccino world today+5-y web          0
    #>  3 2022-05-15    91 capuccino world today+5-y web          0
    #>  4 2020-05-10    89 capuccino world today+5-y web          0
    #>  5 2020-06-21    89 capuccino world today+5-y web          0
    #>  6 2022-06-05    87 capuccino world today+5-y web          0
    #>  7 2020-06-28    84 capuccino world today+5-y web          0
    #>  8 2023-06-11    84 capuccino world today+5-y web          0
    #>  9 2020-05-17    79 capuccino world today+5-y web          0
    #> 10 2022-06-26    79 capuccino world today+5-y web          0
    #> # ℹ 252 more rows

Retrieving the trending searches of a country

``` r
# live API call — run it in your console to get fresh results
trending_now(geo = "BR") |>
  tidy_trending()
```

    #> # A tibble: 290 × 13
    #>    trend                   search_volume search_volume_label started            
    #>    <chr>                           <dbl> <chr>               <dttm>             
    #>  1 champions                      100000 <NA>                2026-12-09 20:10:00
    #>  2 liga dos campeões              100000 <NA>                2026-12-09 20:30:00
    #>  3 proximo jogo palmeiras         100000 <NA>                2026-12-09 18:40:00
    #>  4 real madrid                    100000 <NA>                2026-12-09 20:00:00
    #>  5 exército convoca reser…         50000 <NA>                2026-12-10 01:10:00
    #>  6 liverpool x porto               50000 <NA>                2026-12-09 19:00:00
    #>  7 borussia x inter                20000 <NA>                2026-12-09 19:00:00
    #>  8 calendário pis 2027             20000 <NA>                2026-12-09 21:50:00
    #>  9 clima extremo                   20000 <NA>                2026-12-10 14:50:00
    #> 10 danilo botafogo palmei…         20000 <NA>                2026-12-10 11:40:00
    #> # ℹ 280 more rows
    #> # ℹ 9 more variables: ended <dttm>, category_id <chr>, category <chr>,
    #> #   related_queries <list>, explore_url <chr>, geo <chr>, period <chr>,
    #> #   source <chr>, retrieved_at <dttm>

<!-- Dados do youtube -->
<!-- Fizeram melhora no sistema de coleta em: -->
<!-- - 12/05/2022 -->
<!-- - 10/01/2023 -->

Check the vignettes of the package for more details:
[link](https://soaresalisson.github.io/rtrends/)

## Similar projects

- [gtrendsR](https://cran.r-project.org/web/packages/gtrendsR/). “An
  interface for retrieving and displaying the information returned
  online by Google Trends is provided.”
- [trendyy](https://cran.r-project.org/web/packages/trendyy/index.html).”trendyy
  is a package to provide a tidy interface to the gtrendsR package”. Is
  a very similar package to the rtrends, that I only discovered after
  rtrends was in a very advanced stage. But rtrends has many extra
  feartures, like search for categories, repeated search in case of non
  response from server, easy find of peak dates and some visualization
  tools.
- [gtrendshealth](https://cran.r-project.org/web/packages/gtrendshealth/index.html):
  “Connects to the ‘Google Trends for Health’”
- [globaltrends](https://cran.r-project.org/web/packages/globaltrends/index.html):
  “offers insights such as degree of internationalization of firms and
  organizations or dissemination of political, social, or technological
  trends across the globe or within single countries”.
- [PytrendsLongitudinalR](https://cran.r-project.org/web/packages/PytrendsLongitudinalR/index.html)
  “‘Google Trends’ provides cross-sectional and time-series data on
  searches, but lacks readily available longitudinal data. Researchers,
  who want to create longitudinal ‘Google Trends’ on their own, face
  practical challenges, such as normalized counts that make it difficult
  to combine cross-sectional and time-series data and limitations in
  data formats and timelines that limit data granularity over extended
  time periods. This package addresses these issues and enables
  researchers to generate longitudinal ‘Google Trends’ data. This
  package is built on ‘pytrends’, a Python library that acts as the
  unofficial ‘Google Trends API’ to collect ‘Google Trends’ data.”
- [gchartsmap](https://github.com/odeleongt/gchartsmap). “Access ‘Google
  Charts’ Map Data. This package connects to the ‘Google Charts’
  geographic data resources, allowing the user to download contents to
  use as a reference for related services like ‘Google Trends’.”

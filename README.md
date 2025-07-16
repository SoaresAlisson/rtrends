
<!-- README.md is generated from README.Rmd. Please edit that file -->

# rtrends

<!-- badges: start -->
<!-- badges: end -->

The package {rtrends} returns data from user searches in Google and
YouTube. The goal of rtrends is to capture data from Google Trends and
return it in tibble format, ready to use. It relies on
[gtrendsR](https://cran.r-project.org/web/packages/gtrendsR/), that
returns all data as pure text and rtrends makes life a little easier,
repeating the search in case of error, and doing some of the post
processing. Rrend format the integers anda dates so is ready to use, in
tibble instead of traditional data frame. It also comes with some
visualization tools, all based in ggplot2.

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
if (!require('pak')) install.packages('pak')
# and then install the desired package
pak::pkg_install("PMassicotte/gtrendsR")
```

And to install the development version

``` r
# check if pak is already installed. If note, install it
if (!require('devtools')) install.packages('devtools')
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
## basic example code
```

Searching for the keyword

``` r
trend <- search_trend("capuccino")
```

<!-- Dados do youtube -->
<!-- Fizeram melhora no sistema de coleta em: -->
<!-- - 12/05/2022 -->
<!-- - 10/01/2023 -->

Check the vignettes of the package

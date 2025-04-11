
<!-- README.md is generated from README.Rmd. Please edit that file -->

# tidytRend

<!-- badges: start -->
<!-- badges: end -->

The package {tidytRend} returns data from user searches in Google and
YouTube. The goal of tidytRend is to capture data from Google Trends and
return it in tibble format, ready to use. It relies on
[gtrendsR](https://cran.r-project.org/web/packages/gtrendsR/), that
returns all data as pure text and tidytRend does some of the post
processing. tidyTrend format the integers anda dates so is ready to use,
in tibble instead of traditional data frame.

## Installation

We will install development versions of the packages, istead of the CRAN
version, since the first has some bug fixes. To do so, we can use at
least two packages: `pak` or `devtools`. We advise to use pak, but
devtools also works. You can install the development version of codifyR
like so:

First, install gtrendsR. We strongly recommend to use the development
version instead of that from CRAN:

``` r
# check if pak is already installed. If note, install it
if (!require('pak')) install.packages('pak')
# and then install the desired package
pak::pkg_install("PMassicotte/gtrendsR")
```

``` r
# check if pak is already installed. If note, install it
if (!require('devtools')) install.packages('devtools')
# and then install the desired package
devtools::install_github("PMassicotte/gtrendsR")
```

Option 1: install using
[{pak}](https://pak.r-lib.org/reference/pkg_install.html) package

``` r
pak::pkg_install("SoaresAlisson/tidytRend")
```

Option 2: using
[devtools](https://devtools.r-lib.org/reference/install.html)

``` r
# if not installed yet, install devtools first
# install.packages("devtools")
# and then install the desired package
devtools::install_github("SoaresAlisson/tidytRend")
```

## Example

This is a basic example which shows you how to solve a common problem:

``` r
library(tidytRend)
## basic example code
```

<!-- Dados do youtube -->
<!-- Fizeram melhora no sistema de coleta em: -->
<!-- - 12/05/2022 -->
<!-- - 10/01/2023 -->

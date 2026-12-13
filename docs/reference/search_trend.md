# Search for trends in Google and YouTube

search for trends in Google or YouTube and get a tibble(datafame). If an
error occurs it tries again (3 attempts by default), waiting longer each
time, because the usual reason for a failure is Google's rate limit
(HTTP 429). See 'retry_delay' for the waits. To a better description of
the parameters, check
https://cran.r-project.org/web/packages/gtrendsR/gtrendsR.pdf

## Usage

``` r
search_trend(
  keyword,
  time = "all",
  geo = "all",
  gprop = c("web", "news", "images", "froogle", "youtube"),
  max_retries = 3,
  retry_delay = c(60, 180, 350, 750),
  ...,
  lang = NULL,
  tz = NULL
)
```

## Arguments

- keyword:

  the keyword(s) to be searched. Up to 5 keywords can be compared at
  once. A Knowledge Graph *mid* from \`search_category()\`
  (`"/m/09702"`, `"/g/11tsxv6qs9"`) searches the entity (the "thing"),
  not the string; it is accepted with or without the leading slash,
  because Google only treats the value as a topic when the slash is
  there (without it the value becomes a literal text search).

- time:

  the timespan. Default: "all", that is since 2004 until today.

- geo:

  the location: a two letter country code (`"BR"`), a region
  (`"CA-QC"`), a DMA (`"US-AL-630"`), or `"all"` (the default) for the
  whole world. Up to 5 locations can be combined; keywords and locations
  are paired position by position, and the shorter vector is recycled
  (`geo = c("CA", "US")` with one keyword compares the two countries,
  but with two keywords it compares each keyword in one country).

- gprop:

  the type of search: `"web"` (the default, like
  [`gtrendsR::gtrends()`](https://rdrr.io/pkg/gtrendsR/man/gtrends.html)),
  `"news"`, `"images"`, `"froogle"` (Google Shopping) or `"youtube"`.
  The default used to be `"froogle"`, which has no series for most
  topics: a mid like `"/m/02vhjq"` searches fine on the web but returns
  no data in Shopping.

- max_retries:

  the maximum number of retries

- retry_delay:

  seconds to wait before each retry. A single number is used for every
  retry; a vector is used in order, as a ladder, and the last value is
  repeated when there are more retries than values. The default,
  `c(60, 180, 350, 750)`, grows to about twelve minutes, because
  Google's rate limit usually needs minutes to clear. The full ladder is
  only used for the rate limit (HTTP 429): errors that waiting cannot
  fix, like a query with no data, are retried after the shortest wait.

- ...:

  further arguments for
  [`gtrendsR::gtrends()`](https://rdrr.io/pkg/gtrendsR/man/gtrends.html),
  like `category` or `low_search_volume`. They are passed as they are.

- lang:

  language of the search, like "pt-BR" or "en-US". It is sent to Google
  as `hl`, and changes the language of the returned labels.

- tz:

  time zone: an Olson name (`"America/Sao_Paulo"`) or the offset in
  minutes east of UTC. It is sent to Google as `tz` and affects how
  Google buckets the dates of the series. Left as `NULL`, nothing is
  sent and Google's default is used.

## Examples

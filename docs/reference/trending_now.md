# Search trending topics in Google Trends

Retrieve the searches that Google is currently showing on its [trending
page](https://trends.google.com/trending) for a country and time window.
The data is fetched from the same payload the page uses, so it includes
the search volume, when the trend started and ended, its category and
the related queries.

Three sources are tried, in this order: the internal `batchexecute` RPC,
the payload embedded in the trending page, and the public [RSS
feed](https://trends.google.com/trending/rss). The RSS feed is lossy (no
category and no related queries), so the returned object records which
source was used in `attr(x, "source")`.

At the time of writing the RPC answers with an empty payload and the
page payload is used; the RPC is still attempted first, once per
session.

The function returns the parsed payload, not a tibble. Use
[`tidy_trending()`](https://soaresalisson.github.io/rtrends/reference/tidy_trending.md)
to get a ready to use tibble.

## Usage

``` r
trending_now(
  geo = "BR",
  period = c("now", "4h", "48h", "7d"),
  lang = "pt-BR",
  max_retries = 3,
  retry_delay = 60,
  tz = "UTC"
)
```

## Arguments

- geo:

  the country to search, as a two letter code (`"BR"`, `"US"`...).
  Unlike
  [`search_trend()`](https://soaresalisson.github.io/rtrends/reference/search_trend.md),
  `"all"` is not accepted: trending searches are defined per country.

- period:

  the time window. One of `"now"` (last 24 hours, the default), `"4h"`,
  `"48h"` or `"7d"` (last seven days).

- lang:

  language of the request, like `"pt-BR"` or `"en-US"`. It also controls
  the language of the category names.

- max_retries:

  maximum number of attempts per source.

- retry_delay:

  seconds to wait between attempts.

- tz:

  time zone used to display the timestamps, as an Olson name
  (`"America/Sao_Paulo"`). The trending endpoints do not take a time
  zone, so it only affects how `started`/`ended` are printed by
  [`tidy_trending()`](https://soaresalisson.github.io/rtrends/reference/tidy_trending.md);
  the default keeps UTC.

## Value

a list with the parsed payload. Attributes: `geo`, `period`, `hours`,
`lang`, `tz`, `retrieved_at`, `source` (`"batchexecute"`, `"page"` or
`"rss"`) and `categories` (named vector of category ids and names, when
available).

## Examples

``` r
if (FALSE) { # \dontrun{
trending_now(geo = "BR")
trending_now(geo = "US", period = "7d", lang = "en-US")
trending_now(geo = "BR", tz = "America/Sao_Paulo") |> tidy_trending()
} # }
```

# Dataset: trending searches in Brazil, as returned by trending_now()

Example dataset for the trending searches feature. It was captured with
`trending_now(geo = "BR", period = "now")` and kept as returned by the
function, so
[`tidy_trending()`](https://soaresalisson.github.io/rtrends/reference/tidy_trending.md)
can be demonstrated without any request to Google.

## Usage

``` r
data_trending_br
```

## Format

\## A list object with the parsed trending payload:

- meta:

  `NULL`, as returned by Google.

- trends:

  a list of trends, one item per trending search, with the title, search
  volume, start/end date, category id and related queries.

Attributes: `geo`, `period`, `hours`, `lang`, `retrieved_at`, `source`
(`"page"`, `"batchexecute"` or `"rss"`) and `categories` (named vector
with the category ids and names read from the trending page).

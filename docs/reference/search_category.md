# search for the category of the term

@description function to search for the category of the searched term.
The results varies with the local of the search. The categories used are
Google Knowledge Graph ID.

## Usage

``` r
search_category(term, lang = "pt-BR", tz = NULL)
```

## Arguments

- term:

  term to be searched (a string, not a \`mid\`)

- lang:

  language, like "pt-BR", "en-US", "en", etc.

- tz:

  time zone: an Olson name (\`"America/Sao_Paulo"\`), the offset in
  minutes east of UTC, or \`NULL\` (the default) for the machine's time
  zone. Note that Brazil is \`-180\`; a name is safer than a number,
  because names carry the daylight saving rules of the zone.

## Value

dataframe with type, mid (Machine ID) and title. Zero rows when Google
finds no matching category.

Google's autocomplete endpoint answers HTTP 500 for some terms (it is a
server side failure of that endpoint, not of the url built here). Those
terms are reported with an informative error; search for them directly
with
[`search_trend()`](https://soaresalisson.github.io/rtrends/reference/search_trend.md),
which does not use autocomplete.

## Details

\`term\` is the text to autocomplete, not the \`mid\` returned by a
previous search. The \`mid\` (Machine ID) is an *output*: it is the
"thing" that you pass as the \`keyword\` of \[search_trend()\], so the
search follows the entity instead of the string.

## Examples

``` r
if (FALSE) { # \dontrun{
category <- search_category("Capuccino", tz = "America/Sao_Paulo")
category
# now search the category ("thing"), not the string
search_trend(category$mid[1], geo = "BR")
} # }
```

# Bonzi case-study article

A static article about Benjamin Bonzi's move from Challenger tennis to ATP main
draws. It presents the case's serve/return comparisons, reported changes and
unresolved evidence in a readable form. It uses HTML, CSS and self-hosted fonts,
with no JavaScript, package installation or build step.

## Start here

Read the [project overview](../README.md) for the research question and current
limits. The article is a local draft, not a published portfolio page.

**Only this README is included in the website directory on GitHub.** The article,
styles and fonts remain in the local research workspace. The preview command below
requires those files; it will not display the article from this snapshot alone.

## What's included

The local article contains:

- Five serve/return comparisons, with both periods labelled and exact counts
  available alongside the rates.
- A summary of seven paired count discrepancies from two source-conflicted matches.
- Brief attributed paraphrases of reported changes, with public source links.
- Visible sample-selection and source limitations, with further methods detail
  in expandable sections.

The local font record, `assets/fonts/source-pins.csv`, lists source locations,
exact copied bytes and SHA-256 checksums. Raw match/point data, captured pages,
film and browser caches are not part of the article package.

## Getting started

If you have the full local website files, run this from the Challenger repository:

```sh
python3 -m http.server 8318 --bind 127.0.0.1 --directory website
```

Open `http://127.0.0.1:8318/`. This serves only the website directory on your own
computer. Keep the research data outside that directory and stop the server with
Ctrl+C when finished. There is no watcher or deployment setup.

The article supports reading without JavaScript. Counts stack on mobile, links
connect the rates to their exact counts and back, and labelled scrollable tables
contain overflow at enlarged text sizes.

## Methods and limitations

The article uses the existing case report and aggregate evidence. It does not
recalculate the research or resolve the underlying source conflicts.

The seven-count audit summary is a selected explanation for local use. It does
not identify either source as correct, change the annual rates, or provide a raw
data download. The sample is nonrandom, uncertainty remains unestablished, and
point/pressure comparisons and film coding remain incomplete. The draft still
needs browser and content review.

## Data and license

Original code uses the repository's [MIT license](../LICENSE). Fonts retain their
separate SIL Open Font License notices. Research data and quoted or paraphrased
third-party material retain their own conditions and attribution requirements.

The local audit excerpt does not grant permission to release the underlying
match data or publish the article. Local-preview and noindex settings are not a
substitute for permission to distribute third-party material.

# Academic website

## Architecture

This is a lightweight Jekyll 3.10 website for GitHub Pages. There is no theme,
JavaScript framework, database, build-time scraping, or custom Jekyll plugin.
The original repository's apps are separate GitHub Pages project sites, not
folders in this repository. Never create routes that shadow `/ravan/` or
`/post-lattice-explorer/`.

- Root HTML files: page content and Jekyll front matter. HTML is intentional:
  rich text is kept with the page content. New prose can use Markdown.
- `_layouts/default.html`: shared document, photographic masthead, footer.
- `_layouts/redirect.html`, `b.d.tencate/`: explicit compatibility redirects for
  the UvA prefix retained by WordPress Relocate Site. Keep targets local, preserve
  query strings/fragments, and do not redirect arbitrary missing paths or apps.
- `_includes/navigation.html`, `_data/navigation.yml`: navigation and ordering.
- `_data/publications.yml`: one canonical, plain-data record per publication,
  keyed by a descriptive stable identifier. This is the only editable source
  of bibliographic information.
- `_data/publication_lists.yml`: ordered publication identifiers for `recent`
  and `llama`; `show_headings` derives section headings from each record.
- `_data/publication_types.yml`: the single mapping from descriptive `type`
  to tile abbreviation and accessible label.
- `_includes/publications.html`: list references, headings, and tiles.
- `_includes/publication-citation.html`: author/year, title, venue, details,
  document links, and award formatting.
- `_includes/publication-link.html`: escaped linked or plain field text.
- `assets/css/site.css`: all presentation; adjust the CSS variables first.
- `assets/js/navigation.js`: small progressive enhancement for persistent header/tab
  navigation; normal links are the fallback and application links are untouched.
- `assets/fonts/`: self-hosted Lato and Raleway; preserve their license files.
- `assets/images/`: portraits, masthead, research word cloud, and funding logo.
- `assets/documents/`: PDF downloads with stable filenames.
- `scripts/preview.sh`: isolated local preview/build setup using ignored `vendor/`.

## Design principles

Evolve the original academic site. Retain the header image, Lato body,
Raleway uppercase name, dark navigation with slash separators, blue links,
white background, compact lists, and narrow left-aligned text column.
Keep the five original navigation items and add Resources last. LLAMA and
Some old PDFs keep their existing routes without new main-menu items.
Do not add cards, marketing copy, a new hero, large whitespace, or a theme.
Use responsive wrapping and readable text; do not hide academic content.

## Content conventions

Honor requested content edits. Otherwise preserve curated wording, author
ordering, publication details, dates, links, and award annotations. Avoid
unsolicited rewrites or corrections based on outside sources.

Publication information must live in one place. Store each paper once in
`_data/publications.yml`; both pages reference the same record. Do not copy
records between lists or add per-list citation overrides. The owner explicitly
selected shared citations using the main list as canonical. List order remains
manual; never sort it automatically. Recent headings are derived from status
and year, so date edits do not require duplicated heading edits.

Use plain `authors`, numeric `year` (or null for an unknown forthcoming year),
`title`, `type`, and `venue` fields. Never embed a year in `authors`, or store
HTML, `lead_html`, `title_html`, or `details_html` in publication records.
Conference `venue` values omit the trailing year: the citation template adds
it from `year`. Store volume, issue, article number, pages, publisher, event,
and report number separately when relevant. `venue_url`, `publisher_url`, and
`report_url` link the corresponding field; `links` contains supplemental
`label`/`url` pairs. `annotations` contains plain `text` and optional `url`
for the preserved medal/award/highlight presentation. All venue italics,
title bolding, separators, and link markup belong in the citation template.

A record stores only its descriptive `type`: book, journal, conference,
chapter, report, preprint, or presentation. Derive Bk/Jn/Cf/Ch/TR and accessible
labels from `publication_types.yml`; never duplicate a marker on each paper.
Preprints under submission use plain bullets through the preprint type.
Retain the omitted short-presentation record with `omitted: true` and its
reason. Existing `anchors` are legacy fragment identifiers, not separate
citations; preserve them, and omit them for new records unless needed.

Tiles are square and styled centrally in CSS. Type colors: red journals,
blue proceedings, grey reports, amber-orange books, and chocolate-brown
chapters with cream lettering. Labels supplement color. Workshop conference
classifications remain flagged on their canonical records. The owner confirmed
that ten Cate–Kappé (2025), “Algebras for Deterministic Computation are Inherently
Incomplete” (POPL 2025 / PACMPL), is a conference publication; keep its type
`conference`, regardless of the archival venue. Preserve all remaining author
wording, venue spelling, URLs, and award labels. Whitespace, punctuation, and
italicization are standardized by the template as the owner authorized.

Only rewrite old-site internal links to corresponding local routes. The About
page's old GitHub landing-page link now leads to Resources. Keep the two
application URLs byte-for-byte unchanged. Never add a user-site 404 fallback
that would intercept these project sites.

## Verification and release

Run `./scripts/preview.sh --build` after changes and inspect the affected pages.
Check that publication references resolve, dates and type tiles are correct,
and local images/PDF links work. Compare desktop and narrow-screen layouts
when changing presentation. Refresh the browser after edits to clear the
navigation cache. HTTP access blocks and timeouts do not by themselves prove
that external links are broken.

Current Pages configuration: `main`, repository root, automatic branch build.
Keep `.nojekyll` absent. Generated build output, installed dependencies, and
local caches are ignored. Only push, merge, or deploy when explicitly requested;
a push to `main` triggers the live site's existing deployment.

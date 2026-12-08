# Balder ten Cate — academic website

A lightweight Jekyll academic website. Publication data, page content, shared
templates, and styling are maintained separately. Resources links to the
independently hosted applications.

## Preview locally

With Ruby installed, run from this directory:

```sh
./scripts/preview.sh
```

On the first run, this installs Bundler and the preview dependencies inside
the ignored `vendor/` folder. It does not change your system Ruby installation.
For a production build without starting the server, use
`./scripts/preview.sh --build`. If you already manage Ruby and Bundler, the
standard `bundle install` and `bundle exec jekyll serve` commands also work.

Open <http://127.0.0.1:4000/>. Stop the server with Ctrl+C. Jekyll watches the
source files and rebuilds on edits; restart it after changing `_config.yml`.
This builds locally and does not publish anything.

Jekyll 3.10 and jekyll-redirect-from 0.16.0 match GitHub Pages' branch builder.
`Gemfile.lock` records the preview dependencies. The ffi and public_suffix bounds also permit the
macOS system Ruby 2.6; a maintained Ruby installation is preferable for future
work. No Node installation or JavaScript build is required.

## Editing

- Change page content in `index.html`, `activities.html`, `students.html`,
  `resume.html`, `llama.html`, `pdfs.html`, and `software.html`.
- Change navigation in `_data/navigation.yml`.
- Add, edit, and reorder recent publications in `_data/publications.yml` alone.
- LLAMA is a frozen HTML archive in `llama.html`; publication data edits do not
  change its citations.
- Type-to-tile mapping is in `_data/publication_types.yml`; styling is in CSS.
- Adjust colors, typography, column widths, spacing, and mobile breakpoints
  centrally in `assets/css/site.css`.
- Edit the shared shell in `_layouts/default.html`.
- `assets/js/navigation.js` keeps the shared header in place when switching
  tabs. Normal page links remain the fallback. Refresh after content edits
  to clear the small in-memory page cache.
- Images are in `assets/images/`; PDF downloads are in `assets/documents/`.
- To add a Markdown page, create `name.md` with `layout: default`, `title`,
  and `permalink` in YAML front matter.

## Publication data

Each publication is defined once under a descriptive identifier:

```yaml
query-repairs:
  type: conference
  authors: B. ten Cate, Ph. Kolaitis, and C. Lutz
  year: 2025
  title: Query Repairs
  venue: Proceedings of ICDT
```

Insert a new record at the position where it should appear on Recent Publications.
Records render in their order in this file, without automatic sorting. Adding,
editing, or reordering a publication requires changing only `_data/publications.yml`.
Section headings are derived from each record's status and year; existing fragment
IDs are preserved. New records can omit `anchors` and use their descriptive key
as their fragment ID.

The LLAMA project's content, including all of its citations, is frozen as literal
HTML in `llama.html`. Changes to publication data and citation templates do not
alter it. Its shared site layout and CSS continue to apply. Any records that exist
only in that archive should be commented out in the YAML file.

The template adds `(2025)` after the authors, bolds the title, italicizes the
venue, and adds `2025` to a conference venue. There is no embedded HTML in the
data, and the year is not repeated in the author or venue field. A `type` of
`conference` automatically gives the blue Cf tile; it does not need `marker`
or `kind`. Venue italicization and citation punctuation are consistent across
all entries. Authors remain a plain string to preserve their curated order
and naming conventions.

Optional fields keep the remaining information explicit:

| Field | Purpose |
| --- | --- |
| `venue_url` | Link on the italic venue name |
| `volume`, `issue`, `article`, `pages` | Journal/proceedings bibliographic details |
| `event` | Conference name when an archival journal is the venue, e.g. POPL |
| `editors` | True when the listed authors are editors of a book |
| `publisher`, `publisher_url`, `venue_editors` | Book/chapter details |
| `report_number`, `report_url` | Technical-report identifier and its link |
| `links` | Supplemental `{label, url}` entries, e.g. an arxiv version or PDF |
| `annotations` | `{text, url}` entries for award/highlight labels; URL optional |
| `note`, `format` | Additional citation information, e.g. a column or extended abstract |
| `status` | `under-submission` or `forthcoming` when applicable |
| `omitted`, `omission_reason` | Preserve a source record while omitting its display |
| `anchors` | Existing page-fragment aliases, retained for compatibility |

Unknown forthcoming years are `null`. Under-submission records use type
`preprint` and ordinary bullets. Short presentations remain archived with
`omitted: true`. Tile colors are red for journals, blue for proceedings,
grey for reports, brown for chapters, and orange for books.

## GitHub Pages

GitHub Pages is configured to build **main → /(root)** with Jekyll 3.10.
No custom deployment workflow is required. Keep `.nojekyll` absent so Jekyll
processes the templates and data. A push to `main` triggers publication.

Commit the source pages, `_data/`, `_includes/`, `_layouts/`, `assets/`, the
configuration and dependency files, `scripts/preview.sh`, and the maintenance
documentation. Generated `_site/` output, local `vendor/` dependencies, and
preview caches are ignored and should not be committed.

The apps `/ravan/` and `/post-lattice-explorer/` belong to separate repositories;
they remain hosted independently. Do not add folders or fallback routes
that shadow those applications.

References: [Jekyll quickstart](https://jekyllrb.com/docs/),
[GitHub Pages dependency versions](https://pages.github.com/versions/).

## Old UvA address compatibility

WordPress’s whole-site redirect retains `/b.d.tencate/` in its destination.
Each root page declares its legacy URL in front matter, for example:

```yaml
redirect_from: /b.d.tencate/llama/
```

The GitHub Pages-supported `jekyll-redirect-from` plugin generates the redirect
pages during the build; there are no hand-maintained source files under
`b.d.tencate/`. Its version is pinned to GitHub Pages' supported 0.16.0 in the
Gemfile and enabled in `_config.yml`.

The shared `_layouts/redirect.html` uses the plugin's `page.redirect.to` value.
It keeps navigation on the same host, including during local preview, replaces
the history entry, and retains query strings and fragments. HTML refresh and
a visible link provide fallbacks. These are browser redirects served as static
pages, not HTTP 301 responses. Only the declared aliases redirect; missing URLs,
WordPress API paths, old uploaded files, and the independently hosted apps are
unaffected.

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
`./scripts/preview.sh --build`. Run `./scripts/preview.sh --check` for the converter
regression checks, site build, and local-link checks. If you already manage Ruby and Bundler, the
manual commands are `bundle install`, `bundle exec ruby scripts/render-publications.rb`,
and `bundle exec jekyll serve`.

Open <http://127.0.0.1:4000/>. Stop the server with Ctrl+C. The preview script watches
`publications.bib`, regenerates its HTML when it changes, and lets Jekyll rebuild
the page. A malformed bibliography edit reports an error and retains the last
good publication list. Restart preview after changing `_config.yml`.
This builds locally and does not publish anything.

Jekyll 3.10, jekyll-redirect-from 0.16.0, and BibTeX-Ruby 6.2 are locked in
`Gemfile.lock`. The ffi and public_suffix bounds also permit the
macOS system Ruby 2.6; a maintained Ruby installation is preferable for future
work. No Node installation or JavaScript build is required.

## Editing

- Change page content in `index.html`, `activities.html`, `students.html`,
  `resume.html`, `llama.html`, `pdfs.html`, and `software.html`.
- Change navigation in `_data/navigation.yml`.
- Add, edit, and reorder recent publications in `publications.bib` alone.
- LLAMA is a frozen HTML archive in `llama.html`; publication data edits do not
  change its citations.
- Publication formatting and type-to-tile mapping are in `scripts/render-publications.rb`;
  styling remains in CSS.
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

Edit **`publications.bib`** to add, change, or reorder a publication. Keep the
entries in the desired display order; the build does not sort them. For example:

```bibtex
@inproceedings{query-repairs,
  author = {B. ten Cate and Ph. Kolaitis and C. Lutz},
  title = {Query Repairs},
  year = {2025},
  booktitle = {Proceedings of ICDT},
  url = {https://doi.org/10.4230/LIPIcs.ICDT.2025.15},
  arxiv = {2501.11162},
}
```

Standard BibTeX name forms (`B. ten Cate` or `ten Cate, B.`), string macros,
cross-references, UTF-8, and LaTeX accents are supported. Author/editor order is
preserved and separators are formatted consistently. Citation keys must be
unique; they become the publication's HTML fragment ID, for example
`/publications/#query-repairs`. There is no separate `anchors` field.

`scripts/render-publications.rb` reads the BibTeX and writes HTML directly to
`_includes/generated-publications.html`. That include is regenerated, ignored by
Git, and never edited by hand. There is no YAML conversion or publication list.
Both the preview script and GitHub Actions run the generator before Jekyll.

Standard entry types determine the existing type tiles:

| BibTeX type | Display type |
| --- | --- |
| `@article` | Jn — journal |
| `@inproceedings` | Cf — conference |
| `@incollection`, `@inbook` | Ch — chapter |
| `@book`, `@proceedings` | Bk — book |
| `@techreport`, `@report` | TR — report |
| `@unpublished`, `@misc` | Plain bullet |

Use standard `journal`, `booktitle`, `publisher`, `editor`, `year`, `volume`,
`number`, `eid`, `pages`, `note`, `url`, and `doi` fields. `url` links the venue
(or the report number for a report); `doi` supplies a DOI link when `url` is
absent. For reports, `type` is the report label and `institution` is an optional
prefix, e.g. `institution = {ILLC}` and `type = {Technical Report}`.

The following optional fields preserve website-specific information:

| Field | Purpose |
| --- | --- |
| `status` | `under-submission` or `forthcoming`, determining the section heading |
| `arxiv` | arXiv identifier or full URL; alternatively use `archiveprefix = {arXiv}` and `eprint` |
| `pdf` | PDF URL, including a local `/assets/documents/...` path |
| `arxiv_label`, `pdf_label` | Override the supplemental link's label |
| `award`, `award_url` | Highlighted distinction and optional link |
| `publisher_url` | Publisher link on a chapter citation |
| `eventtitle` | Event name such as POPL, displayed with its year |
| `publication_type` | Explicit display classification when the BibTeX type differs |
| `format` | `extended-abstract` or `short-presentation` |
| `omitted`, `omission_reason` | Keep an archived entry without displaying it (`omitted = {true}`) |
| `classification_review` | Retained classification note; flags the rendered item for review |

For example, the POPL/PACMPL entry remains `@article` with
`publication_type = {conference}` to retain its confirmed Cf classification.
A forthcoming entry may omit `year`; otherwise supply a four-digit year.
Year/status headings, venue italics, bold titles, links, type tiles, and award
highlighting are generated automatically. A conference year is appended only
when it is not already in the venue name and there is no separate event name.

The LLAMA project's content and citations remain frozen HTML in `llama.html`.
Editing the BibTeX or the renderer does not change it.

## GitHub Pages

The source is built and published by `.github/workflows/pages.yml`.
**One-time setup:** in the repository's **Settings → Pages → Build and deployment**,
set **Source** to **GitHub Actions**. The former branch-based Jekyll builder cannot
run the BibTeX generation step.

After that, a push to `main` validates the bibliography, runs converter regression
checks, generates the HTML include, builds Jekyll, checks local links, and deploys
the finished site. Pull requests run the same checks without deploying. Invalid
BibTeX, duplicate citation keys, missing required publication fields, unsafe link
schemes, missing local targets, and builds that shadow the independent app routes
fail the workflow. External URL availability is not checked.

Commit the source pages, `publications.bib`, scripts, workflow, configuration,
dependency files, and maintenance documentation. Generated HTML, `_site/`, local
`vendor/` dependencies, and preview caches are ignored and should not be committed.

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

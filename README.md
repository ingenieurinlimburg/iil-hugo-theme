# iil-hugo-theme

Shared Hugo theme of the **Ingenieur in Limburg** course sites. It sits on top of the
[Relearn](https://github.com/McShelby/hugo-theme-relearn) theme, so every course gets the same look,
shortcodes and settings, and an update here reaches all courses.

Use this page when you:

1. [create a new site](#track-1-new-site), or
2. [convert an existing site](#track-2-existing-site-to-slim-down) that still carries its own copy of Relearn and its own `docs/` folder.

Then see [updating](#updating-and-releasing) and [troubleshooting](#troubleshooting). Moving a course to a
new theme version: [MIGRATING.md](MIGRATING.md).

## How it fits together

```text
course_xxx  ──imports──▶  iil-hugo-theme  ──imports──▶  hugo-theme-relearn
(content + identity)      (look, shortcodes, defaults)   (back bone)
```

| Lives in `iil-hugo-theme` (shared) | Lives in each course |
|---|---|
| `static/css/theme-iil.css`: colour tokens, layout and components | `content/` (the pages) |
| `layouts/shortcodes/*` (columns, card, choice, include_file …), `layouts/partials/*` | `static/images/favicon.png`, diagrams, and `static/img/logo.png` only if the course has its own finished logo |
| `i18n/en.toml`, `i18n/nl.toml`: text the theme shows to students | `hugo.toml`: `baseURL`, `title`, `canonifyURLs`, `locale`, theme import, `[markup]`, `[outputs]`, `[params.iil]` |
| `params` defaults (logo layout, `params.iil`) | A stylesheet with the course's own colours, and shortcodes for the course's own structure |
| The import of Relearn | `go.mod`, `go.sum` (pin the versions), `.github/workflows/hugo.yml`, `.gitignore`, `README.md` |

**What belongs where.** The theme only deals with formatting, colours and layout. Anything that gives a
course its structure (for example lab steps with previous/next navigation, interactive exercise pages or
answer boxes) belongs in that course, not here.

**Hugo takes only `params` from a theme.** Settings such as `baseURL`, `locale`, `[markup]` and `[outputs]`
are never merged from the theme, so each course sets them itself (see the template in Track 1).

**Conventions.** Everything staff work with is in English: shortcode names, parameters, CSS classes,
config keys and comments. Only text that students read is translated (see [Language](#language)).

Files a course puts in its own folder override the theme's files of the same path. Do not copy
`layouts/partials/custom-header.html` into a course: it would replace the theme's and the theme's
stylesheets would stop loading. Use `[params.iil] extraCSS` instead (see [Styling a course](#styling-a-course)).

Sites are **built and published on GitHub** (GitHub Actions to GitHub Pages). The generated site is
never committed.

### Requirements on your computer

- **Hugo extended**, version 0.166 or newer (Relearn needs it)
- **Go** (Hugo modules use it) and **Git**

### Requirements on GitHub

- The `iil-hugo-theme` repository must be **public** (the build runs without a login).
- In each course repository: *Settings, Pages, Build and deployment, Source* is set to **GitHub Actions**.

---

## Track 1: new site

1. **Create the repository** `course_xxx` in the `ingenieurinlimburg` organisation on GitHub (empty, no README), then:

   ```bash
   git clone git@github.com:ingenieurinlimburg/course_xxx.git
   cd course_xxx
   hugo new site . --force
   ```

2. **Replace `hugo.toml`** with:

   ```toml
   baseURL = 'https://ingenieurinlimburg.github.io/course_xxx/'
   title = 'Course XXX'
   canonifyURLs = true
   locale = 'en'                 # 'nl' for a Dutch course (see Language)

   [module]
     [[module.imports]]
       path = 'github.com/ingenieurinlimburg/iil-hugo-theme'

   [params.iil]
     acronym = 'xxx'             # written on the logo (see Logo); lab courses add: labSessions = true

   # Hugo does not take [markup] and [outputs] from a theme, so every course sets them.
   [markup]
     [markup.goldmark]
       [markup.goldmark.renderer]
         unsafe = true           # the shortcodes (columns, card, choice) produce HTML

   [outputs]                     # makes the print button work
     home = ['html', 'rss', 'print']
     page = ['html', 'rss', 'print']
     section = ['html', 'rss', 'print']
   ```

   For formulas and for `{.class}` attributes on headings and blocks, see [Maths and attributes](#maths-and-attributes-optional).

3. **Initialise the modules** (this creates `go.mod` and `go.sum`):

   ```bash
   hugo mod init github.com/ingenieurinlimburg/course_xxx
   hugo mod get github.com/ingenieurinlimburg/iil-hugo-theme@v0.1.0   # use the latest tag
   hugo mod tidy
   ```

4. **Logo and favicon.**

   * **Logo:** set the course acronym in `hugo.toml` (next step) and the theme writes it on its logo template, see [Logo](#logo). Only add your own `static/img/logo.png` if the course needs a different, finished logo (and then set no acronym).
   * **Favicon** (optional, the theme has a default): Relearn finds it in `static/images/`. A file of the same name replaces the theme's, and a course that supplies only an SVG gets it listed first, next to the theme's PNG.

   ```text
   static/images/favicon.png        # Relearn also accepts favicon.svg, favicon.ico and -light/-dark variants
   ```

5. **Remove the files `hugo new site` created** that the theme now provides: `archetypes/`, `layouts/`, `i18n/`, `assets/`, `data/` and `themes/` (empty folders, and `archetypes/default.md` if it is the same as the theme's).

6. **Add the first page**, `content/_index.md`:

   ```markdown
   +++
   title = 'Course XXX'
   math = true
   +++

   ## Welcome
   ```

   Each page that contains formulas needs `math = true` in its front matter. Sub-pages use `weight = 1, 2, …` to set the menu order.

7. **Add `.gitignore`:**

   ```text
   public/
   resources/
   .hugo_build.lock
   ```

8. **Add the build and deploy workflow**, `.github/workflows/hugo.yml`:

   ```yaml
   # Builds the Hugo site on every push and pull request (as a check),
   # and deploys it to GitHub Pages when the change is on main.
   name: Build and deploy site

   on:
     push:
     pull_request:
     workflow_dispatch:

   permissions:
     contents: read
     pages: write
     id-token: write

   concurrency:
     group: pages
     cancel-in-progress: false

   defaults:
     run:
       shell: bash

   jobs:
     build:
       runs-on: ubuntu-latest
       env:
         HUGO_ENVIRONMENT: production
       steps:
         - name: Check out repository
           uses: actions/checkout@v4

         - name: Set up Go (Hugo modules need it)
           uses: actions/setup-go@v5
           with:
             go-version-file: go.mod

         - name: Install Hugo (extended)
           uses: peaceiris/actions-hugo@v3
           with:
             hugo-version: "0.167.0"   # Relearn needs >= 0.166
             extended: true

         - name: Configure GitHub Pages
           id: pages
           uses: actions/configure-pages@v5

         - name: Build the site
           run: hugo --minify --baseURL "${{ steps.pages.outputs.base_url }}/"

         - name: Upload the site
           uses: actions/upload-pages-artifact@v3
           with:
             path: public

     deploy:
       if: github.ref == 'refs/heads/main' && github.event_name != 'pull_request'
       needs: build
       runs-on: ubuntu-latest
       environment:
         name: github-pages
         url: ${{ steps.deployment.outputs.page_url }}
       steps:
         - name: Deploy to GitHub Pages
           id: deployment
           uses: actions/deploy-pages@v4
   ```

   GitHub currently shows a harmless warning that some of these actions use Node.js 20. The build works.

9. **Preview locally:** `hugo server`, then open the address it prints (it includes `/course_xxx/`).

10. **Publish:**

    ```bash
    git add -A && git commit -m "first version" && git push
    ```

    Then set *Settings, Pages, Source* to **GitHub Actions** (once), and re-run the workflow if it failed at the Pages step. The `deploy` job only runs on `main`.

---

## Track 2: existing site to slim down

For a site that has its own `themes/hugo-theme-relearn` submodule, its own `layouts/`, and a `docs/` folder in the repository.

1. **Work on a branch and keep a baseline:**

   ```bash
   git switch -c slim-down
   hugo && cp -r docs /tmp/docs-before
   ls data assets i18n          # check what is in these folders before deleting
   ```

2. **Look for course-specific files first.** Compare `layouts/`, `static/css/`, `i18n/` and `archetypes/` with the ones in this theme. Anything that is *only* in the course (a special shortcode, extra CSS) stays in the course, or goes into the theme if all courses should have it.

3. **Remove the Relearn submodule properly:**

   ```bash
   git submodule deinit -f themes/hugo-theme-relearn
   git rm -f themes/hugo-theme-relearn
   rm -rf .git/modules/themes/hugo-theme-relearn
   git rm -f .gitmodules        # if it is still there
   ```

4. **Remove what the theme now provides** (after step 2):

   ```bash
   git rm -r layouts archetypes static/css
   rm -rf i18n assets data public resources .hugo_build.lock
   ```

5. **Shrink `hugo.toml`** to the course settings (see Track 1, step 2). Delete `theme = …`, `publishDir` and `[params.logo]` (the theme sets the logo layout). Keep `[markup]` and `[outputs]`: Hugo does not take those from the theme.

6. **Initialise the modules** (Track 1, step 3), and decide on the logo (keep an own finished `static/img/logo.png`, or delete it and set `acronym`, see [Logo](#logo)), and move an own favicon from `static/img/favicon.png` to `static/images/favicon.png`.

7. **Add `.gitignore`** (Track 1, step 7) and the **workflow** (Track 1, step 8). Make sure `docs` is not ignored away silently: `docs/` is no longer in the repository.

8. **Check locally** with `hugo server`: menu, colours, maths, solutions, diagrams and the print view. Optionally build once more and compare with `/tmp/docs-before`: only the stylesheet file names should differ.

9. **Remove the generated site from git:**

   ```bash
   git rm -r docs
   ```

10. **Commit, push and wait for the build.** Set *Settings, Pages, Source* to **GitHub Actions**. The `build` job on the branch must be green (the `deploy` job is skipped there, which is expected).

11. **Merge:**

    ```bash
    git switch main && git merge --ff-only slim-down && git push
    ```

    The run on `main` deploys the site. Open it once and check it.

---

## Styling a course

**The default look is the one of the course book:** a white page, blue as the main colour, a page title
with a blue line and a red line above it, red italic section headings (h2) and blue italic subsections (h3).
A course gets all of this without doing anything. The red is fixed on purpose, so that every course looks
alike; it is not a token.

The blue and the greys are a dozen `--IIL-*` tokens at the top of `static/css/theme-iil.css`. The theme maps
them onto Relearn's own variables once, so a course that really needs other colours changes only the tokens
it wants. The course's stylesheet, for example `static/css/my-course.css`:

```css
:root {
  --IIL-primary: rgba( 47, 107, 79, 1 );
  --IIL-primary-hover: rgba( 29, 74, 53, 1 );
}
```

and in the course's `hugo.toml` (paths are relative to `static/`):

```toml
[params.iil]
  extraCSS = ['css/my-course.css']
```

The extra stylesheets load after the theme's, so a plain `:root` rule is enough: no `!important` and no
repeated selectors. Rules for the course's own components (headings, lab pages, ...) go in the same file.

| Token | Used for |
|---|---|
| `--IIL-primary`, `--IIL-primary-hover` | links, active menu item, accents |
| `--IIL-on-primary` | text on a primary background |
| `--IIL-accent`, `--IIL-accent-hover` | search highlights |
| `--IIL-text`, `--IIL-muted` | body text and titles; captions |
| `--IIL-surface`, `--IIL-surface-strong` | menu background; active menu section and search box |
| `--IIL-line` | separators and borders |
| `--IIL-code-bg`, `--IIL-code-border` | inline code |

## Shortcodes

| Shortcode | What it does |
|---|---|
| `multiHcolumn` (or `multiHcolumnT`) with `column` | A row of top-aligned columns. Below 48 rem they stack. Both names behave the same. |
| `card` | Box with a title and an optional icon: `{{% card title="Needs" icon="toolbox" %}} … {{% /card %}}` |
| `choice` and `or` | Alternatives side by side with an "or" badge: `{{% choice %}} … {{% or %}} … {{% /choice %}}` |
| `include_file` | Shows a source file with its file name and a download link: `{{< include_file "static/code/demo.c" "c" >}}` (language defaults to `c`; the download link appears for files under `static/`) |
| `google` | The word "Google" in Google's colours, as a link |

`card`, `choice` and the columns write HTML and need `unsafe = true` in the course's `[markup]` (see the
template in Track 1). Use `card` inside a `column` to get cards of equal height.

**Image zoom.** Every image in the page content enlarges on click (Esc or a click closes it). Add the class
`no-zoom` to opt out. The label read out by screen readers for the enlarged image is English only for now.

## Logo

The theme's `static/img/logo.png` is a logo template: the Ingenieur in Limburg artwork with an empty top part.
A course puts its acronym on it with one setting:

```toml
[params.iil]
  acronym = 'soc'
```

The acronym is written in capitals in the empty top part, in the course's `--IIL-primary` colour, so a
course that changes its colour tokens gets a matching logo without any image work. The size follows the
width of the logo and shrinks for long acronyms. The text is drawn by CSS: it is not selectable, and the
site title under the logo carries the same information for screen readers.

* **Using the template:** set `acronym` and do **not** have a `static/img/logo.png` in the course.
* **Own finished logo:** keep `static/img/logo.png` in the course and leave `acronym` empty. The theme then
  shows that file untouched. (With both, the acronym would be written over the finished logo.)

## Example site

`exampleSite/` is a small course that uses every feature of the theme: headings, columns, figures, `card`,
`choice`/`or`, `include_file`, `google`, maths, the acronym logo and the lab folders. It has two jobs:

* **Showcase.** Each page shows one feature with the Markdown that produces it. Its `hugo.toml` is the
  reference for a course's `hugo.toml`. On `main` the site is published to GitHub Pages (English at the
  root, the Dutch build under `/nl/`). Set *Settings, Pages, Source* to **GitHub Actions** once for this.
* **Test.** The workflow `.github/workflows/example-site.yml` builds it on every push and pull request,
  in English and in Dutch (`hugo.nl.toml` only changes the locale, so a missing key in `nl.toml` shows up).
  Any Hugo warning fails the build, and a few `grep` checks confirm that the print output, the acronym, the
  lab divider and the shortcodes made it into the pages.

Run it locally from the theme folder:

```bash
cd exampleSite
hugo server                                  # English
hugo server --config hugo.toml,hugo.nl.toml  # Dutch interface texts
```

The example site uses the theme in the folder above it (`replace ... => ../` in its `go.mod`), so it always
shows the version you are editing. **When you add a shortcode or a parameter to the theme, add it to the
example site too.**

## Lecture and lab folders

Courses with lab sessions follow one convention: the lectures are in the folders `100`, `200`, … and the lab
that belongs to a chapter is in `150`, `250`, … (the folder number ends in `50`). A course that has labs
switches the menu divider on in its `hugo.toml`:

```toml
[params.iil]
  labSessions = true
```

The theme then draws a "Lab sessions" ("Labosessies" in a Dutch course) divider above the first `×50`
folder. Give the labs weights that place them after the lectures (for example lectures `weight: 10, 20, …`
and labs `weight: 1015, 1025, …`), because the divider goes above the first lab in menu order. Without the
setting there is no divider. A course can change the text by defining the key `iil-lab-sessions` in its own
`i18n/` folder.

## Language

Each course is in one language. Set `locale = 'en'` or `locale = 'nl'` in the course's `hugo.toml`:
Relearn's own texts (search box, menu labels) and the theme's texts follow it. The theme's texts live in
`i18n/en.toml` and `i18n/nl.toml`. A course can change one, or add its own, by defining the same key in
its own `i18n/<language>.toml`; shortcodes read them with `{{ i18n "key" }}`.

## Maths and attributes (optional)

Not part of the theme. A course that has formulas or wants `{.class}` on headings and blocks adds this to its
`[markup]` (taken from the ELSY course). Goldmark then leaves `$ … $` alone, and MathJax renders it on pages
with `math = true` in the front matter.

```toml
[markup]
  [markup.goldmark]
    [markup.goldmark.parser]
      [markup.goldmark.parser.attribute]
        block = true
    [markup.goldmark.extensions]
      [markup.goldmark.extensions.passthrough]
        enable = true
        [markup.goldmark.extensions.passthrough.delimiters]
          block = [['$$', '$$'], ['\[', '\]']]
          inline = [['$', '$'], ['\(', '\)']]
```

(Keep the `renderer` block from the template above in the same `[markup]`.)

## Versions

| Part | Version | Notes |
|---|---|---|
| Relearn | **9.3.0**, pinned (`v0.0.0-20261018210310-c7fa39d5462e`) | Do not upgrade yet: from 9.5 on the page container is `#R-main` instead of `#R-body-inner`, which breaks the theme's headings, figures and columns. Relearn's tags have no leading `v`, so Go shows 9.3.0 as a pseudo-version. |
| Hugo (extended) | **0.166 or newer**; the workflows use 0.167.0 | Tested with 0.167.0 and 0.171.0: identical output. |
| Go | any recent version | Hugo modules need it installed; the workflows take it from `go.mod`. |

**Update the theme in a course with `hugo mod get github.com/ingenieurinlimburg/iil-hugo-theme@vX.Y.Z`, and
never with `-u`.** The `-u` flag upgrades every module, Relearn included, to the newest version, and that
version is not supported yet. If it happened by accident, put Relearn back:

```bash
hugo mod get github.com/McShelby/hugo-theme-relearn@9.3.0
hugo mod tidy
```

The `go.mod` of a course lists the theme and Relearn; leave the Relearn line as it is.

## Updating and releasing

**Take in a Relearn update** (a deliberate piece of work, not routine). In the theme repository:

```bash
hugo mod get github.com/McShelby/hugo-theme-relearn@9.5.2   # a chosen Relearn tag, never -u
hugo mod tidy
cd exampleSite && hugo server                                # compare every page with the old look
```

Fix what differs (selectors, shortcodes), check a real course too, update the "Versions" table and the
comment in `go.mod`, then commit and tag a new version as below.

**Change the theme** (colours, shortcodes, shared settings): edit, commit, then tag a new version as above.

**Receive it in a course:**

```bash
hugo mod get github.com/ingenieurinlimburg/iil-hugo-theme@vX.Y.Z   # never -u, see "Versions"

hugo mod tidy
hugo mod graph        # should list iil-hugo-theme vX.Y.Z and Relearn

hugo server
git add go.mod go.sum && git commit -m "Update theme" && git push
```

A course only changes when you update it, so test a new version on one course first. If Go cannot find a brand-new tag yet, wait a few minutes (module proxy cache) or run the command with `GOPROXY=direct`.

To preview unreleased theme changes in a course without tagging, add a `replace` for the theme folder to the course's `go.mod` (`replace github.com/ingenieurinlimburg/iil-hugo-theme => ../iil-hugo-theme`) and remove it again before committing.

## Troubleshooting

| Message or symptom | Cause and fix |
|---|---|
| `Get Pages site failed … Not Found` (step *Configure GitHub Pages*) | Pages is not enabled. *Settings, Pages, Source*: **GitHub Actions**, then re-run the job. |
| `could not read Username for 'https://github.com'` when downloading modules | The theme repository is not public. Make it public. |
| Site builds but has the stock green Relearn look | The theme CSS did not load. Check `hugo mod graph` lists the theme and that the course has no `layouts/partials/custom-header.html` of its own (it replaces the theme's; delete it). Then hard-refresh the browser. |
| The acronym is not on the logo, or appears twice | Check that `acronym` is set under `[params.iil]`. If the course still has its own `static/img/logo.png`, delete it: it replaces the template, so the acronym is written over a finished logo. |
| No "Lab sessions" divider in the menu | Check that the course has `labSessions = true` under `[params.iil]` (not under plain `[params]`), that the lab folders are named `150`, `250`, … (ending in `50`), and that the labs come after the lectures in the menu. |
| The course's own colours are ignored | Check that the stylesheet is listed in `[params.iil] extraCSS` (path relative to `static/`) and that it overrides the `--IIL-*` tokens with a plain `:root { … }`, not Relearn's variables. |
| Formulas show as `$ … $` | Add `math = true` to the front matter of that page. |
| The look broke after `hugo mod get -u` (no coloured title lines, figures without border) | `-u` upgraded Relearn to a version the theme does not support yet. Run `hugo mod get github.com/McShelby/hugo-theme-relearn@9.3.0` and `hugo mod tidy`, and use `-u` never again (see "Versions"). |
| `unknown revision v0.1.1`, or `checksum mismatch … SECURITY ERROR` for `iil-hugo-theme@v0.1.1` | The course's `go.mod` names `v0.1.1`. An early README gave that number; an older `v0.1.1` was withdrawn, and `v0.1.1` now exists only as an alias of `v0.1.2`, so a `go.sum` from before no longer matches. Not an attack. Run `go mod edit -require=github.com/ingenieurinlimburg/iil-hugo-theme@v0.2.0`, then `hugo mod get github.com/ingenieurinlimburg/iil-hugo-theme@v0.2.0` and `hugo mod tidy`; the stale `go.sum` line disappears. |
| Hugo says the version is too old | Install Hugo extended 0.166 or newer, and keep the version in the workflow in step. |
| `hugo.toml` settings from the theme seem ignored | Hugo only takes `params` from a theme. `baseURL`, `title`, `canonifyURLs`, `publishDir`, `locale`, `[markup]` and `[outputs]` must be in the course. |
| Columns, cards or `choice` show nothing, or the build warns "Raw HTML omitted" | The course's `[markup.goldmark.renderer]` lacks `unsafe = true`. |
| No print button | The course's `hugo.toml` lacks the `[outputs]` block with `'print'`. |
| Warning "Node.js 20 is deprecated" in Actions | Harmless. Newer action versions remove it when you choose to update them. |

## Log

* **Unreleased:** theming clean-up
    * the default colours are now those of the course book (white page, blue, red and blue title lines, red italic h2, blue italic h3); the red is fixed and not a token
    * colours are `--IIL-*` tokens that a course overrides with a plain `:root` rule; extra stylesheets via `[params.iil] extraCSS`
    * generic layout from the ELSY course moved in: columns that stack on narrow screens, figures, larger logo
    * new shortcodes `card`, `choice` and `or`; `include_file` now shows a file-name bar and download link
    * `multiHcolumnT` now has CSS (it had none)
    * `i18n/en.toml` and `i18n/nl.toml` for the theme's own texts
    * the logo is a template: `[params.iil] acronym = 'soc'` writes the course acronym on it in the theme colour
    * favicon now handled by Relearn itself: the theme's own `favicon.html` partial is gone and the default moved from `static/img/favicon.png` to `static/images/favicon.png` (a course with its own favicon must move it too)
    * the hard-coded "Lab sessions" menu rule for `/150/` is now a setting: `[params.iil] labSessions = true` draws a translated divider above the first `×50` folder
    * Relearn stays pinned at 9.3.0 (9.5 renames the page container); new "Versions" section; the `-u` advice is gone
    * `exampleSite/` shows and tests every feature; GitHub Actions builds it in English and Dutch on every push
    * removed the dead commented-out CSS; added `.gitignore`
    * README: corrected that Hugo takes only `params` from a theme; added Styling, Shortcodes, Language and Maths sections
* **v0.1.2** (first written up as v0.1.1; a `v0.1.1` tag now exists as an alias of this version, never to be moved; an older, withdrawn v0.1.1 may still be recorded in the `go.sum` of some courses, see Troubleshooting): small ongoing updates
    * move math to individual courses
    * add scripts and css for zooming images on click to full screen
* **v0.1.0:** first version. Kempen green theme, shortcodes (`column`, `multiHcolumn`, `include_file`, `code_caption`, `google`), shared maths, print and logo settings, Relearn as module import.

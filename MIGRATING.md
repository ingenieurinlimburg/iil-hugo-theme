# Moving a course to a new theme version

This page is for the staff of a course (professors and TAs). It lists what to change in a course so that it
works with the new version of the theme. Each step says what you see if you skip it. The background is in
the [README](README.md).

**Before you start:** work on a branch (`git switch -c theme-update`), and look at the result locally with
`hugo server` before you push. Hugo extended 0.166 or newer and Go must be installed.

## Steps

### 1. Take the new theme version

```bash
hugo mod get github.com/ingenieurinlimburg/iil-hugo-theme@vX.Y.Z   # the version you were told to use
hugo mod tidy
git add go.mod go.sum
```

Use a version that exists as a tag on GitHub. *If skipped:* nothing changes; the course keeps the old theme.

### 2. Settings in `hugo.toml`

Hugo does not take `[markup]` and `[outputs]` from a theme, so every course sets them itself. Check that
your `hugo.toml` has the following, and add what is missing:

```toml
locale = 'en'                    # 'nl' for a Dutch course (not 'en-us')

[markup]
  [markup.goldmark]
    [markup.goldmark.renderer]
      unsafe = true              # needed by the theme's columns, cards and choice shortcodes

[outputs]                        # makes the print button work
  home = ['html', 'rss', 'print']
  page = ['html', 'rss', 'print']
  section = ['html', 'rss', 'print']
```

*If skipped:* there is no print button, and shortcodes that write HTML show nothing (the build warns
"Raw HTML omitted").

### 3. Acronym and logo

Every course shows the same logo, with its own acronym on it. In `hugo.toml`:

```toml
[params.iil]
  acronym = 'soc'                # your course's acronym
```

Then **delete the course's own `static/img/logo.png`**. The theme supplies the template, and your acronym is
written on it in the theme colour. *If skipped:* the acronym is written over your old, finished logo.
If your course really needs a different finished logo, keep `static/img/logo.png` and set no `acronym`.

### 4. Favicon

If the course has its own favicon, move it: `static/img/favicon.png` becomes `static/images/favicon.png`
(use `git mv`). *If skipped:* the browser tab shows the theme's default favicon instead of yours.

### 5. Lab sessions (only courses with labs)

The convention: lectures are in the folders `100`, `200`, … and the lab of a chapter in `150`, `250`, …
Give the labs weights that place them after the lectures. Then switch on the menu divider:

```toml
[params.iil]
  labSessions = true
```

If you had your own CSS for a "Lab sessions" heading, delete it. *If skipped:* the divider is missing from
the menu. (Courses without labs: do nothing.)

### 6. Remove your own copies of theme files

Delete these from the course if they exist; the theme now provides them:

* `layouts/partials/custom-header.html`: it replaces the theme's file, and the theme's stylesheets stop
  loading. To add a stylesheet of your own, list it instead: `[params.iil] extraCSS = ['css/my-course.css']`.
* `layouts/shortcodes/include_file.html`: the theme's version has the same name, arguments and behaviour,
  plus a file-name bar and a download link.
* Rules in your own CSS that repeat the theme's: stacking of columns on narrow screens, figure and caption
  styling, `multiHcolumn`/`column`.

*If skipped:* the course keeps its old copy and does not follow later theme changes.

### 7. Colours (only courses with their own colours)

Colours are a set of `--IIL-*` tokens. Replace long lists of Relearn variables in your stylesheet with the
tokens you want to change, in a plain rule:

```css
:root { --IIL-primary: rgba( 0, 64, 122, 1 ); --IIL-primary-hover: rgba( 0, 44, 85, 1 ); }
```

The list of tokens is in the README, section "Styling a course". *If skipped:* the old rules still work, but
the acronym on the logo, cards and other new parts use the theme's green.

### 8. Maths (only courses with formulas)

If your `hugo.toml` has maths delimiters, check the block delimiter. A frequent mistake is two backslashes
in the block delimiter. It must read:

```toml
block = [['$$', '$$'], ['\[', '\]']]
inline = [['$', '$'], ['\(', '\)']]
```

*If skipped:* nothing breaks as long as you only write `$$ … $$` and `$ … $`; `\[ … \]` would not render.

### 9. Check and publish

1. `hugo server`: look at the menu, the logo, a page with figures, a page with an included code file, and the
   print button.
2. Push the branch and wait for the build to turn green.
3. Merge to `main`; the run on `main` publishes the site.

## What changes by itself

You do not have to do anything for these, but you will notice them:

* Figures get a thin border and a light shadow, and are at most 28 rem high.
* A code file shown with `include_file` gets a bar with its file name and a download link.
* Columns stack on narrow screens, and the first element of a column starts at the top.

## Open points (remove before the release)

* **Logo size:** the sidebar logo is now 15 rem wide (it was ELSY's setting). Decide whether that is the
  standard for all courses, or a token with a smaller default. The acronym overlay needs the logo to keep an
  explicit width.
* **Release:** tag the new version (suggested `v0.2.0`, because the favicon path changes) and put its number
  in step 1. The earlier `v0.1.1` tag does not exist on GitHub.
* **ELSY only:** its own `kaart`, `keuze` and `of` shortcodes correspond to the theme's `card`, `choice` and
  `or` (parameter `titel` becomes `title`); its colours and `labo-*` shortcodes stay in the course.

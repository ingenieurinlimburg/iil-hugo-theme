# Moving a course to a new theme version

This page is for the staff of a course (professors and TAs). It lists what to change in a course so that it
works with the new version of the theme. Each step says what you see if you skip it. The background is in
the [README](README.md).

**Before you start:** work on a branch (`git switch -c theme-update`), and look at the result locally with
`hugo server` before you push. Hugo extended 0.166 or newer (tested with 0.167 and 0.171) and Go must be installed.

## Steps

### 1. Take the new theme version

Run these three commands, **in this order**, whatever version your course has now:

```bash
go mod edit -require=github.com/ingenieurinlimburg/iil-hugo-theme@v0.2.0
hugo mod get github.com/ingenieurinlimburg/iil-hugo-theme@v0.2.0
hugo mod tidy
git add go.mod go.sum
```

The first line only edits `go.mod` and needs no network. It must come first: some courses have `v0.1.1` in
`go.mod` (an early README gave that number). Without the first line, Hugo stops with `unknown revision v0.1.1`,
or, for a course that downloaded the older `v0.1.1` before, with `checksum mismatch … SECURITY ERROR`. That
message is not an attack: an older `v0.1.1` was withdrawn and replaced, and your `go.sum` still remembers the
old one. Moving to `v0.2.0` first avoids both, and `hugo mod tidy` removes the stale line from `go.sum`.

Always name the version, as above. **Never use `hugo mod get -u`**: it also upgrades Relearn to a version the
theme does not support yet and breaks the look (the fix is in the README, section "Versions").
*If skipped:* nothing changes; the course keeps the old theme.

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

The theme's default look is the course-book look: white page, blue main colour, red and blue lines under the
page title, red italic h2 and blue italic h3. **If your course already has this look (as ELSY does), delete
your own copies of these colours and heading rules.** The red is the same in all courses and cannot be
changed.

A course that needs a different main colour overrides the `--IIL-*` tokens in a plain rule:

```css
:root { --IIL-primary: rgba( 47, 107, 79, 1 ); --IIL-primary-hover: rgba( 29, 74, 53, 1 ); }
```

The list of tokens is in the README, section "Styling a course". *If skipped:* the old rules still work, but
your own colours and headings may clash with the theme's.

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
* The colours and headings are those of the course book (see step 7), and the sidebar logo is 15 rem wide.
* Columns stack on narrow screens, and the first element of a column starts at the top.

## Only for ELSY

ELSY's own `kaart`, `keuze` and `of` shortcodes correspond to the theme's `card`, `choice` and `or` (the
parameter `titel` becomes `title`). Its colours and heading rules are now the theme's defaults, so they can be
deleted; its `labo-*` shortcodes and styles stay in the course.

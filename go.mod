module github.com/ingenieurinlimburg/iil-hugo-theme

go 1.21

// Relearn 9.3.0. Relearn's tags have no leading "v", so Go shows the tag as a pseudo-version.
// Do NOT upgrade (no `hugo mod get -u`): Relearn 9.5 renamed the page container (#R-body-inner became
// #R-main) and the theme's CSS does not support that yet. See "Versions" in the README.
require github.com/McShelby/hugo-theme-relearn v0.0.0-20261018210310-c7fa39d5462e // indirect

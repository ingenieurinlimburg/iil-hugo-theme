module github.com/ingenieurinlimburg/iil-hugo-theme/exampleSite

go 1.21

// The example site always builds against the theme in the folder above it.
replace github.com/ingenieurinlimburg/iil-hugo-theme => ../

require github.com/ingenieurinlimburg/iil-hugo-theme v0.0.0

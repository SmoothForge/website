# SmoothForge website

The site uses Quarto Markdown. Run these commands from this directory to build the HTML in `_site/` and preview changes in a browser.

```sh
quarto render
quarto preview
```

This workstation has Quarto bundled with RStudio. If `quarto` is missing from your shell’s `PATH`, run the bundled executable directly.

```sh
/usr/lib/rstudio/resources/app/bin/quarto/bin/quarto preview
```

Edit the `.qmd` files for content, `_quarto.yml` for navigation and `styles.css` for site-wide styling. The workshop page is `events/interpretable-forecasting-2027/index.qmd`. Update its registration message when the booking URL is available. The source Word brief stays local and is excluded from the website build.

# ShinyCell (CReM fork)

A fork of [ShinyCell](https://github.com/SGDDNB/ShinyCell) (Ouyang et al.) maintained by
**Carlos Villacorta-Martin**. It keeps ShinyCell's functionality for building interactive
Shiny apps from single-cell data and adds nicer, configurable qualitative colour palettes
for categorical metadata.

## Install

```r
remotes::install_github("CReM-BU/ShinyCell_color")
```

## What's different in this fork

- **`palette` parameter** on `createConfig()` to pick the categorical colour scheme.
- **`scPalette(n, palette)`** helper returning `n` well-separated colours. The curated
  palettes are *prefix-stable* (adding a level appends a colour instead of recolouring the
  existing ones) and only interpolate once the palette is exhausted — unlike stock
  ShinyCell, which interpolated `brewer "Paired"` between its first and last colours.
- **`recolourConfig()`** to recolour an *existing* app in place: it rewrites only
  `sc1conf.rds` and never touches `ui.R` / `server.R` or the data.

## Colour palettes

Pass one of `"tableau"` (default), `"brewer"`, `"ggplot2"` or `"rainbow"`:

![Colour palette options](man/figures/palettes.png)

```r
scConf <- createConfig(seu, palette = "tableau")    # choose at build time

recolourConfig("path/to/app", palette = "rainbow")  # recolour an existing app
```

Everything else works exactly as in upstream ShinyCell (`createConfig()` → `makeShinyApp()`);
see the [original repository](https://github.com/SGDDNB/ShinyCell) for the full guide.

## Credit

Original package and method: John F. Ouyang —
[Ouyang et al., *Bioinformatics* (2021)](https://doi.org/10.1093/bioinformatics/btab209).
Please cite the original ShinyCell paper.

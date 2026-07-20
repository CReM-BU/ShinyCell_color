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

Pass one of `"tableau"` (default), `"brewer"`, `"ggplot2"`, `"rainbow"`, or `"ShinyCell"`
(the last reproduces the original ShinyCell colours, for anyone who wants to keep them):

![Colour palette options](man/figures/palettes.png)

```r
scConf <- createConfig(seu, palette = "tableau")    # choose at build time
```

## Recolouring an existing app (`recolourConfig`)

`recolourConfig()` restyles an **already-built** app without rebuilding it. It rewrites only
the colour column of the config (`sc1conf.rds`) — the expression data, metadata, `ui.R`, and
`server.R` are left untouched, because the app reads its categorical colours from the config
at run time.

```r
# Recolour an app in place (writes sc1conf.rds.bak first, then overwrites)
recolourConfig("path/to/app", palette = "tableau")

# Safer: write to a copy instead of overwriting
recolourConfig("path/to/app/sc1conf.rds", palette = "rainbow",
               out.path = "path/to/app/sc1conf_rainbow.rds")

# Only recolour selected variables
recolourConfig("path/to/app", palette = "brewer",
               meta.to.mod = c("seurat_clusters", "Phase"))

# Revert to the original ShinyCell colours
recolourConfig("path/to/app", palette = "ShinyCell")
```

`x` may be an app directory (it looks for `<shiny.prefix>conf.rds`, default prefix `sc1`), a
path to a `*conf.rds` file, or a config `data.table` (in which case the recoloured config is
returned and nothing is written). Restart the app to see the new colours. To undo an
in-place change, restore the `sc1conf.rds.bak` backup.

Everything else works exactly as in upstream ShinyCell (`createConfig()` → `makeShinyApp()`);
see the [original repository](https://github.com/SGDDNB/ShinyCell) for the full guide.

## Credit

Original package and method: John F. Ouyang —
[Ouyang et al., *Bioinformatics* (2021)](https://doi.org/10.1093/bioinformatics/btab209).
Please cite the original ShinyCell paper.

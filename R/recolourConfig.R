#' Recolour categorical metadata of an existing shinycell config / app
#'
#' Regenerate the qualitative colour palettes of the categorical metadata in an
#' \bold{existing} shinycell config, using \code{\link{scPalette}}. This lets you
#' recolour an already-generated / deployed Shiny app \emph{without} rebuilding
#' the object or regenerating any other file: only the \code{fCL} (colour)
#' column of the config is rewritten. The gene-expression files, metadata,
#' \code{ui.R} and \code{server.R} are never touched, because the app reads its
#' categorical colours from the config at runtime.
#'
#' Only categorical metadata (\code{grp == TRUE}) are recoloured. Continuous
#' metadata, dimension-reduction rows and single-level metadata (which use
#' \code{"black"}) are left unchanged. The factor levels, their order, display
#' labels, legend layout and defaults are all preserved - only the colours
#' change.
#'
#' @param x one of:
#'   \itemize{
#'     \item{a shinycell config \code{data.table} (as returned by
#'       \code{\link{createConfig}}) - the recoloured config is returned and
#'       nothing is written to disk;}
#'     \item{a path to a \code{*conf.rds} file;}
#'     \item{a path to an app directory containing \code{<shiny.prefix>conf.rds}
#'       (e.g. \code{"myApp"} -> \code{"myApp/sc1conf.rds"}).}
#'   }
#' @param palette qualitative palette passed to \code{\link{scPalette}}. One of
#'   \code{"tableau"} (default), \code{"brewer"}, \code{"ggplot2"},
#'   \code{"rainbow"} or \code{"ShinyCell"} (original ShinyCell colours).
#' @param meta.to.mod optional character vector restricting which metadata are
#'   recoloured. Entries may be actual column names (\code{ID}) or display names
#'   (\code{UI}). Default \code{NULL} recolours every categorical metadata.
#' @param shiny.prefix file prefix used when \code{x} is an app directory.
#'   Default \code{"sc1"}.
#' @param out.path optional output path for the rewritten \code{*conf.rds}. Only
#'   used when \code{x} is a path. Default \code{NULL} overwrites the input file
#'   in place.
#' @param backup if \code{TRUE} (default) and an existing \code{*conf.rds} file
#'   is about to be overwritten, first copy it to \code{<file>.bak}.
#'
#' @return If \code{x} is a \code{data.table}, the recoloured config
#'   \code{data.table}. If \code{x} is a path, the recoloured config is written
#'   to disk and returned invisibly.
#'
#' @author Carlos Villacorta-Martin
#'
#' @seealso \code{\link{scPalette}}, \code{\link{modColours}},
#'   \code{\link{createConfig}}
#'
#' @import data.table
#'
#' @examples
#' # Recolour a deployed app in place (writes sc1conf.rds.bak first)
#' \dontrun{
#' recolourConfig("path/to/myApp", palette = "tableau")
#'
#' # Recolour only two variables, to a copy
#' recolourConfig("path/to/myApp/sc1conf.rds",
#'                meta.to.mod = c("seurat_clusters", "Phase"),
#'                out.path = "path/to/myApp/sc1conf_tableau.rds")
#' }
#'
#' @export
recolourConfig <- function(x, palette = "tableau", meta.to.mod = NULL,
                           shiny.prefix = "sc1", out.path = NULL,
                           backup = TRUE){
  # Validate palette up front (single source of truth is scPalette / match.arg)
  palette = match.arg(palette, c("tableau", "brewer", "ggplot2", "rainbow",
                                 "ShinyCell"))

  # --- Resolve input to a config data.table (+ remember where to write) ---
  inPath = NULL
  if(is.character(x)){
    if(length(x) != 1){stop("x must be a single path or a config data.table")}
    if(dir.exists(x)){
      inPath = file.path(x, paste0(shiny.prefix, "conf.rds"))
      if(!file.exists(inPath)){
        stop("Could not find ", basename(inPath), " in directory: ", x)
      }
    } else if(file.exists(x)){
      inPath = x
    } else {
      stop("Path does not exist: ", x)
    }
    scConf = readRDS(inPath)
  } else if(data.table::is.data.table(x)){
    scConf = data.table::copy(x)
  } else {
    stop("x must be a config data.table or a path to a conf.rds / app directory")
  }

  if(!"fCL" %in% names(scConf) || !"grp" %in% names(scConf)){
    stop("x does not look like a shinycell config (missing fCL / grp columns)")
  }

  # --- Determine which metadata to recolour ---
  # Categorical metadata only (grp == TRUE with an existing colour palette).
  isCat = scConf$grp == TRUE & !is.na(scConf$fCL)
  targets = as.character(scConf$ID[isCat])

  if(!is.null(meta.to.mod)){
    keep = as.character(scConf$ID[isCat]) %in% meta.to.mod |
           as.character(scConf$UI[isCat])  %in% meta.to.mod
    targets = as.character(scConf$ID[isCat])[keep]
    notFound = setdiff(meta.to.mod, c(scConf$ID[isCat], scConf$UI[isCat]))
    if(length(notFound) > 0){
      warning("Not categorical / not found (skipped): ",
              paste(notFound, collapse = ", "))
    }
  }

  if(length(targets) == 0){
    warning("No categorical metadata to recolour; config returned unchanged.")
  }

  # --- Recolour each target: only the fCL column changes ---
  for(iMeta in targets){
    nLevels = length(strsplit(scConf[ID == iMeta]$fID, "\\|")[[1]])
    scConf = modColours(scConf, meta.to.mod = iMeta,
                        new.colours = scPalette(nLevels, palette = palette))
  }

  # --- Return or write ---
  if(is.null(inPath)){
    return(scConf)                      # data.table in -> data.table out
  }
  target = if(is.null(out.path)) inPath else out.path
  if(backup && file.exists(target)){
    file.copy(target, paste0(target, ".bak"), overwrite = TRUE)
  }
  saveRDS(scConf, file = target)
  message("Recoloured ", length(targets), " categorical metadata (",
          palette, ") -> ", target,
          if(backup && is.null(out.path)) paste0("  [backup: ",
                                                 basename(inPath), ".bak]") else "")
  invisible(scConf)
}

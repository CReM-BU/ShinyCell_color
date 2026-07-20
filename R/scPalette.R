#' Generate a qualitative colour palette for categorical metadata
#'
#' Return \code{n} aesthetically pleasant, well-separated colours for a
#' categorical metadata variable. For the curated palettes (\code{"tableau"},
#' \code{"brewer"}, \code{"rainbow"}) the colours are drawn as a \emph{prefix}
#' of an ordered pool, and only interpolated when \code{n} exceeds the pool
#' size. This has two advantages over the previous
#' \code{colorRampPalette(brewer.pal(12, "Paired"))(n)} approach:
#' \itemize{
#'   \item{it never anchors on the (often muddy) first/last palette colours and
#'     interpolates through the middle;}
#'   \item{it is \emph{prefix-stable} - adding one more level appends a new
#'     colour instead of recolouring the existing levels.}
#' }
#' The \code{"ggplot2"} and \code{"ShinyCell"} options are not prefix-stable
#' (every \code{n} recomputes all colours).
#'
#' @param n number of colours (levels) required. Must be >= 1.
#' @param palette which qualitative palette to use. One of:
#'   \itemize{
#'     \item{\code{"tableau"} (default)}: Tableau-20 (10 saturated hues, then
#'       10 lighter companions). Prefix-stable.
#'     \item{\code{"brewer"}}: a stack of ColorBrewer qualitative palettes
#'       (Set1 + Dark2 + Set2 + Paired + Set3, de-duplicated, ~30 colours).
#'       Prefix-stable.
#'     \item{\code{"rainbow"}}: a hand-ordered, slightly softened spectrum
#'       (red -> orange -> yellow -> green -> teal -> blue -> purple -> pink).
#'       Prefix-stable.
#'     \item{\code{"ggplot2"}}: ggplot2's default \code{scales::hue_pal} hues.
#'       Not prefix-stable.
#'     \item{\code{"ShinyCell"}}: the original ShinyCell behaviour,
#'       \code{colorRampPalette(brewer.pal(12, "Paired"))(n)}, provided to
#'       preserve the exact original colours. Not prefix-stable.
#'   }
#'
#' @return character vector of \code{n} hex colours
#'
#' @author John F. Ouyang, modified for cellxplorer
#'
#' @examples
#' scPalette(5)
#' scPalette(5, palette = "brewer")
#'
#' @export
scPalette <- function(n, palette = c("tableau", "brewer", "ggplot2", "rainbow",
                                     "ShinyCell")){
  palette = match.arg(palette)
  if(n < 1){stop("scPalette requires n >= 1")}

  # ggplot2 default: evenly spaced hues, handles any n directly (not prefix-based)
  if(palette == "ggplot2"){
    return(scales::hue_pal()(n))
  }

  # Original ShinyCell behaviour: interpolate brewer "Paired" first<->last.
  if(palette == "ShinyCell"){
    return(grDevices::colorRampPalette(RColorBrewer::brewer.pal(12, "Paired"))(n))
  }

  pool = switch(palette,
    # Tableau 20: 10 saturated hues first, then their 10 lighter companions.
    "tableau" = c("#4E79A7", "#F28E2B", "#59A14F", "#B6992D", "#499894",
                  "#E15759", "#79706E", "#D37295", "#B07AA1", "#9D7660",
                  "#A0CBE8", "#FFBE7D", "#8CD17D", "#F1CE63", "#86BCB6",
                  "#FF9D9A", "#BAB0AC", "#FABFD2", "#D4A6C8", "#D7B5A6"),

    # ColorBrewer qualitative stack (most to least punchy), de-duplicated.
    "brewer" = local({
      s = c(RColorBrewer::brewer.pal(9,  "Set1"),
            RColorBrewer::brewer.pal(8,  "Dark2"),
            RColorBrewer::brewer.pal(8,  "Set2"),
            RColorBrewer::brewer.pal(12, "Paired"),
            RColorBrewer::brewer.pal(12, "Set3"))
      s[!duplicated(s)]
    }),

    # Hand-ordered softened rainbow.
    "rainbow" = c("#E15759", "#F28E2B", "#EDC948", "#8CB369", "#59A14F",
                  "#4CB5AE", "#4E79A7", "#6B7FD7", "#9C6ADE", "#B07AA1",
                  "#D6699B", "#F599A8", "#B6992D", "#86BCB6", "#7C9EB2",
                  "#C08497", "#8DA75B", "#E4A36B", "#A78BC0", "#5FA8A0")
  )

  if(n <= length(pool)){
    pool[seq_len(n)]
  } else {
    # Only interpolate once we exhaust the curated palette.
    grDevices::colorRampPalette(pool)(n)
  }
}

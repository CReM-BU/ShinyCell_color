#' Generate a qualitative colour palette for categorical metadata
#'
#' Return \code{n} aesthetically pleasant, well-separated colours for a
#' categorical metadata variable. Colours are drawn as a \emph{prefix} of the
#' curated Tableau-20 palette (the 10 saturated Tableau hues first, then their
#' 10 lighter companions). Only when \code{n} exceeds the palette size are the
#' colours interpolated. This has two advantages over the previous
#' \code{colorRampPalette(brewer.pal(12, "Paired"))(n)} approach:
#' \itemize{
#'   \item{it never anchors on the (often muddy) first/last palette colours and
#'     interpolates through the middle;}
#'   \item{it is \emph{prefix-stable} — adding one more level appends a new
#'     colour instead of recolouring the existing levels.}
#' }
#'
#' @param n number of colours (levels) required. Must be >= 1.
#'
#' @return character vector of \code{n} hex colours
#'
#' @author John F. Ouyang, modified for cellxplorer
#'
#' @examples
#' scPalette(5)
#'
#' @export
scPalette <- function(n){
  if(n < 1){stop("scPalette requires n >= 1")}

  # Tableau 20: 10 saturated hues first, then their 10 lighter companions.
  # Ordering the saturated colours first means small n gets maximally
  # distinct, punchy colours before falling back to the lighter tints.
  pool <- c("#4E79A7", "#F28E2B", "#59A14F", "#B6992D", "#499894",
            "#E15759", "#79706E", "#D37295", "#B07AA1", "#9D7660",
            "#A0CBE8", "#FFBE7D", "#8CD17D", "#F1CE63", "#86BCB6",
            "#FF9D9A", "#BAB0AC", "#FABFD2", "#D4A6C8", "#D7B5A6")

  if(n <= length(pool)){
    pool[seq_len(n)]
  } else {
    # Only interpolate once we exhaust the curated palette.
    grDevices::colorRampPalette(pool)(n)
  }
}

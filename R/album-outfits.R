album_outfit_url <- paste0(
  "https://raw.githubusercontent.com/wjakethompson/taylor/main/",
  "data-raw/album-outfits/"
)

#' Outfit images for Taylor Swift's albums
#'
#' Find the image of an outfit associated with each of Taylor Swift's albums.
#' These are the images used by [geom_album_outfits()] and
#' [element_album_outfit()]. Use `album_outfit()` to include the images
#' elsewhere, such as in a table or an HTML document.
#'
#' @param album A vector of album names. Names are not case sensitive, and can
#'   be any of the names in [album_levels], a common alternative (e.g., `"TTPD"`
#'   or `"Red TV"`), or a name from [album_palettes] (e.g., `"speak_now_tv"`).
#' @param type The type of location to return. Either `"path"` (the default) for
#'   the path to an image file that is installed with the package, or `"url"`
#'   for the web address of a larger version of the same image.
#'
#' @details
#' All images are illustrations with a transparent background and the same
#' dimensions: 464 x 672 pixels for `type = "path"` and 927 x 1344 pixels for
#' `type = "url"`.
#'
#' The images are unofficial, and are not affiliated with or endorsed by Taylor
#' Swift.
#'
#' @return A character vector the same length as `album`. Albums that do not
#'   have an image are `NA`, with a warning.
#' @seealso [geom_album_outfits()] and [element_album_outfit()] for adding the
#'   images to a plot, and [gt_album_outfits()] for adding them to a table.
#' @export
#' @examples
#' album_outfit("Lover")
#'
#' album_outfit(c("evermore", "TTPD", "Red (Taylor's Version)"), type = "url")
album_outfit <- function(album, type = c("path", "url")) {
  type <- rlang::arg_match(type)

  key <- match_album_key(album)
  missing_album <- unique(as.character(album)[is.na(key) & !is.na(album)])
  if (length(missing_album) > 0) {
    cli::cli_warn(c(
      "No outfit image is available for {.val {missing_album}}.",
      i = "See {.code album_levels} for available albums."
    ))
  }

  # zero-length albums should have zero-length output
  if (length(key) == 0) {
    return(character())
  }

  file_name <- paste0(key, ".png")
  location <- switch(
    type,
    path = file.path(
      system.file("album-outfits", package = "taylor"),
      file_name
    ),
    url = paste0(album_outfit_url, file_name)
  )
  location[is.na(key)] <- NA_character_
  location
}

# Find the name used in `album_palettes` for any variation of an album's name
match_album_key <- function(album) {
  labels <- album_labels()
  album <- gsub("\u2019", "'", as.character(album), fixed = TRUE)
  labels$key[match(tolower(album), tolower(labels$name))]
}

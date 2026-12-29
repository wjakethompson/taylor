taylor_era_url <- paste0(
  "https://raw.githubusercontent.com/wjakethompson/taylor/main/",
  "data-raw/taylor-era/"
)

#' Images for each of Taylor Swift's eras
#'
#' Find an image that represents the era for each of Taylor Swift's albums.
#' These are the images used by [geom_taylor_era()] and
#' [element_taylor_era()]. Use `taylor_era_image()` to include the images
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
#' Each image is an illustration of an outfit from the era. All images have a
#' transparent background and the same dimensions: 464 x 672 pixels for
#' `type = "path"` and 927 x 1344 pixels for `type = "url"`.
#'
#' The images are unofficial, and are not affiliated with or endorsed by Taylor
#' Swift.
#'
#' @return A character vector the same length as `album`. Albums that do not
#'   have an image are `NA`, with a warning.
#' @seealso [geom_taylor_era()] and [element_taylor_era()] for adding the
#'   images to a plot, and [gt_taylor_era()] for adding them to a table.
#' @export
#' @examples
#' taylor_era_image("Lover")
#'
#' taylor_era_image(
#'   c("evermore", "TTPD", "Red (Taylor's Version)"),
#'   type = "url"
#' )
taylor_era_image <- function(album, type = c("path", "url")) {
  type <- rlang::arg_match(type)

  key <- match_album_key(album)
  missing_album <- unique(as.character(album)[is.na(key) & !is.na(album)])
  if (length(missing_album) > 0) {
    cli::cli_warn(c(
      "No image is available for {.val {missing_album}}.",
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
      system.file("taylor-era", package = "taylor"),
      file_name
    ),
    url = paste0(taylor_era_url, file_name)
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

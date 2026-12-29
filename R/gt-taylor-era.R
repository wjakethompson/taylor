#' Add Taylor Swift's eras to a gt table
#'
#' Replace the names of albums in a table made with
#' [gt](https://gt.rstudio.com) with an image that represents the era for
#' each album.
#'
#' @param gt_object A table created with [gt::gt()].
#' @param columns The columns that contain the names of albums. Can be anything
#'   accepted by the `columns` argument of [gt::cells_body()]. Ignored if
#'   `locations` is specified.
#' @param height The height of the images, in pixels.
#' @param locations The cells that contain the names of albums, for replacing
#'   names outside of the body of the table. A location function from gt, or a
#'   list of them (e.g., [gt::cells_stub()], [gt::cells_column_labels()], or
#'   [gt::cells_row_groups()]).
#' @param type How images should be added to the table. Either `"path"` (the
#'   default) to embed the images that are installed with the package, or
#'   `"url"` to link to larger versions that are hosted online.
#'
#' @details
#' Names are matched to albums using the names accepted by [taylor_era()].
#' Text that does not match an album is not changed, with a warning. Missing
#' values are also not changed. The name that is replaced is used as the
#' alternative text for the image, so that the table is still accessible to
#' those using a screen reader.
#'
#' With `type = "path"`, the table does not need an internet connection, but
#' each image adds up to 100 KB to the size of an HTML document, every time it
#' appears. For tables that repeat the same albums many times, `type = "url"`
#' will result in a much smaller file.
#'
#' Images are only supported for HTML tables. This includes tables that are
#' saved as an image with [gt::gtsave()].
#'
#' @return An object of class `gt_tbl`.
#' @seealso [geom_taylor_era()] and [element_taylor_era()] for adding the
#'   images to a plot.
#' @export
#' @examplesIf rlang::is_installed("gt")
#' ratings <- subset(
#'   taylor_albums,
#'   metacritic_score >= 85,
#'   select = c(album_name, metacritic_score)
#' )
#'
#' gt::gt(ratings) |>
#'   gt_taylor_era(columns = album_name)
#'
#' # use `locations` to replace names in other parts of the table
#' gt::gt(ratings, rowname_col = "album_name") |>
#'   gt_taylor_era(locations = gt::cells_stub(), height = 80)
gt_taylor_era <- function(
  gt_object,
  columns,
  height = 60,
  locations = NULL,
  type = c("path", "url")
) {
  rlang::check_installed("gt", "to add images of each era to a table.")
  type <- rlang::arg_match(type)

  if (is.null(locations)) {
    rlang::check_required(columns)
    locations <- gt::cells_body(columns = {{ columns }})
  }
  if (inherits(locations, "location_cells")) {
    locations <- list(locations)
  }

  for (location in locations) {
    gt_object <- add_era_images(
      gt_object,
      location,
      height = height,
      type = type
    )
  }
  gt_object
}

add_era_images <- function(gt_object, location, height, type) {
  # `text_transform()` escapes any HTML that is added to column labels
  if (inherits(location, "cells_column_labels")) {
    return(gt::cols_label_with(
      gt_object,
      columns = !!location$columns,
      fn = function(x) era_labels(x, height = height, type = type)[[1]]
    ))
  }

  # Labels for row groups are a list, and are escaped unless marked as HTML
  replace_names <- if (inherits(location, "cells_row_groups")) {
    era_labels
  } else {
    era_html
  }
  gt::text_transform(
    gt_object,
    locations = location,
    fn = function(x) replace_names(x, height = height, type = type)
  )
}

# Replace album names with <img> tags
era_html <- function(x, height, type) {
  # gt converts missing values to text
  album <- x
  album[album %in% "NA"] <- NA_character_

  era <- taylor_era(album, type = type)
  has_image <- !is.na(era)

  add_image <- switch(type, path = gt::local_image, url = gt::web_image)
  x[has_image] <- vapply(
    which(has_image),
    function(i) {
      image <- as.character(add_image(era[i], height = height))
      # Only album names have an image, so there is nothing to escape
      alt_text <- paste0("<img alt=\"", x[i], "\" ")
      sub("<img ", alt_text, image, fixed = TRUE)
    },
    character(1)
  )
  x
}

# Replace album names with a list of labels, where images are marked as HTML
era_labels <- function(x, height, type) {
  x <- as.character(unlist(x))
  labels <- era_html(x, height = height, type = type)
  is_image <- !is.na(x) & labels != x
  ifelse(is_image, lapply(labels, gt::html), as.list(labels))
}

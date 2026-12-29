#' Plot Taylor Swift's eras
#'
#' Use `geom_taylor_era()` to draw an image that represents the era for each of
#' Taylor Swift's albums in place of points.
#'
#' @inheritParams ggplot2::geom_point
#' @param ... Other arguments passed on to [ggplot2::layer()]. These are often
#'   aesthetics, used to set an aesthetic to a fixed value, like `height = 0.3`.
#'   See the "Aesthetics" section for the available options.
#'
#' @section Aesthetics:
#' `geom_taylor_era()` understands the following aesthetics. Required
#' aesthetics are in bold.
#'
#' * **`x`**: The x-coordinate.
#' * **`y`**: The y-coordinate.
#' * **`album`**: The album name. See [taylor_era_image()] for accepted names.
#'   Albums without an image are not drawn, with a warning.
#' * `height = 0.2`: The height of the image, as a proportion of the panel
#'   height.
#' * `width = 1`: The maximum width of the image, as a proportion of the panel
#'   width. Images are never distorted, so in most cases only `height` is
#'   needed.
#' * `hjust = 0.5`, `vjust = 0.5`: The horizontal and vertical justification,
#'   relative to `x` and `y`. For example, use `vjust = 0` to place the feet at
#'   `y`.
#' * `angle = 0`: The angle of the image, in degrees.
#' * `alpha = NULL`: The transparency of the image, between 0 and 1.
#' * `colour = NULL`: A color used to fill in the image, resulting in a
#'   silhouette. Use `"b/w"` for a black and white image.
#'
#' If `colour` is mapped for the entire plot, i.e., in [ggplot2::ggplot()], then
#' `geom_taylor_era()` will also use that mapping and draw silhouettes. To
#' avoid this, only map `colour` in the layers where it's needed.
#'
#' @return A [ggplot2::layer()] that can be added to a plot created with
#'   [ggplot2::ggplot()].
#' @seealso [element_taylor_era()] to use the images as axis or facet
#'   labels.
#' @export
#' @examplesIf interactive() || identical(Sys.getenv("IN_PKGDOWN"), "true")
#' library(ggplot2)
#' studio <- subset(taylor_albums, !is.na(user_score))
#'
#' ggplot(studio, aes(x = metacritic_score, y = user_score)) +
#'   geom_taylor_era(aes(album = album_name))
#'
#' # change the size and transparency
#' ggplot(studio, aes(x = metacritic_score, y = user_score)) +
#'   geom_taylor_era(aes(album = album_name), height = 0.3, alpha = 0.7)
#'
#' # stand the images on top of each bar
#' ggplot(studio, aes(x = album_name, y = metacritic_score)) +
#'   geom_col(aes(fill = album_name), show.legend = FALSE) +
#'   geom_taylor_era(aes(album = album_name), vjust = 0) +
#'   scale_fill_albums() +
#'   expand_limits(y = 120)
geom_taylor_era <- function(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  na.rm = FALSE,
  show.legend = FALSE,
  inherit.aes = TRUE
) {
  ggplot2::layer(
    data = data,
    mapping = mapping,
    stat = stat,
    geom = GeomTaylorEra,
    position = position,
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = list(na.rm = na.rm, ...)
  )
}

#' @rdname geom_taylor_era
#' @format NULL
#' @usage NULL
#' @export
GeomTaylorEra <- ggplot2::ggproto(
  "GeomTaylorEra",
  ggpath::GeomFromPath,
  required_aes = c("x", "y", "album"),
  default_aes = ggplot2::aes(
    alpha = NULL,
    colour = NULL,
    angle = 0,
    hjust = 0.5,
    vjust = 0.5,
    width = 1,
    height = 0.2
  ),
  draw_panel = function(self, data, panel_params, coord, na.rm = FALSE) {
    data$path <- taylor_era_image(data$album)
    data <- data[!is.na(data$path), , drop = FALSE]

    ggplot2::ggproto_parent(ggpath::GeomFromPath, self)$draw_panel(
      data,
      panel_params,
      coord,
      na.rm = na.rm
    )
  }
)

#' Use Taylor Swift's eras as plot labels
#'
#' A theme element that replaces the name of an album with an image that
#' represents its era. Use `element_taylor_era()` in [ggplot2::theme()] anywhere
#' that [ggplot2::element_text()] can be used, such as axis text or facet
#' labels.
#'
#' @inheritParams ggpath::element_path
#'
#' @details
#' Labels are matched to albums using the names accepted by
#' [taylor_era_image()]. Labels that do not match an album are left blank, with
#' a warning.
#'
#' For the axes, `size` is the height of the images on the x-axis, and the width
#' of the images on the y-axis. The images are about 1.4 times as tall as they
#' are wide.
#'
#' Some themes, such as [ggplot2::theme_minimal()], define separate elements for
#' each side of the plot, which take precedence over the general element. We
#' therefore recommend using the specific elements (i.e., `axis.text.x.bottom`
#' and `axis.text.y.left`, rather than `axis.text.x` and `axis.text.y`).
#'
#' @return An S7 object of class `element`.
#' @seealso [geom_taylor_era()] to use the images in place of points.
#' @export
#' @examplesIf interactive() || identical(Sys.getenv("IN_PKGDOWN"), "true")
#' library(ggplot2)
#' studio <- subset(taylor_albums, !is.na(metacritic_score))
#' studio$album_name <- factor(studio$album_name, levels = album_levels)
#'
#' p <- ggplot(studio, aes(x = album_name, y = metacritic_score)) +
#'   geom_col(aes(fill = album_name), show.legend = FALSE) +
#'   scale_fill_albums()
#'
#' p + theme(axis.text.x.bottom = element_taylor_era(size = 2))
#'
#' # sizes in centimeters by default, but any unit can be used
#' p +
#'   theme(axis.text.x.bottom = element_taylor_era(size = unit(0.5, "in")))
element_taylor_era <- S7::new_class(
  "element_taylor_era",
  parent = ggpath::element_path,
  # An explicit constructor ensures the arguments are the same for all versions
  # of S7
  constructor = function(
    alpha = 1L,
    colour = NA_character_,
    hjust = 0.5,
    vjust = 0.5,
    color = NULL,
    angle = 0,
    size = grid::unit(0.5, "cm")
  ) {
    S7::new_object(
      ggpath::element_path(
        alpha = alpha,
        colour = colour,
        hjust = hjust,
        vjust = vjust,
        color = color,
        angle = angle,
        size = size
      )
    )
  }
)

S7::method(element_grob, element_taylor_era) <- function(
  element,
  label = "",
  x = NULL,
  y = NULL,
  ...
) {
  if (is.null(label)) {
    return(ggplot2::zeroGrob())
  }

  # ggpath draws an empty grob for `NULL` paths
  paths <- lapply(taylor_era_image(label), function(path) {
    if (is.na(path)) NULL else path
  })

  # Let ggpath draw the images now that the labels are image paths
  path_element <- ggpath::element_path(
    alpha = S7::prop(element, "alpha"),
    colour = S7::prop(element, "colour"),
    hjust = S7::prop(element, "hjust"),
    vjust = S7::prop(element, "vjust"),
    angle = S7::prop(element, "angle"),
    size = S7::prop(element, "image_size")
  )
  ggplot2::element_grob(path_element, label = paths, x = x, y = y)
}

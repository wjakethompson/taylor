suppressPackageStartupMessages(library(ggplot2))

outfit_data <- data.frame(
  x = 1:3,
  y = 1:3,
  album = c("Lover", "folklore", "TTPD")
)

# Files used for the images that are drawn, in place of the image itself, so
# that we can check which images are drawn without comparing pixels
drawn_albums <- function(layer_grob) {
  is_raster <- vapply(
    layer_grob$children,
    inherits,
    logical(1),
    what = "rastergrob"
  )
  unname(lapply(layer_grob$children[is_raster], function(x) x$raster))
}

outfit_raster <- function(album) {
  withr::local_pdf(NULL)
  path <- album_outfit(album)
  drawn_albums(
    layer_grob(
      ggplot(data.frame(path = path)) +
        ggpath::geom_from_path(aes(x = 1, y = 1, path = path))
    )[[1]]
  )[[1]]
}

# Total number of images in a complete plot
count_images <- function(plot) {
  # building the plot opens a graphics device, which would create Rplots.pdf
  withr::local_pdf(NULL)
  count <- function(grob) {
    children <- if (inherits(grob, "gtable")) grob$grobs else grob$children
    inherits(grob, "rastergrob") + sum(vapply(children, count, numeric(1)))
  }
  count(ggplotGrob(plot))
}

# Images -----------------------------------------------------------------------
test_that("there is one image for each album", {
  images <- list.files(system.file("album-outfits", package = "taylor"))
  expect_setequal(images, paste0(names(album_compare), ".png"))

  paths <- album_outfit(album_levels)
  expect_true(all(file.exists(paths)))
  expect_identical(basename(paths), paste0(names(album_compare), ".png"))
})

test_that("images all have the same dimensions", {
  # width and height are bytes 17-24 of a png file
  dims <- lapply(album_outfit(album_levels), function(path) {
    readBin(path, "raw", n = 24)[17:24]
  })
  expect_length(unique(dims), 1)
})

# Album matching ---------------------------------------------------------------
test_that("albums are matched for all name variations", {
  keys <- names(album_compare)
  expect_identical(match_album_key(album_levels), keys)
  expect_identical(match_album_key(toupper(album_levels)), keys)
  expect_identical(match_album_key(tolower(album_levels)), keys)
  expect_identical(match_album_key(title_case(album_levels)), keys)
  expect_identical(match_album_key(gsub("'", "\u2019", album_levels)), keys)
  expect_identical(match_album_key(factor(album_levels)), keys)
  expect_identical(match_album_key(keys), keys)

  expect_identical(
    match_album_key(c("Debut", "rep", "Red TV", "TTPD", "Showgirl")),
    c("taylor_swift", "reputation", "red_tv", "tortured_poets", "showgirl")
  )
  expect_identical(match_album_key(c("sour", NA)), rep(NA_character_, 2))
})

test_that("album_outfit() returns urls", {
  expect_identical(
    album_outfit(c("Lover", "1989 TV"), type = "url"),
    paste0(album_outfit_url, c("lover.png", "1989_tv.png"))
  )
  expect_error(album_outfit("Lover", type = "svg"), "must be one of")
})

test_that("album_outfit() warns for albums without an image", {
  expect_snapshot(res <- album_outfit(c("Lover", "sour", "GUTS", "sour", NA)))
  expect_identical(is.na(res), c(FALSE, TRUE, TRUE, TRUE, TRUE))

  expect_no_warning(expect_identical(album_outfit(NA), NA_character_))
  expect_identical(album_outfit(character()), character())
})

# Geom -------------------------------------------------------------------------
test_that("geom draws the correct outfits", {
  skip_on_cran()
  expected <- lapply(outfit_data$album, outfit_raster)

  mapped <- ggplot(outfit_data, aes(x, y)) +
    geom_album_outfits(aes(album = album))
  expect_identical(drawn_albums(layer_grob(mapped)[[1]]), expected)

  # factors use the label, not the integer code
  fct <- ggplot(outfit_data, aes(x, y)) +
    geom_album_outfits(aes(album = factor(album, levels = rev(album))))
  expect_identical(drawn_albums(layer_grob(fct)[[1]]), expected)

  constant <- ggplot(outfit_data, aes(x, y)) +
    geom_album_outfits(album = "Lover")
  expect_identical(
    drawn_albums(layer_grob(constant)[[1]]),
    rep(expected[1], 3)
  )
})

test_that("geom skips albums without an image", {
  skip_on_cran()
  unknown <- outfit_data
  unknown$album[1] <- "sour"
  p <- ggplot(unknown, aes(x, y)) +
    geom_album_outfits(aes(album = album))

  expect_warning(grob <- layer_grob(p)[[1]], "No outfit image is available")
  expect_identical(
    drawn_albums(grob),
    lapply(outfit_data$album[2:3], outfit_raster)
  )

  p <- ggplot(outfit_data, aes(x, y)) +
    geom_album_outfits(album = "sour")
  expect_warning(grob <- layer_grob(p)[[1]], "No outfit image is available")
  expect_length(drawn_albums(grob), 0)
})

test_that("geom requires an album", {
  p <- ggplot(outfit_data, aes(x, y)) +
    geom_album_outfits()
  expect_error(ggplot_build(p), "album")
})

# Theme element ----------------------------------------------------------------
test_that("theme element replaces album names", {
  skip_on_cran()
  x_axis <- ggplot(outfit_data, aes(album, y)) +
    geom_point()
  expect_equal(count_images(x_axis), 0)
  expect_equal(
    count_images(
      x_axis + theme(axis.text.x.bottom = element_album_outfit())
    ),
    3
  )

  y_axis <- ggplot(outfit_data, aes(x, album)) +
    geom_point() +
    theme_minimal() +
    theme(axis.text.y.left = element_album_outfit(size = 1))
  expect_equal(count_images(y_axis), 3)

  facets <- ggplot(outfit_data, aes(x, y)) +
    geom_point() +
    facet_wrap(vars(album)) +
    theme(strip.text.x.top = element_album_outfit())
  expect_equal(count_images(facets), 3)
})

test_that("theme element leaves other labels blank", {
  skip_on_cran()
  unknown <- outfit_data
  unknown$album[1] <- "sour"
  p <- ggplot(unknown, aes(album, y)) +
    geom_point() +
    theme(axis.text.x.bottom = element_album_outfit())
  expect_warning(n_images <- count_images(p), "No outfit image is available")
  expect_equal(n_images, 2)
})

test_that("theme element draws nothing without labels", {
  grob <- ggplot2::element_grob(element_album_outfit(), label = NULL)
  expect_s3_class(grob, "zeroGrob")
})

test_that("theme element keeps its settings", {
  element <- element_album_outfit(color = "b/w", angle = 45, size = 2)
  expect_s3_class(element, "ggpath::element_path")
  expect_identical(S7::prop(element, "colour"), "b/w")
  expect_identical(S7::prop(element, "angle"), 45)
  expect_identical(S7::prop(element, "image_size"), grid::unit(2, "cm"))
})

# Visual tests -----------------------------------------------------------------
test_that("outfits are drawn in the correct location", {
  # magick may use more cores than CRAN allows
  skip_on_cran()

  # images are embedded in the snapshots, so only use one to limit the file size
  one_album <- data.frame(x = 1, y = 1, album = "1989")

  outfits <- ggplot(one_album, aes(x, y)) +
    geom_album_outfits(aes(album = album), height = 0.3) +
    expand_limits(x = c(0, 4), y = c(0, 4))
  vdiffr::expect_doppelganger("outfit-geom", outfits)

  axis <- ggplot(one_album, aes(album, y)) +
    geom_col() +
    theme(axis.text.x.bottom = element_album_outfit(size = 2))
  vdiffr::expect_doppelganger("outfit-axis", axis)
})

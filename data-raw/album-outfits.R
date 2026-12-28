# Export the outfit illustration for each album. The originals are maintained in
# the (private) taylor-logo repository, which is expected to be cloned alongside
# this one. This script creates two copies of each image:
#   * data-raw/album-outfits/: full size. These are served from GitHub, and
#     released versions of the package link to them (see `album_outfit_url` in
#     R/album-outfits.R), so do not move or rename the files.
#   * inst/album-outfits/: a smaller version, used by `geom_album_outfits()` and
#     `element_album_outfit()`.
#
# To add an album, save the new image in taylor-logo, add the album to
# `album_levels`, `album_palettes`, and `album_compare`, and rerun this script.
library(magick)

devtools::load_all()

original_dir <- file.path(
  "..",
  "taylor-logo",
  "99-outfits",
  "05-final",
  "full-size"
)
hosted_dir <- file.path("data-raw", "album-outfits")
bundled_dir <- file.path("inst", "album-outfits")

# All images share the same canvas, with the figure centered and standing on the
# bottom edge. This keeps the figures at a consistent scale when plotted.
canvas <- c(width = 927, height = 1344)

# File names -------------------------------------------------------------------
# Outfits without a corresponding album in the package
not_albums <- c("reputation-tv", "taylor-swift-tv")

originals <- list.files(original_dir, pattern = "\\.png$", full.names = TRUE)
names(originals) <- tools::file_path_sans_ext(basename(originals))
originals <- originals[!names(originals) %in% not_albums]

names(originals) <- gsub("-", "_", names(originals))
names(originals)[names(originals) == "ttpd"] <- "tortured_poets"
names(originals)[names(originals) == "tloas"] <- "showgirl"

stopifnot(
  "Images must match the albums in `album_compare`" = setequal(
    names(originals),
    names(album_compare)
  )
)

# Export images ----------------------------------------------------------------
dir.create(hosted_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(bundled_dir, showWarnings = FALSE, recursive = TRUE)

for (key in names(originals)) {
  img <- image_read(originals[[key]])
  info <- image_info(img)
  if (info$width != canvas["width"] || info$height != canvas["height"]) {
    stop(key, " is not ", canvas["width"], " x ", canvas["height"], " pixels")
  }

  file_name <- paste0(key, ".png")
  file.copy(
    originals[[key]],
    file.path(hosted_dir, file_name),
    overwrite = TRUE
  )

  img |>
    image_resize("50%") |>
    image_strip() |>
    # the default color space noticeably darkens the images
    image_quantize(max = 256, colorspace = "sRGB") |>
    image_write(file.path(bundled_dir, file_name), format = "png")
}

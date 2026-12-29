skip_if_not_installed("gt")

album_data <- data.frame(
  era = c("Pop", "Pop", "Country"),
  album = c("Lover", "1989 (Taylor's Version)", "TTPD"),
  score = 1:3
)

# HTML for a table, with one element for each image
table_html <- function(table) {
  as.character(gt::as_raw_html(table, inline_css = FALSE))
}

table_images <- function(table) {
  html <- table_html(table)
  regmatches(html, gregexpr("<img[^>]*>", html))[[1]]
}

expect_album_images <- function(table, album) {
  images <- table_images(table)
  testthat::expect_length(images, length(album))
  testthat::expect_identical(sub(".*alt=\"([^\"]*)\".*", "\\1", images), album)
  testthat::expect_identical(
    sub(".*src=\"([^\"]*)\".*", "\\1", images),
    album_outfit(album, type = "url")
  )
}

test_that("album names are replaced in the body", {
  table <- gt::gt(album_data)
  outfits <- gt_album_outfits(table, columns = album, type = "url")
  expect_s3_class(outfits, "gt_tbl")
  expect_album_images(outfits, album_data$album)

  # different ways of selecting columns
  expect_identical(
    table_images(gt_album_outfits(table, columns = "album", type = "url")),
    table_images(outfits)
  )

  # factors, and multiple columns
  two_cols <- data.frame(
    first = factor("Red", levels = album_levels),
    second = "folklore"
  )
  expect_album_images(
    gt::gt(two_cols) |>
      gt_album_outfits(columns = c(first, second), type = "url"),
    c("Red", "folklore")
  )
})

test_that("album names are replaced in other locations", {
  stub <- gt::gt(album_data, rowname_col = "album") |>
    gt_album_outfits(locations = gt::cells_stub(), type = "url")
  expect_album_images(stub, album_data$album)

  labels <- data.frame(Lover = 1, `Speak Now` = 2, check.names = FALSE) |>
    gt::gt() |>
    gt_album_outfits(locations = gt::cells_column_labels(), type = "url")
  expect_album_images(labels, c("Lover", "Speak Now"))

  # one group has multiple rows
  groups <- data.frame(album = c("Red", "Red", "Lover"), score = 1:3) |>
    gt::gt(groupname_col = "album") |>
    gt_album_outfits(locations = gt::cells_row_groups(), type = "url")
  expect_album_images(groups, c("Red", "Lover"))

  multiple <- data.frame(album = "Red", Lover = 1) |>
    gt::gt(rowname_col = "album") |>
    gt_album_outfits(
      locations = list(gt::cells_stub(), gt::cells_column_labels()),
      type = "url"
    )
  expect_album_images(multiple, c("Lover", "Red"))
})

test_that("images are embedded by default", {
  images <- gt::gt(album_data) |>
    gt_album_outfits(columns = album) |>
    table_images()
  expect_length(images, 3)
  expect_match(images, "src=\"data:image/png;base64,", fixed = TRUE)
  expect_match(images, "height:60px", fixed = TRUE)
  expect_length(unique(images), 3)
})

test_that("height changes the size of the images", {
  images <- gt::gt(album_data) |>
    gt_album_outfits(columns = album, height = 25, type = "url") |>
    table_images()
  expect_match(images, "height:25px", fixed = TRUE)
})

test_that("text that is not an album is unchanged", {
  other <- data.frame(album = c("Lover", "sour", NA))
  table <- gt::gt(other) |>
    gt_album_outfits(columns = album, type = "url")

  expect_warning(html <- table_html(table), "is available for \"sour\"")
  expect_match(html, ">sour</td>", fixed = TRUE)
  expect_match(html, ">NA</td>", fixed = TRUE)
  expect_length(gregexpr("<img", html, fixed = TRUE)[[1]], 1)

  # labels are still escaped
  labels <- data.frame(Lover = 1, `<b>` = 2, check.names = FALSE) |>
    gt::gt()
  expect_warning(
    labels <- gt_album_outfits(
      labels,
      locations = gt::cells_column_labels(),
      type = "url"
    ),
    "No outfit image"
  )
  expect_match(table_html(labels), ">&lt;b&gt;</th>", fixed = TRUE)

  groups <- data.frame(group = c("Lover", "<b>"), score = 1:2) |>
    gt::gt(groupname_col = "group") |>
    gt_album_outfits(locations = gt::cells_row_groups(), type = "url")
  expect_warning(html <- table_html(groups), "No outfit image")
  expect_match(html, ">&lt;b&gt;</th>", fixed = TRUE)

  # missing values do not cause a warning
  missing <- gt::gt(data.frame(album = c("Lover", NA))) |>
    gt_album_outfits(columns = album, type = "url")
  expect_no_warning(expect_length(table_images(missing), 1))
})

test_that("invalid input causes an error", {
  table <- gt::gt(album_data)
  expect_error(gt_album_outfits(table), "`columns` is absent")
  expect_error(gt_album_outfits(table, album, type = "svg"), "must be one of")
  expect_error(gt_album_outfits(album_data, columns = album))
})

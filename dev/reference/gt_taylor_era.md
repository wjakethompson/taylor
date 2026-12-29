# Add Taylor Swift's eras to a gt table

Replace the names of albums in a table made with
[gt](https://gt.rstudio.com) with an image that represents the era for
each album.

## Usage

``` r
gt_taylor_era(
  gt_object,
  columns,
  height = 60,
  locations = NULL,
  type = c("path", "url")
)
```

## Arguments

- gt_object:

  A table created with
  [`gt::gt()`](https://gt.rstudio.com/reference/gt.html).

- columns:

  The columns that contain the names of albums. Can be anything accepted
  by the `columns` argument of
  [`gt::cells_body()`](https://gt.rstudio.com/reference/cells_body.html).
  Ignored if `locations` is specified.

- height:

  The height of the images, in pixels.

- locations:

  The cells that contain the names of albums, for replacing names
  outside of the body of the table. A location function from gt, or a
  list of them (e.g.,
  [`gt::cells_stub()`](https://gt.rstudio.com/reference/cells_stub.html),
  [`gt::cells_column_labels()`](https://gt.rstudio.com/reference/cells_column_labels.html),
  or
  [`gt::cells_row_groups()`](https://gt.rstudio.com/reference/cells_row_groups.html)).

- type:

  How images should be added to the table. Either `"path"` (the default)
  to embed the images that are installed with the package, or `"url"` to
  link to larger versions that are hosted online.

## Value

An object of class `gt_tbl`.

## Details

Names are matched to albums using the names accepted by
[`taylor_era_image()`](https://taylor.wjakethompson.com/dev/reference/taylor_era_image.md).
Text that does not match an album is not changed, with a warning.
Missing values are also not changed. The name that is replaced is used
as the alternative text for the image, so that the table is still
accessible to those using a screen reader.

With `type = "path"`, the table does not need an internet connection,
but each image adds up to 100 KB to the size of an HTML document, every
time it appears. For tables that repeat the same albums many times,
`type = "url"` will result in a much smaller file.

Images are only supported for HTML tables. This includes tables that are
saved as an image with
[`gt::gtsave()`](https://gt.rstudio.com/reference/gtsave.html).

## See also

[`geom_taylor_era()`](https://taylor.wjakethompson.com/dev/reference/geom_taylor_era.md)
and
[`element_taylor_era()`](https://taylor.wjakethompson.com/dev/reference/element_taylor_era.md)
for adding the images to a plot.

## Examples

``` r
ratings <- subset(
  taylor_albums,
  metacritic_score >= 85,
  select = c(album_name, metacritic_score)
)

gt::gt(ratings) |>
  gt_taylor_era(columns = album_name)


  

album_name
```

# Images for each of Taylor Swift's eras

Find an image that represents the era for each of Taylor Swift's albums.
These are the images used by
[`geom_taylor_era()`](https://taylor.wjakethompson.com/dev/reference/geom_taylor_era.md)
and
[`element_taylor_era()`](https://taylor.wjakethompson.com/dev/reference/element_taylor_era.md).
Use `taylor_era_image()` to include the images elsewhere, such as in a
table or an HTML document.

## Usage

``` r
taylor_era_image(album, type = c("path", "url"))
```

## Arguments

- album:

  A vector of album names. Names are not case sensitive, and can be any
  of the names in
  [album_levels](https://taylor.wjakethompson.com/dev/reference/album_levels.md),
  a common alternative (e.g., `"TTPD"` or `"Red TV"`), or a name from
  [album_palettes](https://taylor.wjakethompson.com/dev/reference/album_palettes.md)
  (e.g., `"speak_now_tv"`).

- type:

  The type of location to return. Either `"path"` (the default) for the
  path to an image file that is installed with the package, or `"url"`
  for the web address of a larger version of the same image.

## Value

A character vector the same length as `album`. Albums that do not have
an image are `NA`, with a warning.

## Details

Each image is an illustration of an outfit from the era. All images have
a transparent background and the same dimensions: 464 x 672 pixels for
`type = "path"` and 927 x 1344 pixels for `type = "url"`.

The images are unofficial, and are not affiliated with or endorsed by
Taylor Swift.

## See also

[`geom_taylor_era()`](https://taylor.wjakethompson.com/dev/reference/geom_taylor_era.md)
and
[`element_taylor_era()`](https://taylor.wjakethompson.com/dev/reference/element_taylor_era.md)
for adding the images to a plot, and
[`gt_taylor_era()`](https://taylor.wjakethompson.com/dev/reference/gt_taylor_era.md)
for adding them to a table.

## Examples

``` r
taylor_era_image("Lover")
#> [1] "/home/runner/work/_temp/Library/taylor/taylor-era/lover.png"

taylor_era_image(
  c("evermore", "TTPD", "Red (Taylor's Version)"),
  type = "url"
)
#> [1] "https://raw.githubusercontent.com/wjakethompson/taylor/main/data-raw/taylor-era/evermore.png"      
#> [2] "https://raw.githubusercontent.com/wjakethompson/taylor/main/data-raw/taylor-era/tortured_poets.png"
#> [3] "https://raw.githubusercontent.com/wjakethompson/taylor/main/data-raw/taylor-era/red_tv.png"        
```

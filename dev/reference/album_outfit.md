# Outfit images for Taylor Swift's albums

Find the image of an outfit associated with each of Taylor Swift's
albums. These are the images used by
[`geom_album_outfits()`](https://taylor.wjakethompson.com/dev/reference/geom_album_outfits.md)
and
[`element_album_outfit()`](https://taylor.wjakethompson.com/dev/reference/element_album_outfit.md).
Use `album_outfit()` to include the images elsewhere, such as in a table
or an HTML document.

## Usage

``` r
album_outfit(album, type = c("path", "url"))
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

All images are illustrations with a transparent background and the same
dimensions: 464 x 672 pixels for `type = "path"` and 927 x 1344 pixels
for `type = "url"`.

The images are unofficial, and are not affiliated with or endorsed by
Taylor Swift.

## See also

[`geom_album_outfits()`](https://taylor.wjakethompson.com/dev/reference/geom_album_outfits.md)
and
[`element_album_outfit()`](https://taylor.wjakethompson.com/dev/reference/element_album_outfit.md)
for adding the images to a plot.

## Examples

``` r
album_outfit("Lover")
#> [1] "/home/runner/work/_temp/Library/taylor/album-outfits/lover.png"

album_outfit(c("evermore", "TTPD", "Red (Taylor's Version)"), type = "url")
#> [1] "https://raw.githubusercontent.com/wjakethompson/taylor/main/data-raw/album-outfits/evermore.png"      
#> [2] "https://raw.githubusercontent.com/wjakethompson/taylor/main/data-raw/album-outfits/tortured_poets.png"
#> [3] "https://raw.githubusercontent.com/wjakethompson/taylor/main/data-raw/album-outfits/red_tv.png"        
```

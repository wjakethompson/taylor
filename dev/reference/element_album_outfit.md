# Use album outfits as plot labels

A theme element that replaces the name of an album with an image of an
outfit from that album. Use `element_album_outfit()` in
[`ggplot2::theme()`](https://ggplot2.tidyverse.org/reference/theme.html)
anywhere that
[`ggplot2::element_text()`](https://ggplot2.tidyverse.org/reference/element.html)
can be used, such as axis text or facet labels.

## Usage

``` r
element_album_outfit(
  alpha = 1L,
  colour = NA_character_,
  hjust = 0.5,
  vjust = 0.5,
  color = NULL,
  angle = 0,
  size = grid::unit(0.5, "cm")
)
```

## Arguments

- alpha:

  The alpha channel, i.e. transparency level, as a numerical value
  between 0 and 1. `1L` skips alpha channel modification for more speed.

- colour, color:

  The image will be colorized with this color. Defaults to
  `NA_character_` which means no change of color at all. Use the special
  character `"b/w"` to set it to black and white. For more information
  on valid color names in ggplot2 see
  <https://ggplot2.tidyverse.org/articles/ggplot2-specs.html?q=colour#colour-and-fill>.

- hjust:

  A numeric vector specifying horizontal justification. If specified,
  overrides the `just` setting.

- vjust:

  A numeric vector specifying vertical justification. If specified,
  overrides the `just` setting.

- angle:

  The angle of the element as a numerical value between 0° and 360°.

- size:

  The output grob size as a
  [grid::unit](https://rdrr.io/r/grid/unit.html). If given a numeric,
  `cm` will be applied as unit. Stored in the `image_size` property so
  the inherited text `size` property retains the numeric type required
  by
  [`ggplot2::element_text()`](https://ggplot2.tidyverse.org/reference/element.html).

## Value

An S7 object of class `element`.

## Details

Labels are matched to albums using the names accepted by
[`album_outfit()`](https://taylor.wjakethompson.com/dev/reference/album_outfit.md).
Labels that do not match an album are left blank, with a warning.

For the axes, `size` is the height of the images on the x-axis, and the
width of the images on the y-axis. The images are about 1.4 times as
tall as they are wide.

Some themes, such as
[`ggplot2::theme_minimal()`](https://ggplot2.tidyverse.org/reference/ggtheme.html),
define separate elements for each side of the plot, which take
precedence over the general element. We therefore recommend using the
specific elements (i.e., `axis.text.x.bottom` and `axis.text.y.left`,
rather than `axis.text.x` and `axis.text.y`).

## See also

[`geom_album_outfits()`](https://taylor.wjakethompson.com/dev/reference/geom_album_outfits.md)
to use outfits in place of points.

## Examples

``` r
library(ggplot2)
studio <- subset(taylor_albums, !is.na(metacritic_score))
studio$album_name <- factor(studio$album_name, levels = album_levels)

p <- ggplot(studio, aes(x = album_name, y = metacritic_score)) +
  geom_col(aes(fill = album_name), show.legend = FALSE) +
  scale_fill_albums()

p + theme(axis.text.x.bottom = element_album_outfit(size = 2))


# sizes in centimeters by default, but any unit can be used
p +
  theme(axis.text.x.bottom = element_album_outfit(size = unit(0.5, "in")))
```

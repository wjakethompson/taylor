# Plot Taylor Swift's eras

Use `geom_taylor_era()` to draw an image that represents the era for
each of Taylor Swift's albums in place of points.

## Usage

``` r
geom_taylor_era(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  na.rm = FALSE,
  show.legend = FALSE,
  inherit.aes = TRUE
)
```

## Arguments

- mapping:

  Set of aesthetic mappings created by
  [`aes()`](https://ggplot2.tidyverse.org/reference/aes.html). If
  specified and `inherit.aes = TRUE` (the default), it is combined with
  the default mapping at the top level of the plot. You must supply
  `mapping` if there is no plot mapping.

- data:

  The data to be displayed in this layer. There are three options:

  If `NULL`, the default, the data is inherited from the plot data as
  specified in the call to
  [`ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html).

  A `data.frame`, or other object, will override the plot data. All
  objects will be fortified to produce a data frame. See
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  for which variables will be created.

  A `function` will be called with a single argument, the plot data. The
  return value must be a `data.frame`, and will be used as the layer
  data. A `function` can be created from a `formula` (e.g.
  `~ head(.x, 10)`).

- stat:

  The statistical transformation to use on the data for this layer. When
  using a `geom_*()` function to construct a layer, the `stat` argument
  can be used to override the default coupling between geoms and stats.
  The `stat` argument accepts the following:

  - A `Stat` ggproto subclass, for example `StatCount`.

  - A string naming the stat. To give the stat as a string, strip the
    function name of the `stat_` prefix. For example, to use
    [`stat_count()`](https://ggplot2.tidyverse.org/reference/geom_bar.html),
    give the stat as `"count"`.

  - For more information and other ways to specify the stat, see the
    [layer
    stat](https://ggplot2.tidyverse.org/reference/layer_stats.html)
    documentation.

- position:

  A position adjustment to use on the data for this layer. This can be
  used in various ways, including to prevent overplotting and improving
  the display. The `position` argument accepts the following:

  - The result of calling a position function, such as
    [`position_jitter()`](https://ggplot2.tidyverse.org/reference/position_jitter.html).
    This method allows for passing extra arguments to the position.

  - A string naming the position adjustment. To give the position as a
    string, strip the function name of the `position_` prefix. For
    example, to use
    [`position_jitter()`](https://ggplot2.tidyverse.org/reference/position_jitter.html),
    give the position as `"jitter"`.

  - For more information and other ways to specify the position, see the
    [layer
    position](https://ggplot2.tidyverse.org/reference/layer_positions.html)
    documentation.

- ...:

  Other arguments passed on to
  [`ggplot2::layer()`](https://ggplot2.tidyverse.org/reference/layer.html).
  These are often aesthetics, used to set an aesthetic to a fixed value,
  like `height = 0.3`. See the "Aesthetics" section for the available
  options.

- na.rm:

  If `FALSE`, the default, missing values are removed with a warning. If
  `TRUE`, missing values are silently removed.

- show.legend:

  logical. Should this layer be included in the legends? `NA`, the
  default, includes if any aesthetics are mapped. `FALSE` never
  includes, and `TRUE` always includes. It can also be a named logical
  vector to finely select the aesthetics to display. To include legend
  keys for all levels, even when no data exists, use `TRUE`. If `NA`,
  all levels are shown in legend, but unobserved levels are omitted.

- inherit.aes:

  If `FALSE`, overrides the default aesthetics, rather than combining
  with them. This is most useful for helper functions that define both
  data and aesthetics and shouldn't inherit behaviour from the default
  plot specification, e.g.
  [`annotation_borders()`](https://ggplot2.tidyverse.org/reference/annotation_borders.html).

## Value

A
[`ggplot2::layer()`](https://ggplot2.tidyverse.org/reference/layer.html)
that can be added to a plot created with
[`ggplot2::ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html).

## Aesthetics

`geom_taylor_era()` understands the following aesthetics. Required
aesthetics are in bold.

- **`x`**: The x-coordinate.

- **`y`**: The y-coordinate.

- **`album`**: The album name. See
  [`taylor_era_image()`](https://taylor.wjakethompson.com/dev/reference/taylor_era_image.md)
  for accepted names. Albums without an image are not drawn, with a
  warning.

- `height = 0.2`: The height of the image, as a proportion of the panel
  height.

- `width = 1`: The maximum width of the image, as a proportion of the
  panel width. Images are never distorted, so in most cases only
  `height` is needed.

- `hjust = 0.5`, `vjust = 0.5`: The horizontal and vertical
  justification, relative to `x` and `y`. For example, use `vjust = 0`
  to place the feet at `y`.

- `angle = 0`: The angle of the image, in degrees.

- `alpha = NULL`: The transparency of the image, between 0 and 1.

- `colour = NULL`: A color used to fill in the image, resulting in a
  silhouette. Use `"b/w"` for a black and white image.

If `colour` is mapped for the entire plot, i.e., in
[`ggplot2::ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html),
then `geom_taylor_era()` will also use that mapping and draw
silhouettes. To avoid this, only map `colour` in the layers where it's
needed.

## See also

[`element_taylor_era()`](https://taylor.wjakethompson.com/dev/reference/element_taylor_era.md)
to use the images as axis or facet labels.

## Examples

``` r
library(ggplot2)
studio <- subset(taylor_albums, !is.na(user_score))

ggplot(studio, aes(x = metacritic_score, y = user_score)) +
  geom_taylor_era(aes(album = album_name))


# change the size and transparency
ggplot(studio, aes(x = metacritic_score, y = user_score)) +
  geom_taylor_era(aes(album = album_name), height = 0.3, alpha = 0.7)


# stand the images on top of each bar
ggplot(studio, aes(x = album_name, y = metacritic_score)) +
  geom_col(aes(fill = album_name), show.legend = FALSE) +
  geom_taylor_era(aes(album = album_name), vjust = 0) +
  scale_fill_albums() +
  expand_limits(y = 120)
```

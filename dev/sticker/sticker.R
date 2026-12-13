## Draw the agetime hex sticker.
##
## Run from the package root:
##   Rscript dev/sticker/sticker.R
##
## Writes:
## - man/figures/logo.png, used in the README and on every pkgdown page
## - dev/sticker/agetime_sticker.png, a large copy (1039 x 1200 pixels)
## - dev/sticker/agetime_sticker.svg, a scalable copy
## Requires the 'ragg' package, R built with Cairo support (for the SVG),
## and the font "Avenir Next".

library(grid)

navy  <- "#082559"
light <- "#A7BDBC"
cream <- "#FDFBF3"
font  <- "Avenir Next"

## Labels along the sides, clockwise from the upper left. All are
## labels that agetime can read.
labels <- c("5 to 9", "2015-2019", "85 and over", "before 1950", "2020", "[0,5)")

## Proportions, relative to the hexagon's circumradius.
lwd_r   <- 0.0394  # border width
name_r  <- 0.3085  # font size of "agetime"
label_r <- 0.0982  # font size of side labels
inset_r <- 0.1099  # distance of side labels from the border

## Sticker shape: pointy-top hexagon, height:width = 2:sqrt(3).
height_in <- 4
width_in <- height_in * sqrt(3) / 2

draw_sticker <- function() {
  grid.newpage()
  ## square viewport of side 'height_in', centred; the hexagon fills it
  pushViewport(viewport(width = unit(height_in, "in"), height = unit(height_in, "in")))
  side_in <- height_in
  ## shrink the circumradius so the mitred border fits inside the device
  r <- 0.5 / (1 + lwd_r / (2 * sin(pi / 3)))
  r_in <- r * side_in
  pt <- function(prop) prop * r_in * 72
  a <- seq(90, 390, by = 60) * pi / 180
  a <- a[-7]
  vx <- 0.5 + r * cos(a)
  vy <- 0.5 + r * sin(a)
  grid.polygon(vx, vy, gp = gpar(fill = cream, col = navy,
                                 lwd = pt(lwd_r) * 96 / 72, linejoin = "mitre"))
  for (i in 1:6) {
    j <- i %% 6 + 1
    mx <- (vx[i] + vx[j]) / 2
    my <- (vy[i] + vy[j]) / 2
    nx <- 0.5 - mx
    ny <- 0.5 - my
    len <- sqrt(nx^2 + ny^2)
    px <- mx + inset_r * r * nx / len
    py <- my + inset_r * r * ny / len
    ang <- atan2(vy[j] - vy[i], vx[j] - vx[i]) * 180 / pi
    ang <- ((ang + 90) %% 180) - 90  # keep text upright
    grid.text(labels[i], px, py, rot = ang,
              gp = gpar(col = light, fontfamily = font, fontface = "bold",
                        fontsize = pt(label_r)))
  }
  grid.text("agetime", 0.5, 0.5,
            gp = gpar(col = navy, fontfamily = font, fontface = "bold",
                      fontsize = pt(name_r)))
  popViewport()
}

## Large PNG: 1039 x 1200 pixels
ragg::agg_png(file.path("dev", "sticker", "agetime_sticker.png"),
              width = width_in, height = height_in, units = "in", res = 300,
              background = "transparent")
draw_sticker()
invisible(dev.off())

## Logo for the README and pkgdown: 240 x 278 pixels, the size usethis::use_logo() uses
ragg::agg_png(file.path("man", "figures", "logo.png"),
              width = width_in, height = height_in, units = "in", res = 278 / height_in,
              background = "transparent")
draw_sticker()
invisible(dev.off())

## SVG, with text converted to outlines, so no fonts are needed to view it
grDevices::svg(file.path("dev", "sticker", "agetime_sticker.svg"),
               width = width_in, height = height_in, bg = "transparent")
draw_sticker()
invisible(dev.off())

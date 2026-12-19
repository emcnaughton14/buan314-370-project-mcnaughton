# =============================================================================
# scripts/00_theme.R
# ONE SHARED LOOK FOR EVERY FIGURE (ggplot2) AND THE SAME COLORS FOR THE HTML
# REPORT. OTHER SCRIPTS LOAD IT WITH:  source("scripts/00_theme.R")
#
# COLORS: THE OKABE-ITO PALETTE, MADE TO BE TELLABLE APART WITH THE COMMON
# KINDS OF COLOR BLINDNESS (Okabe & Ito, "Color Universal Design", 2008).
#
# RUN ON ITS OWN, FROM THE TERMINAL IN THE PROJECT FOLDER:
#   Rscript scripts/00_theme.R
# THAT WRITES output/tables/theme_colors.csv AND PRINTS THE CSS COLOR LINES
# TO PASTE INTO docs/index.html.
# =============================================================================

library(ggplot2)

# ---- 1. COLORS ------------------------------------------------------------
theme_colors <- c(
  buy     = "#0072B2",   # BLUE: BUYING / BUY WINS
  rent    = "#E69F00",   # ORANGE: RENTING + INVESTING / RENT WINS
  accent  = "#009E73",   # BLUISH GREEN: S&P 500, THIRD SERIES
  alert   = "#D55E00",   # VERMILLION: HIGHLIGHT, MORTGAGE RATE
  extra1  = "#56B4E9",   # SKY BLUE
  extra2  = "#CC79A7",   # REDDISH PURPLE
  extra3  = "#F0E442",   # YELLOW (FILLS ONLY; TOO LIGHT FOR TEXT OR LINES)
  ink     = "#222222",   # TEXT
  muted   = "#6B6B6B",   # AXIS TEXT, NOTES
  grid    = "#E5E5E5",   # GRID LINES
  paper   = "#FFFFFF"    # BACKGROUND
)
palette_series <- unname(theme_colors[c("buy", "rent", "accent", "alert", "extra1", "extra2", "extra3")])

# ---- 2. THE ggplot2 THEME -------------------------------------------------
theme_buan <- function(base_size = 10) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.title         = element_text(face = "bold", colour = theme_colors[["ink"]],
                                        size = base_size * 1.15, margin = margin(b = 4)),
      plot.subtitle      = element_text(colour = theme_colors[["muted"]], margin = margin(b = 8)),
      plot.caption       = element_text(colour = theme_colors[["muted"]], hjust = 0,
                                        size = base_size * 0.8),
      plot.title.position = "plot",
      plot.caption.position = "plot",
      axis.title         = element_text(colour = theme_colors[["ink"]]),
      axis.text          = element_text(colour = theme_colors[["muted"]]),
      panel.grid.major   = element_line(colour = theme_colors[["grid"]], linewidth = 0.3),
      panel.grid.minor   = element_blank(),
      legend.position    = "top",
      legend.justification = "left",
      legend.title       = element_text(colour = theme_colors[["ink"]]),
      strip.text         = element_text(face = "bold", colour = theme_colors[["ink"]]),
      plot.background    = element_rect(fill = theme_colors[["paper"]], colour = NA)
    )
}
scale_colour_buan <- function(...) scale_colour_manual(values = palette_series, ...)
scale_fill_buan   <- function(...) scale_fill_manual(values = palette_series, ...)

# SAVE ONE FIGURE AS PNG AND PDF, 6.5 INCHES WIDE (FITS A LETTER PAGE WITH 1" MARGINS)
save_figure <- function(plot, name, height = 4) {
  dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)
  # WRAP LONG TITLES AND SUBTITLES SO THEY FIT THE 6.5-INCH WIDTH
  if (!is.null(plot$labels$title))    plot$labels$title    <- stringr::str_wrap(plot$labels$title, 70)
  if (!is.null(plot$labels$subtitle)) plot$labels$subtitle <- stringr::str_wrap(plot$labels$subtitle, 88)
  ggsave(file.path("output/figures", paste0(name, ".png")), plot, width = 6.5, height = height,
         units = "in", dpi = 300, bg = "white")
  ggsave(file.path("output/figures", paste0(name, ".pdf")), plot, width = 6.5, height = height,
         units = "in", device = grDevices::pdf)
}

# ---- 3. EXPORT THE HEX CODES FOR THE HTML REPORT (ONLY WHEN RUN ON ITS OWN) --
if (sys.nframe() == 0) {
  dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)
  write.csv(data.frame(name = names(theme_colors), hex = unname(theme_colors)),
            "output/tables/theme_colors.csv", row.names = FALSE)
  cat("SAVED: output/tables/theme_colors.csv\n\nCSS FOR docs/index.html:\n:root {\n")
  cat(paste0("  --", names(theme_colors), ": ", theme_colors, ";\n"), sep = "")
  cat("}\n")
}

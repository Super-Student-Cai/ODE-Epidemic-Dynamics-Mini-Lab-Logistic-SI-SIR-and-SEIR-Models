# Plotting utilities (base R, minimal dependencies)

safe_png <- function(path, width = 900, height = 650, res = 120) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  if (requireNamespace("ragg", quietly = TRUE)) {
    ragg::agg_png(filename = path, width = width, height = height, units = "px", res = res)
  } else {
    grDevices::png(filename = path, width = width, height = height, res = res, type = "windows")
  }
}

# Plot one simulation (wide data.frame: time + compartments)
plot_timeseries <- function(sim_df, vars = NULL, main = NULL) {
  stopifnot(is.data.frame(sim_df), "time" %in% names(sim_df))
  if (is.null(vars)) {
    vars <- intersect(c("N","S","E","I","R"), names(sim_df))
    vars <- setdiff(vars, "time")
  }
  if (length(vars) == 0) stop("No variables to plot.")
  mat <- as.matrix(sim_df[, vars, drop = FALSE])
  graphics::matplot(sim_df$time, mat, type = "l", lwd = 2, lty = 1,
                    xlab = "Time", ylab = "Count/Level",
                    main = main %||% paste0(toupper(sim_df$model[1]), " model"))
  graphics::legend("right", legend = vars, col = seq_len(ncol(mat)), lwd = 2, bty = "n")
}

`%||%` <- function(a, b) if (!is.null(a)) a else b

# Faceted plotting for a grid run
# facet_label_fun: function(one_row_df) -> string label
plot_grid_facets <- function(grid_sim_df, vars, facet_label_fun, title = NULL) {
  stopifnot("scenario_id" %in% names(grid_sim_df))
  ids <- sort(unique(grid_sim_df$scenario_id))
  n <- length(ids)
  ncol <- ceiling(sqrt(n))
  nrow <- ceiling(n / ncol)
  oldpar <- graphics::par(no.readonly = TRUE)
  on.exit(graphics::par(oldpar), add = TRUE)
  graphics::par(mfrow = c(nrow, ncol), mar = c(3, 3, 2.5, 1), oma = c(0,0,2,0))

  for (i in ids) {
    df_i <- grid_sim_df[grid_sim_df$scenario_id == i, , drop = FALSE]
    lab <- facet_label_fun(df_i[1, , drop = FALSE])
    main_i <- lab
    # simple plot with consistent y-limits across facets
    mat <- as.matrix(df_i[, vars, drop = FALSE])
    ylim <- range(grid_sim_df[, vars, drop = FALSE])
    graphics::matplot(df_i$time, mat, type="l", lwd=2, lty=1, xlab="t", ylab="", main=main_i, ylim=ylim)
    if (i == ids[1]) graphics::legend("right", legend=vars, col=seq_len(length(vars)), lwd=2, bty="n", cex=0.85)
  }
  if (!is.null(title)) graphics::mtext(title, outer=TRUE, cex=1.2)
}

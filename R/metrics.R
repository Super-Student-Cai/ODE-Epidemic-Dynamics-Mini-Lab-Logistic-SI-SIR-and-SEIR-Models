# Metrics utilities for interpretability
# Works with outputs from simulate_model/simulate_grid

summarize_metrics <- function(sim_df, y0, threshold_props = c(0.5, 0.9)) {
  stopifnot(is.data.frame(sim_df), "time" %in% names(sim_df))
  model <- unique(sim_df$model)
  if (length(model) != 1) stop("summarize_metrics expects a single model in sim_df")

  # Determine "I" variable if present
  has_I <- "I" %in% names(sim_df)
  N0 <- sum(y0)

  out <- list(
    model = model,
    R0 = if (all(c("beta","gamma") %in% names(sim_df))) unique(sim_df$beta / sim_df$gamma) else NA_real_
  )

  # Conservation check (for compartment models)
  comp_vars <- intersect(c("S","E","I","R","N"), names(sim_df))
  if (length(comp_vars) > 0) {
    total <- rowSums(sim_df[, comp_vars, drop = FALSE])
    out$mass_error_max <- max(abs(total - total[1]))
  }

  if (has_I) {
    I <- sim_df$I
    out$peakI <- max(I)
    out$t_peak <- sim_df$time[which.max(I)]
    out$final_I <- tail(I, 1)

    # final size / attack rate (for SIR/SEIR): 1 - S_inf / N0
    if ("S" %in% names(sim_df) && model %in% c("sir","seir")) {
      out$attack_rate <- 1 - tail(sim_df$S, 1) / N0
    } else if (model == "si") {
      out$attack_rate <- 1 - tail(sim_df$S, 1) / N0
    }

    # Time-to-thresholds (very useful for SI where "peak" is less informative)
    for (p in threshold_props) {
      thr <- p * N0
      idx <- which(I >= thr)
      out[[paste0("t_", floor(p*100))]] <- if (length(idx) == 0) NA_real_ else sim_df$time[min(idx)]
    }
  }

  as.data.frame(out, check.names = FALSE)
}

summarize_grid_metrics <- function(grid_sim_df, y0, threshold_props = c(0.5, 0.9)) {
  stopifnot("scenario_id" %in% names(grid_sim_df))
  ids <- sort(unique(grid_sim_df$scenario_id))
  res <- vector("list", length(ids))
  for (k in seq_along(ids)) {
    i <- ids[k]
    df_i <- grid_sim_df[grid_sim_df$scenario_id == i, , drop = FALSE]
    m <- summarize_metrics(df_i, y0 = y0, threshold_props = threshold_props)
    # Keep parameter columns for easy plotting
    param_cols <- setdiff(intersect(names(df_i), names(m)), c("time","scenario_id"))
    # We'll attach the parameter values from the first row
    for (nm in intersect(c("r","K","beta","gamma","sigma"), names(df_i))) {
      m[[nm]] <- df_i[[nm]][1]
    }
    m$scenario_id <- i
    res[[k]] <- m
  }
  do.call(rbind, res)
}

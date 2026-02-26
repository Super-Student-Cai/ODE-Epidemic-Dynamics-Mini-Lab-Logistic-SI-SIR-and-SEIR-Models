# Simulation utilities
suppressPackageStartupMessages(library(deSolve))

get_rhs <- function(model) {
  model <- tolower(model)
  switch(model,
         "logistic" = logistic_rhs,
         "si"       = si_rhs,
         "sir"      = sir_rhs,
         "seir"     = seir_rhs,
         stop("Unknown model: ", model, call. = FALSE))
}

simulate_model <- function(model, y0, parms, times,
                           method = "lsoda",
                           atol = 1e-8, rtol = 1e-8) {
  rhs <- get_rhs(model)

  # Basic checks help prevent silent bugs when you later scale up grid runs
  stopifnot(is.numeric(times), length(times) >= 2)
  stopifnot(is.numeric(y0), !is.null(names(y0)))
  stopifnot(is.numeric(parms), !is.null(names(parms)))

  out <- deSolve::ode(y = y0, times = times, func = rhs, parms = parms,
                      method = method, atol = atol, rtol = rtol)
  out <- as.data.frame(out)

  # Attach metadata for tracing/plotting
  out$model <- tolower(model)
  for (nm in names(parms)) out[[nm]] <- as.numeric(parms[[nm]])
  out
}

# Run a parameter grid and return a combined data.frame
# grid: a data.frame with one row per scenario, columns are parameter names
simulate_grid <- function(model, y0, grid, times,
                          method = "lsoda",
                          atol = 1e-8, rtol = 1e-8) {
  stopifnot(is.data.frame(grid), nrow(grid) >= 1)

  res_list <- vector("list", nrow(grid))
  for (i in seq_len(nrow(grid))) {
    parms <- as.list(grid[i, , drop = FALSE])
    parms <- lapply(parms, as.numeric)
    parms <- unlist(parms)
    res <- simulate_model(model = model, y0 = y0, parms = parms, times = times,
                          method = method, atol = atol, rtol = rtol)
    res$scenario_id <- i
    res_list[[i]] <- res
  }
  do.call(rbind, res_list)
}

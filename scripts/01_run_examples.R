# scripts/01_run_examples.R
# One command to reproduce all figures & tables for the project.

source(file.path("R", "models.R"))
source(file.path("R", "simulate.R"))
source(file.path("R", "metrics.R"))
source(file.path("R", "plot.R"))

dir.create(file.path("outputs","figures"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path("outputs","tables"),  recursive = TRUE, showWarnings = FALSE)

# ---------- Logistic ----------
times_log <- seq(0, 50, by = 0.1)
y0_log <- c(N = 10)
parms_log <- c(r = 0.5, K = 1000)

sim_log <- simulate_model("logistic", y0 = y0_log, parms = parms_log, times = times_log)

safe_png(file.path("outputs","figures","logistic_single.png"))
plot_timeseries(sim_log, vars = c("N"), main = "Logistic growth (single run)")
dev.off()

grid_log <- data.frame(r = c(0.2, 0.5, 1.0), K = 1000)
sim_log_grid <- simulate_grid("logistic", y0 = y0_log, grid = grid_log, times = times_log)
metrics_log <- summarize_grid_metrics(sim_log_grid, y0 = y0_log)
utils::write.csv(metrics_log, file.path("outputs","tables","logistic_metrics.csv"), row.names = FALSE)

safe_png(file.path("outputs","figures","logistic_r_facets.png"), width = 1200, height = 750)
plot_grid_facets(sim_log_grid, vars = c("N"),
                 facet_label_fun = function(one) paste0("r=", one$r),
                 title = "Logistic growth: compare r")
dev.off()

# ---------- SI ----------
times_si <- seq(0, 100, by = 0.5)
y0_si <- c(S = 990, I = 10)

# Single
parms_si <- c(beta = 0.8)
sim_si <- simulate_model("si", y0 = y0_si, parms = parms_si, times = times_si)
safe_png(file.path("outputs","figures","si_single.png"))
plot_timeseries(sim_si, vars = c("S","I"), main = "SI model (single run)")
dev.off()

# Grid 1: scan beta (interpret: transmission intensity)
grid_si_beta <- data.frame(beta = c(0.3, 0.5, 0.8, 1.2))
sim_si_beta <- simulate_grid("si", y0 = y0_si, grid = grid_si_beta, times = times_si)
metrics_si_beta <- summarize_grid_metrics(sim_si_beta, y0 = y0_si, threshold_props = c(0.5, 0.9))
utils::write.csv(metrics_si_beta, file.path("outputs","tables","si_metrics_beta.csv"), row.names = FALSE)

safe_png(file.path("outputs","figures","si_beta_facets.png"), width = 1400, height = 800)
plot_grid_facets(sim_si_beta, vars = c("S","I"),
                 facet_label_fun = function(one) paste0("beta=", one$beta),
                 title = "SI: compare beta (fixed initial S/I)")
dev.off()

# Grid 2 (optional teaching point): scan initial I0 holding beta fixed
# (shows sensitivity to initial conditions)
I0_vals <- c(1, 5, 10, 20)
res_list <- list()
for (k in seq_along(I0_vals)) {
  I0 <- I0_vals[k]
  y0 <- c(S = sum(y0_si) - I0, I = I0)
  sim <- simulate_model("si", y0 = y0, parms = parms_si, times = times_si)
  sim$scenario_id <- k
  sim$I0 <- I0
  res_list[[k]] <- sim
}
sim_si_I0 <- do.call(rbind, res_list)
metrics_si_I0 <- do.call(rbind, lapply(seq_along(I0_vals), function(k) {
  df <- sim_si_I0[sim_si_I0$scenario_id == k, , drop=FALSE]
  m <- summarize_metrics(df, y0 = c(S = sum(y0_si) - I0_vals[k], I = I0_vals[k]),
                         threshold_props = c(0.5, 0.9))
  m$I0 <- I0_vals[k]
  m$scenario_id <- k
  m
}))
utils::write.csv(metrics_si_I0, file.path("outputs","tables","si_metrics_I0.csv"), row.names = FALSE)

safe_png(file.path("outputs","figures","si_I0_facets.png"), width = 1400, height = 800)
plot_grid_facets(sim_si_I0, vars = c("S","I"),
                 facet_label_fun = function(one) paste0("I0=", one$I0),
                 title = "SI: compare initial I0 (fixed beta)")
dev.off()

# ---------- SIR ----------
times_sir <- seq(0, 200, by = 0.5)
y0_sir <- c(S = 9990, I = 10, R = 0)

# Strategy: fix gamma, scan beta so that R0 changes cleanly
gamma_fixed <- 0.1
R0_vals <- c(1.2, 2, 3, 5)
grid_sir <- data.frame(beta = gamma_fixed * R0_vals, gamma = gamma_fixed)

sim_sir_grid <- simulate_grid("sir", y0 = y0_sir, grid = grid_sir, times = times_sir)
metrics_sir <- summarize_grid_metrics(sim_sir_grid, y0 = y0_sir)
metrics_sir$R0 <- metrics_sir$beta / metrics_sir$gamma
utils::write.csv(metrics_sir, file.path("outputs","tables","sir_metrics_R0.csv"), row.names = FALSE)

safe_png(file.path("outputs","figures","sir_R0_facets.png"), width = 1400, height = 800)
plot_grid_facets(sim_sir_grid, vars = c("S","I","R"),
                 facet_label_fun = function(one) paste0("R0=", round(one$beta/one$gamma, 2)),
                 title = "SIR: compare R0 (fix gamma, scan beta)")
dev.off()

# ---------- SEIR ----------
times_seir <- seq(0, 200, by = 0.5)
y0_seir <- c(S = 9990, E = 0, I = 10, R = 0)

# Strategy: fix beta & gamma, scan sigma (latent period = 1/sigma)
parms_base <- c(beta = 0.5, gamma = 1/3)
latent_days <- c(2, 5.2, 8, 12)
grid_seir <- data.frame(beta = parms_base[["beta"]],
                        gamma = parms_base[["gamma"]],
                        sigma = 1/latent_days)

sim_seir_grid <- simulate_grid("seir", y0 = y0_seir, grid = grid_seir, times = times_seir)
metrics_seir <- summarize_grid_metrics(sim_seir_grid, y0 = y0_seir)
metrics_seir$latent_days <- 1 / metrics_seir$sigma
utils::write.csv(metrics_seir, file.path("outputs","tables","seir_metrics_sigma.csv"), row.names = FALSE)

safe_png(file.path("outputs","figures","seir_sigma_facets.png"), width = 1400, height = 900)
plot_grid_facets(sim_seir_grid, vars = c("S","E","I","R"),
                 facet_label_fun = function(one) paste0("Latent=", round(1/one$sigma, 1), "d"),
                 title = "SEIR: compare latent period (1/sigma)")
dev.off()

message("Done. Figures in outputs/figures, tables in outputs/tables.")

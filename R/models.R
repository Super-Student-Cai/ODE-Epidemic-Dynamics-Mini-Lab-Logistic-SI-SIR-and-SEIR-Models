# Models (ODE right-hand sides) for deSolve::ode
# All models assume frequency-dependent transmission: beta * S * I / N
# Author: (you)

logistic_rhs <- function(t, state, parms) {
  N <- state[["N"]]
  r <- parms[["r"]]
  K <- parms[["K"]]
  dN <- r * N * (1 - N / K)
  list(c(N = dN))
}

si_rhs <- function(t, state, parms) {
  S <- state[["S"]]; I <- state[["I"]]
  N <- S + I
  beta <- parms[["beta"]]
  dS <- -beta * S * I / N
  dI <-  beta * S * I / N
  list(c(S = dS, I = dI))
}

sir_rhs <- function(t, state, parms) {
  S <- state[["S"]]; I <- state[["I"]]; R <- state[["R"]]
  N <- S + I + R
  beta  <- parms[["beta"]]
  gamma <- parms[["gamma"]]
  dS <- -beta * S * I / N
  dI <-  beta * S * I / N - gamma * I
  dR <-  gamma * I
  list(c(S = dS, I = dI, R = dR))
}

seir_rhs <- function(t, state, parms) {
  S <- state[["S"]]; E <- state[["E"]]; I <- state[["I"]]; R <- state[["R"]]
  N <- S + E + I + R
  beta  <- parms[["beta"]]
  sigma <- parms[["sigma"]]
  gamma <- parms[["gamma"]]
  dS <- -beta * S * I / N
  dE <-  beta * S * I / N - sigma * E
  dI <-  sigma * E - gamma * I
  dR <-  gamma * I
  list(c(S = dS, E = dE, I = dI, R = dR))
}

# Helpers for epidemiological interpretation
calc_R0 <- function(model, parms) {
  # For these simple models with frequency-dependent transmission:
  # SI/SIR/SEIR: R0 ~= beta/gamma (SEIR has same ratio under standard assumptions)
  if (!("beta" %in% names(parms))) return(NA_real_)
  if (!("gamma" %in% names(parms))) return(NA_real_)
  as.numeric(parms[["beta"]] / parms[["gamma"]])
}

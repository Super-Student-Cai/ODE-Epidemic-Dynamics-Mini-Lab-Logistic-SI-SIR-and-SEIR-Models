# results interpretation

This document summarizes how model parameters affect epidemic dynamics and how to interpret the output metrics.

## Logistic growth

Increasing the growth rate **r**:

- accelerates early exponential growth
- advances the time to reach the carrying capacity
- does not change the final equilibrium **K**

This demonstrates the classic difference between **growth speed** and **equilibrium level**.

## SI model

In the SI model there is no recovery, so:

- the number of infectious individuals increases monotonically
- the final state is **I → N** and **S → 0**

Therefore:

- peak-based metrics are not informative
- time-to-threshold metrics (`t_50`, `t_90`) are more meaningful

Increasing **β**::

- shortens the time required to infect a given fraction of the population
- increases the early exponential growth rate

Varying the initial number of infectious individuals **I₀**:

- shifts the epidemic curve earlier in time
- does **not** change the final epidemic size

This illustrates the difference between **initial conditions** and **transmission intensity**.

## SIR model

In the SIR model, 
**R₀ = β / γ**: controls whether an epidemic can occur:

- **R₀ ≤ 1**: no major outbreak
- **R₀ > 1**: epidemic growth followed by decline

As 𝑅0 increases:

- the peak number of infectious individuals (`peakI`) increases
- the peak occurs earlier (`t_peak` decreases)
- the attack rate increases

However, even for large 𝑅0, the peak prevalence remains **far below the total population size**.
- This is why `t_50` and `t_90` are often `NA`: the infectious population never reaches 50% or 90% of **N**.
- This is a **model property**, not a computational error.

This behavior reflects depletion of susceptible individuals and the self-limiting nature of SIR dynamics.

## SEIR model

In the SEIR model, the latent period is controlled by **σ**(mean latent period =1/σ).

Increasing the latent period:

- delays the epidemic peak
- reduces the peak prevalence
- slightly lowers the attack rate

This occurs because individuals spend more time in the exposed compartment before becoming infectious, which slows transmission.

As in the SIR model:

- peak prevalence remains well below 50% of the population
- therefore `t_50` and `t_90` may be `NA`

---

## Interpretation of output metrics

- `peakI`: maximum number of infectious individuals (epidemic burden on the healthcare system)
- `t_peak`: timing of the epidemic peak (planning of interventions)
- `attack_rate`: final proportion infected (overall epidemic size)
- `t_50`, `t_90`: time to reach a given infection threshold (useful for SI, less informative for SIR/SEIR)
- `mass_error_max`: numerical check of population conservation (should be close to zero)

## Key epidemiological insights

- This project illustrates several fundamental principles:
- Transmission intensity (**β**:) controls epidemic speed
- Recovery rate (**γ**) controls epidemic duration
- The basic reproduction number 𝑅0 determines outbreak potential
- Latent periods delay and dampen epidemic peaks
- Peak prevalence is typically much lower than total population size in SIR-type models

These results emphasize the importance of **mechanistic interpretation** rather than purely numerical parameter tuning.

---

## statement

This framework is designed for **conceptual learning**: it allows users to systematically explore how parameters shape epidemic trajectories, rather than to perform predictive calibration.

---
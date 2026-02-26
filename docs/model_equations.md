# Model equations

This document summarizes the mathematical formulations of the four deterministic models implemented in this project.

All transmission models use **frequency-dependent transmission**:

\[
\frac{\beta S I}{N}
\]

where \( N \) is the total population size.

---

## Logistic growth

### Equation

\[
\frac{dN}{dt} = r N \left(1 - \frac{N}{K}\right)
\]

### Variables

- \( N \): population size

### Parameters

- \( r \): intrinsic growth rate  
- \( K \): carrying capacity

### Interpretation

- Early phase: exponential growth  
- Late phase: saturation at \( K \)  
- \( r \) controls growth speed  
- \( K \) determines the equilibrium level  

---

## SI model

### Equations

\[
\frac{dS}{dt} = -\beta \frac{S I}{N}
\]

\[
\frac{dI}{dt} = \beta \frac{S I}{N}
\]

### Variables

- \( S \): susceptible individuals  
- \( I \): infectious individuals  

### Parameters

- \( \beta \): transmission rate (per unit time)

### Interpretation

- No recovery or immunity  
- \( I(t) \) increases monotonically  
- Final state: \( I \to N \), \( S \to 0 \)  
- Time-to-threshold metrics are more informative than peak metrics  

---

## SIR model

### Equations

\[
\frac{dS}{dt} = -\beta \frac{S I}{N}
\]

\[
\frac{dI}{dt} = \beta \frac{S I}{N} - \gamma I
\]

\[
\frac{dR}{dt} = \gamma I
\]

### Variables

- \( S \): susceptible  
- \( I \): infectious  
- \( R \): recovered (immune)

### Parameters

- \( \beta \): transmission rate  
- \( \gamma \): recovery rate  
- Mean infectious period: \( 1 / \gamma \)

### Derived quantity

\[
R_0 = \frac{\beta}{\gamma}
\]

### Interpretation

- \( R_0 \le 1 \): no major outbreak  
- \( R_0 > 1 \): epidemic occurs  
- Epidemic peak occurs when susceptibles are depleted  
- Peak prevalence is typically far below total population size  

---

## SEIR model

### Equations

\[
\frac{dS}{dt} = -\beta \frac{S I}{N}
\]

\[
\frac{dE}{dt} = \beta \frac{S I}{N} - \sigma E
\]

\[
\frac{dI}{dt} = \sigma E - \gamma I
\]

\[
\frac{dR}{dt} = \gamma I
\]

### Variables

- \( S \): susceptible  
- \( E \): exposed (infected but not yet infectious)  
- \( I \): infectious  
- \( R \): recovered  

### Parameters

- \( \beta \): transmission rate  
- \( \sigma \): progression rate from exposed to infectious  
- \( \gamma \): recovery rate  

Mean latent period:

\[
1 / \sigma
\]

Mean infectious period:

\[
1 / \gamma
\]

### Interpretation

- The exposed compartment introduces a **latent period**  
- Increasing the latent period delays the epidemic peak  
- Longer latent periods reduce peak prevalence  
- Final epidemic size is slightly reduced compared to SIR (for fixed \( \beta, \gamma \))  

---
## Parameter summary

| Parameter | Meaning | Unit |
|-----------|---------|------|
| β | transmission rate | time⁻¹ |
| γ | recovery rate | time⁻¹ |
| σ | progression rate (E → I) | time⁻¹ |
| r | intrinsic growth rate | time⁻¹ |
| K | carrying capacity | individuals |

## Population conservation

For SI, SIR, and SEIR:

\[
S + E + I + R = N
\]

This is verified numerically using the `mass_error_max` diagnostic.

---

## Units and assumptions

- Time is measured in arbitrary units (e.g., days)  
- \( \beta \) and \( \gamma \) have units of \( \text{time}^{-1} \)  
- Transmission is frequency-dependent  
- The population is closed (no births, deaths, or migration)  
- The models are deterministic and well-mixed  

---
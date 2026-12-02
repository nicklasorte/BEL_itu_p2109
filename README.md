# BEL_itu_p2109

MATLAB implementation of Recommendation ITU-R P.2109, "Prediction of building entry loss."

The model returns the building entry loss (BEL) that isn't exceeded with probability `p`, for a single frequency of 80 to 100,000 MHz (0.08 to 100 GHz), an elevation angle at the building facade, and a building type.

## Model

The code follows Annex 1 of Rec. ITU-R P.2109-2:

```
L = 10*log10(10^(0.1*A) + 10^(0.1*B) + 10^(0.1*C))
A = F^-1(p)*sigma1 + mu1
B = F^-1(p)*sigma2 + mu2
C = -3.0 dB
```

`F^-1` is the inverse cumulative normal distribution. The functions take frequency in MHz and convert it to GHz for the equations. The terms `mu1`, `mu2`, `sigma1`, and `sigma2` depend on frequency, and `mu1` also depends on the elevation angle. The coefficients come from Table 1 of the Recommendation.

## Files

| File | Purpose |
| --- | --- |
| `bel_itu_p2109_rev1.m` | Building entry loss in dB. Start here. |
| `bel_p2109_loss_z_rev1.m` | Vectorized core. Takes the normal quantile `z` as input and accepts a vector of frequencies in MHz. |
| `bel_p2109_distribution_rev1.m` | Full distribution of loss: CDF, PDF, mean, standard deviation, percentiles. |
| `bel_p2109_plot_distribution_rev1.m` | Plots the CDF and PDF. |
| `bel_p2109_mu_sigma_rev1.m` | The `mu1`, `sigma1`, `mu2`, and `sigma2` terms. |
| `bel_p2109_coefficients_rev1.m` | Table 1 coefficients for each building type. |
| `bel_p2109_map_rev1.m` | Maps loss over frequency, elevation angle, and probability. |
| `benchmark_bel_p2109_rev1.m` | Times the code against a toolbox reference. |
| `tests/` | One test file for each function. |

## Use

Compute the median loss of a traditional building at 3500 MHz on a horizontal path:

```matlab
loss_db = bel_itu_p2109_rev1(3500, 0.5);
```

The frequency is a single value in MHz. The probability and elevation angle combine by implicit expansion. The following call returns a 3-by-4 array of loss for three probabilities and four elevation angles in a thermally-efficient building at 3500 MHz:

```matlab
loss_db = bel_itu_p2109_rev1(3500, [0.1; 0.5; 0.9], [0 10 20 30], "thermally_efficient");
```

Get the full distribution of loss at one frequency:

```matlab
dist = bel_p2109_distribution_rev1(3500, 10, "thermally_efficient");
dist.mean_db        % mean loss
dist.percentile_db  % loss at the 1st, 5th, ... 99th percentiles
bel_p2109_plot_distribution_rev1(dist);
```

Draw the map and save it as a PNG file:

```matlab
bel_p2109_map_rev1(png_path="bel_p2109_map.png");
```

## Run the tests

```matlab
addpath(pwd)
runtests("tests")
```

## Toolbox requirements

None. The model uses base MATLAB only. The tests and the benchmark use `norminv`, `pow2db`, and `db2pow` as an independent reference, and skip that check if the toolboxes aren't installed.

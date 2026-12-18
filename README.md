# PAM versus QAM in two-user RSMA

MATLAB models for comparing finite-alphabet rate-splitting multiple access with PAM and square QAM. Reproduce the four figures or use the channel, rate and detection functions independently.

## Please cite the paper

> Á. Pendás-Recondo, J. Alberto López-Fernández and R. González Ayestarán, “On the Use of PAM versus QAM Constellations in Rate-Splitting Multiple Access,” *IEEE Wireless Communications Letters*, vol. 14, no. 3, pp. 921–925, March 2025. DOI [10.1109/LWC.2025.3528826](https://doi.org/10.1109/LWC.2025.3528826).

## Run in MATLAB

Open the repository folder in MATLAB. The code uses base MATLAB and was tested with R2025b.

```matlab
drawFigures(load("figures/results.mat"))  % View the included results
```

To repeat the experiments and save a separate copy of the results and plots, run

```matlab
d = reproduce("rerun");
```

Use `d = reproduce()` to compute only the arrays. The simulation starts from seed 2025 by default and restores the caller's random generator state. It reads no saved results. Figures 1 and 2 are deterministic. Figures 3 and 4 use Monte Carlo sampling.

## Experiments

| Figure | What is computed | Fields in the saved results |
| --- | --- | --- |
| [1](figures/figure01.pdf) | PAM minus QAM sum rate on a 100 × 100 grid of channel strength and orthogonality. Each scheme chooses its own common power fraction t. | `delta`, `mapRate`, `mapT` |
| [2](figures/figure02.pdf) | Sum and stream rates versus SNR. Optimize t at 30 dB and hold it fixed. | `rateDb`, `rates`, `rateT` |
| [3](figures/figure03.pdf) | Symbol error rates for 100,000 noise realizations per user, scheme and SNR. Optimize t at 35 dB. | `serDb`, `ser`, `serT` |
| [4](figures/figure04.pdf) | Probability of exceeding a sum rate, using 10,000 Rayleigh channel pairs per strength ratio. Optimize t for each pair. | `fadingDb`, `fadingRate`, `fadingT` |

The scheme dimension follows `d.schemes` (QAM, PAM). Rows in Figures 2 and 3 follow SNR. Figure 4 stores one channel pair per row and one strength ratio per column. A zero SER means no observed errors and is omitted on logarithmic axes.

## Try a different channel

This example changes the channel orthogonality and strength ratio, then compares the optimal power splits at 25 dB.

```matlab
g = effectiveGains(0.6, 1, 10^(-4/20));
for scheme = ["QAM","PAM"]
    [r,t] = rsmaRates(g,16,25,0:0.1:1,scheme);
    fprintf('%s   t = %.1f   sum rate = %.3f bps/Hz\n',scheme,t,r(1))
end
```

- [effectiveGains.m](effectiveGains.m) combines the original `heff` and `heff_ray` calculations. Supply ρ and both channel norms. The four outputs in each row are the two common gains followed by the two private gains, before power allocation.
- [rsmaRates.m](rsmaRates.m) implements the original `Ixy_approx` Jensen approximation in Section III-B. It factors the distance sums along the real and imaginary axes. Columns are sum rate, the smaller common rate and the two private rates. Supply a scalar t to skip optimization.
- [streamSER.m](streamSER.m) implements joint ML detection from Eq. (6). The common PAM stream is rotated by 90°. The Cartesian grid permits nearest-point detection on each axis. The first output column is the larger common SER, followed by both private SERs. Use an interior t with distinct received points.
- [reproduce.m](reproduce.m) sets the paper scenarios, SNR grids, candidate splits and sample counts. [drawFigures.m](drawFigures.m) handles plotting and export.

## Shared calculations

The code retains the original two-user model. The common stream receives power tP and each private stream receives (1 − t)P/2. Private beams use zero forcing. For PAM, the common stream is rotated by 90° so it lies on the axis perpendicular to the private stream. The power search maximizes the smaller common rate plus both private rates, as in Eq. (9).

Two rewrites speed up the calculations across figures. [effectiveGains.m](effectiveGains.m) computes the same gain magnitudes as the original beam-vector calculations from the channel norms and ρ. [rsmaRates.m](rsmaRates.m) evaluates the same Jensen approximation as the original nested loops, separating real and imaginary distances. Neither changes the power objective. The rate checks against the original functions agreed within 10⁻¹⁰ bps/Hz at the four tested channel settings.

## Reproduction notes by figure

Each section compares the linked repository figure with the published plot on pages 924–925. The archived scripts are the original MATLAB files. Some were saved with other experiment settings. All code needed to run the published scenarios is included here.

### [Figure 1](figures/figure01.pdf) · Sum-rate difference maps

**Comparison with the plots.** No material difference in either map. The repository uses a different color palette centered at zero. The black line still marks equal sum rates.

**Code changes.** The archived `Result_color_map.m` was set to M = 4 at 10 dB. [reproduce.m](reproduce.m) runs panel (a) at M = 4 and 20 dB and panel (b) at M = 16 and 30 dB. Both use the original 100 × 100 grid, with ρ from 0.3 to 0.7 and γ from −10 to 0 dB. Each scheme independently selects t from 0 to 1 in steps of 0.1.

**One value differs from the text.** Section IV reports a minimum of −0.78 bps/Hz for panel (b). The published color scale extends to approximately −0.685, which agrees with this repository. At the minimum (ρ = 0.30, γ ≈ −2.93 dB), the original `rsma_sum_rate_t_channel.m` also gives approximately −0.685. A 201 × 201 grid changes the minimum by less than 0.001 bps/Hz.

### [Figure 2](figures/figure02.pdf) · Rates with fixed power allocation

**Comparison with the plot.** No material difference. Across all six curves, the largest absolute difference at the sampled points in the published PDF was about 0.0004 bps/Hz.

**Code changes.** The archived `Result_info_mutua.m` specified t = 0.8 for QAM and 0.3 for PAM. The repository obtains the same values by maximizing the sum rate at 30 dB and holds them fixed over 0–40 dB. The channel and alphabet settings are unchanged (ρ = 0.5, γ = 0 dB, M = 16).

### [Figure 3](figures/figure03.pdf) · Uncoded symbol error rates

**Comparison with the plot.** No systematic difference identified. The Monte Carlo runs use different random draws. Across the six curves, the mean absolute SER difference per curve ranged from 0.0011 to 0.0015. The comparison excluded each curve’s final point to avoid clipping at the plot boundary.

**Code changes.** The saved settings in `Result_SER.m` describe a different channel. The repository uses Section IV and the Figure 3 caption.

| Setting | Archived script | This repository |
| --- | --- | --- |
| Channel orthogonality ρ | 0.5 | 0.7 |
| Channel strength ratio γ | 0 dB | −6 dB |
| Common fraction t for QAM / PAM | 0.8 / 0.3 | 0.4 / 0.3, optimized at 35 dB |
| Noise realizations per user, scheme and SNR | 10,000 | 100,000 |
| SNR sweep | 0–50 dB, displayed to 45 | 0–45 dB |

The archived script called `pe.m` separately for each stream and searched all 256 symbol pairs. [streamSER.m](streamSER.m) finds the nearest real and imaginary coordinates on the Cartesian grid and recovers both labels from one observation. This preserves the joint maximum-likelihood rule in Eq. (6). On identical draws at 15, 30 and 35 dB, the axis search and an exhaustive search gave identical stream error rates for both schemes. The vertical axis displays SER on a logarithmic scale.

### [Figure 4](figures/figure04.pdf) · Rayleigh fading

**Comparison with the plot.** The default follows the archived channel normalization and closely reproduces the published curves. For example, at γ = −10 dB, the published median sum rates are approximately 7.88 and 8.71 bps/Hz for QAM and PAM. The saved run gives 7.87 and 8.70.

**Code changes.** The archived `Rayleight_result.m` was set to 10 channel pairs per γ. The repository uses the paper’s 10,000 pairs at each of 0, −3, −6 and −10 dB, with M = 16 and SNR = 30 dB. The schemes share channel pairs and optimize t independently. Sorting the rates and counting exceedances replaces the toolbox function `ecdf`.

**Why the variance setting matters.** Section IV specifies twice the per-antenna variance used by the archived code. This shifts the curves and affects the paper’s statement that QAM selects t = 0 in about 60% of realizations at γ = −10 dB.

| Channel model | Per-antenna variances for users 1 and 2 | QAM selects t = 0 at −10 dB |
| --- | --- | --- |
| Archived code and repository default | 1/2 and γ²/2 | 59.69% |
| Literal Section IV description | 1 and γ² | 31.71% |

Use `d = reproduce("per_antenna",2025,1)` to run the convention stated in the text. The command runs all experiments. Only Figure 4 uses the third argument.

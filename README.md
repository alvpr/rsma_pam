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

## What changed in each figure?

**All four figures reproduce the published trends.** Two numerical details need care. In Figure 1(b), the minimum in the article text differs from the scale of its own map. In Figure 4, the published curves agree with the channel normalization in the original code, while the text specifies twice the power per antenna.

The **published figures** are the plots on pages 924–925 of the article. The **archived scripts** are the original MATLAB files, some saved with settings for other experiments. **This repository** contains the six MATLAB files needed to compute and plot the results. The archived scripts are named below for traceability. You do not need them to run the code.

### [Figure 1](figures/figure01.pdf) · Where does PAM outperform QAM?

**Result.** Both maps reproduce the published regions of PAM and QAM superiority. The black contour marks equal sum rates. Positive values of ΔR = Rsum(PAM) − Rsum(QAM) favor PAM. The repository uses a different color palette centered at zero, so compare the contour and numerical values across versions.

| Panel | Published range in the text (bps/Hz) | Repository range (bps/Hz) |
| --- | --- | --- |
| (a) M = 4, 20 dB | −0.20 to 0.74 | −0.198 to 0.737 |
| (b) M = 16, 30 dB | −0.78 to 1.40 | −0.685 to 1.399 |

**What changed in the code?** The archived `Result_color_map.m` was set to M = 4 at 10 dB. [reproduce.m](reproduce.m) runs both published settings on the same 100 × 100 grid, with ρ from 0.3 to 0.7 and γ from −10 to 0 dB. At each point, PAM and QAM independently maximize the sum rate over the same eleven values of t from 0 to 1 in steps of 0.1. The rate formula and search are unchanged.

**Why does the minimum in (b) differ?** The published color bar extends about 0.185 bps/Hz below its −0.5 tick, placing its lower end near −0.685. At the repository minimum (ρ = 0.30, γ ≈ −2.93 dB), the original `rsma_sum_rate_t_channel.m` also gives 11.0868 for PAM and 11.7713 for QAM. A finer 201 × 201 grid gives a minimum within 0.001 bps/Hz of this value. The evidence points to a reporting difference in the article text. This calculation involves no Monte Carlo sampling.

### [Figure 2](figures/figure02.pdf) · Rates with fixed power allocation

**Result.** No material difference from the published curves. At 30 dB, the QAM and PAM sum rates are 11.9740 and 11.9067 bps/Hz. Their difference, PAM minus QAM, rounds to the published −0.07 bps/Hz. Across the six curves, the largest difference from the sampled vertices in the PDF was about 0.0004 bps/Hz.

**What changed in the code?** The archived `Result_info_mutua.m` set t directly to 0.8 for QAM and 0.3 for PAM. The repository computes these same values by maximizing the sum rate at 30 dB. It then **holds them fixed** over 0–40 dB, as in the paper. The channel and alphabets are unchanged (ρ = 0.5, γ = 0 dB, M = 16). The two private rates coincide because the channel strengths are equal.

### [Figure 3](figures/figure03.pdf) · Uncoded symbol error rates

**Result.** The reproduced curves follow the published ordering and trends. In particular, PAM gives user 1 the lowest private-stream SER. The individual error counts vary with the random draws. Across the six curves, the mean absolute SER difference per curve was 0.0011–0.0015 at the compared PDF vertices, excluding the last point of each curve to avoid plot clipping. At the 35 dB design point the sum rates are 11.70 bps/Hz for QAM and 11.96 for PAM, as reported.

**Which settings changed?** Running the archived `Result_SER.m` as saved would simulate a different channel. The repository uses the scenario in Section IV and the Figure 3 caption.

| Setting | Archived script | This repository |
| --- | --- | --- |
| Channel orthogonality ρ | 0.5 | 0.7 |
| Channel strength ratio γ | 0 dB | −6 dB |
| Common fraction t for QAM / PAM | 0.8 / 0.3 | 0.4 / 0.3, optimized at 35 dB |
| Noise realizations per user, scheme and SNR | 10,000 | 100,000 |
| SNR sweep | 0–50 dB, displayed to 45 | 0–45 dB |

**Did the detector change?** The decision rule is still joint maximum likelihood, Eq. (6). The archived script called `pe.m` separately for each stream, with an exhaustive search over all 256 symbol pairs per observation. [streamSER.m](streamSER.m) finds the nearest real and imaginary coordinates and recovers both labels from the same observation. This gives the same nearest point on these Cartesian grids. The common curve uses the larger of the two users’ common SERs. The plot uses a logarithmic SER axis in place of plotting log₁₀(SER) on a linear axis.

On identical draws at 15, 30 and 35 dB, the faster detector and an exhaustive 256-point search returned identical stream error rates for both schemes. Sharing observations changes the random counts compared with separate runs, while preserving each stream’s error probability.

### [Figure 4](figures/figure04.pdf) · Rayleigh fading and channel normalization

**Result.** The default reproduces the published curves and the preference for PAM at high channel disparity. At γ = −10 dB, the paper reports that the optimum is t = 0 (no common stream) in approximately 60% of QAM cases and fewer than 1% of PAM cases. The saved run gives **59.69% for QAM and 0.63% for PAM**.

**What changed in the code?** The archived `Rayleight_result.m` was set to 10 channel pairs per γ. The repository uses the paper’s 10,000 pairs at each of 0, −3, −6 and −10 dB, with M = 16 and SNR = 30 dB. Each pair is shared by PAM and QAM, with t optimized separately for each scheme. Sorting the rates and counting exceedances replaces the toolbox function `ecdf`.

**Which normalization is used?** The default retains the original script’s division by the number of transmit antennas, Nₜ = 2. Section IV gives different variances for the individual channel coefficients. This distinction affects the curves because doubling the channel power adds about 3 dB to the received SNR.

| Convention | Variance per antenna, users 1 and 2 | Mean squared channel norms | QAM selects t = 0 at −10 dB |
| --- | --- | --- | --- |
| Archived code and repository default | 1/2 and γ²/2 | 1 and γ² | 59.69% |
| Literal Section IV description | 1 and γ² | 2 and 2γ² | 31.71% |

The choice also shows up in the sum rate at which the plotted probability is 0.5. At −10 dB the published medians are approximately 7.88 bps/Hz for QAM and 8.71 for PAM. The default yields 7.87 and 8.70. Using the per-antenna variances in the text gives 9.24 and 9.86.

To run the second convention, use `d = reproduce("per_antenna",2025,1)`. The command runs all experiments. Only Figure 4 uses the third argument.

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

Use `d = reproduce()` to compute only the arrays. The simulation starts from seed 2025 by default and restores the caller's random generator state. It reads no saved results. The included figures are new simulations.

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

## Comparison with the article

**Figures 1–3.** Figure 1(a) ranges from −0.20 to 0.74 bps/Hz as reported. In 1(b), the maximum is 1.40. The minimum is −0.685 in both the supplied rate calculation and this implementation, compared with −0.78 in the text. The cause remains unresolved. Figure 2 reproduces t = 0.8 for QAM and 0.3 for PAM, with a sum-rate difference of −0.067 bps/Hz at 30 dB. Figure 3 reproduces t = 0.4 and 0.3, giving 11.70 and 11.96 bps/Hz at 35 dB.

**Figure 4.** The default follows the supplied `Rayleight_result.m`. Each antenna has variance 1/2 for user 1 and γ²/2 for user 2. This gives average squared channel norms of 1 and γ². At −10 dB, t = 0 occurs in 59.69% of QAM draws and 0.63% of PAM draws, consistent with the paper's approximately 60% and below 1%. Section IV instead states per-antenna variances of 1 and γ². To use that convention, run `d = reproduce("per_antenna",2025,1)`. Only Figure 4 depends on this option.

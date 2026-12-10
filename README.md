# Limited constancy of liquid composition judgments across lighting directions

MATLAB code and data to reproduce the figures of the manuscript *Limited
constancy of liquid composition judgments across lighting directions*
(Takuma Morimoto, Peter Fairhurst, Joshua S. Harvey, Lexi Reynard, Li Shiwen,
Allie C. Schneider and Hannah E. Smithson). Observers viewed pairs of
high dynamic range (HDR) photographs of real liquids on an HDR display and
judged which looked milkier. Five milk concentrations (M1–M5) were crossed
with five lighting directions (A1 = back lit to A5 = front lit), for milk in
water (Experiment 1) and milk in a weak coffee solution (Experiment 2).
Perceptual scales were estimated by maximum likelihood conjoint measurement
(MLCM) and compared with image statistics computed from the same stimuli.

Each `fig*.m` script in the repository root regenerates one figure from the
data in [`data/`](data/) and writes it (PDF and PNG) into `figs/`. The two
experiments are reported separately in the paper, with the same sequence of
figures: Figure 1 shows the geometry of the photographs, Figures 2–7 belong to
Experiment 1 and Figures 8–12 to Experiment 2; Figures 13 and 14 combine the
two experiments. Figure A1 of the appendix, an illustration of how the image
statistics are computed, is not regenerated here.

---

## 1. System requirements

* **Operating system:** Windows, macOS or Linux (tested on macOS 26).
* **MATLAB:** R2020a or newer (tested on R2025b).
* **Required toolbox:** Statistics and Machine Learning Toolbox (`corr`,
  `prctile`, `zscore`, `ttest`, `skewness`, `kurtosis`).
  Refitting the perceptual scales (`fit_mlcm_scales.m`, optional) also needs
  the Optimization Toolbox (`fmincon`).

Nothing has to be downloaded: every helper function is bundled in
[`utils/`](utils/), including Stephen Cobeldick's `brewermap` (BSD licence,
see the file header).

## 2. Installation

```
git clone https://github.com/takuma929/translucency_hdr.git
```

No build step. Every script resolves its paths relative to its own location
and adds `utils/` to the path, so it can be run from any working folder.

## 3. Regenerate all figures

In MATLAB, make the repository the current folder and run:

```matlab
run_all
```

This runs every figure script in turn and writes the figures into `figs/`.
The Command Window reports, for each figure, the statistics quoted in the
paper (group-mean scale values, agreement between observers, the size of the
lighting effect, the image statistics that best follow the judgements and
the fits of the two lightness signals). The full set takes about a minute.

To regenerate a single figure, run its script by name, e.g.

```matlab
fig4_group_scale_exp1
```

Every figure is built at the size it is printed at, either two columns
(17.8 cm) or one column (8.9 cm) wide (`utils/fig_parameters.m`), and
exported complete, with its panel letters, as one PNG and one PDF. The PNG
is 600 dpi for one-column figures and 560 dpi for two-column figures, which
keeps the image under 4000 px wide: MATLAB's `print` rasterises in 4000-px
tiles and clips markers that straddle a tile boundary.

The manuscript and its figure slides are assembled from `figs/` by scripts
kept with the manuscript drafts, outside this repository.

## 4. Figure scripts

| Script | Figure | Content |
| --- | --- | --- |
| `fig1_photography_geometry.m` | 1 | Geometry of the photographs: camera, glass and the five positions of the light source |
| `fig2_stimuli_exp1.m` | 2 | The 25 stimuli of Experiment 1 (milk in water) |
| `fig3_model_framework.m` | 3 | From a stimulus image to image statistics: regions of interest, examples of the statistics, and the table of statistics that is compared with the perceptual scale |
| `fig4_group_scale_exp1.m` | 4 | Experiment 1: group-mean perceptual scale against milk concentration and against lighting direction; lighting effect at each concentration |
| `fig5_individual_scales_exp1.m` | 5 | Experiment 1: perceptual scales of the individual observers |
| `fig6_additive_model_exp1.m` | 6 | Experiment 1: additive conjoint model, contributions of milk concentration and lighting direction |
| `fig7_image_statistics_exp1.m` | 7 | Experiment 1: variance explained by each image statistic; lightness of the liquid body and of the liquid surface; constancy signals (R² with milk level against R² with the judgments); weights of individual observers |
| `fig8_stimuli_exp2.m` | 8 | The 25 stimuli of Experiment 2 (milk in coffee) |
| `fig9_group_scale_exp2.m` | 9 | Experiment 2: as Figure 4 |
| `fig10_individual_scales_exp2.m` | 10 | Experiment 2: as Figure 5 |
| `fig11_additive_model_exp2.m` | 11 | Experiment 2: as Figure 6 |
| `fig12_image_statistics_exp2.m` | 12 | Experiment 2: as Figure 7, with the comparison of the two experiments |
| `fig13_observer_statistics.m` | 13 | Both experiments: R² of every statistic for every observer, the best statistic of each observer named |
| `fig14_cue_integration.m` | 14 | Both experiments: one linear model of perceived milkiness for the 50 stimuli, combinations of statistics against the body lightness alone, cross-validated with each milk-by-lighting condition held out from both experiments together |

The scripts of the two experiments call the same functions in
[`utils/`](utils/) with a different experiment name: `draw_stimulus_figure`,
`draw_group_scale_figure`, `draw_individual_figure`, `draw_additive_figure`
and `draw_statistics_figure`. The analysis that relates the image statistics
to the perceptual scales is `utils/statistics_analysis.m`; the model that
combines statistics across both experiments (Figure 14) is
`utils/cue_integration.m`.

The inferential statistics quoted in the paper (repeated-measures ANOVA,
t tests, Wilcoxon signed-rank tests, likelihood-ratio tests of the saturated
against the additive conjoint model, between-experiment comparisons, the
cue-integration models against the body lightness) are printed by

```matlab
statistical_tests
```

which `run_all` also calls last. The likelihood-ratio tests refit the two
conjoint models from the raw responses, so this step takes about a minute.
`discussion_statistics.m` prints the descriptive statistics behind the
General discussion that are not reported in the Results (the number of
perceptual scales with a large lighting effect, the lightness of the liquid
body against the liquid surface, and how well each observer's best statistic
and the two lightness signals transfer from one experiment to the other); run it by hand.
`stimulus_luminance.m` prints the luminance of the white paper and of the
stimulus images as sent to the HDR display (cd/m², section 2.2 of the paper);
`run_all` calls it after the figures (it reads the 1.3 GB stimulus file, which
is not distributed, and is skipped without it). Observers are labelled S1,
S2, ... in the figures (`utils/observer_labels.m`); an observer who took part
in both experiments has the same label in both.

Three scripts are not figure scripts. `fit_mlcm_scales.m` refits the MLCM
scales from the raw responses and overwrites `data/mlcm_scales/` (5.2).
`split_half_reliability.m` fits the saturated model to halves of each
observer's sessions and writes the reliability of every scale (the reference
line of Figure 13) to `data/mlcm_scales/mlcm_split_half.mat` (5.2).
`compute_image_stats.m` recomputes the image statistics from the stimulus
images and overwrites `data/image_stats/` (5.3); it needs the full-resolution
images, which are not in the repository (5.5).

## 5. Data

[`data/`](data/) holds everything the figure scripts read. Throughout,
conditions are named `M<m>A<a>`: milk level `m` (1 = most dilute) and
lighting direction `a` (1 = back lit, 5 = front lit). Experiment 1 is called
`milk_only` and Experiment 2 `coffee` in file and variable names.

### 5.1 Raw responses (`data/mlcm_responses/`)

One folder per observer (20 observers, anonymous codes), one file per
session: `<ID>/<ID>_<experiment><session>.mat`, where `<experiment>` is 1
(milk in water) or 2 (milk in coffee) and `<session>` is 1–4. Thirteen
observers took part in Experiment 1 and seventeen in Experiment 2, ten of
them in both. The codes `S01`–`S19` are the observers S1–S19 of the figures.
Observer `S11x` completed only three sessions per experiment and is excluded
from all analyses (`utils/analysis_config.m`).

Each file holds a 300 × 4 matrix `resp`, one row per trial (every pair of the
25 stimuli once): the indices (1–25) of the two stimuli shown, the response
(0 or 1) and the response time in seconds. `utils/relabelMLCMTrials.m`
converts the stimulus indices into the milk and lighting levels of the two
stimuli, the form used for fitting.

### 5.2 Perceptual scales (`data/mlcm_scales/`)

The output of `fit_mlcm_scales.m`, shipped so that the figures can be
redrawn without the hour-long bootstrap:

| File | Variables |
| --- | --- |
| `mlcm_scale_sat.mat` | `scale_sat_mean`, `scale_sat_std`: saturated model; `rep_summary`: sessions per observer; `n_boot` |
| `mlcm_scale_add.mat` | `scale_add_mean`, `scale_add_std`: additive model; `n_boot` |
| `mlcm_split_half.mat` | `reliability.(experiment).(observer)`: split-half reliability of the saturated scale (mean correlation between the scales fitted to two halves of the sessions, over the three ways of pairing four sessions, Spearman-Brown corrected); `r_half`, `splits`, `n_trials` (from `split_half_reliability.m`) |

`scale_*_mean.(experiment).(observer).(MxAy)` is the mean and
`scale_*_std` the standard deviation of the scale value over 1000 parametric
bootstrap samples (random seed fixed, `rng(0)`).

### 5.3 Image statistics (`data/image_stats/`)

308 statistics of each stimulus, computed by `compute_image_stats.m` from the
CIE XYZ images within the three regions of interest (5.4). They are shipped
so that the figures can be redrawn without the stimulus images:

* `image_stats.mat`: `stats.(experiment).(family).(region).(name).(MxAy)`

Before anything is computed, each channel of the image is passed through a
3 × 3 median filter (single-pixel noise). CIELAB values are relative to the
white paper of the same image, so *L\** = 100 is the paper; saturation is
chroma divided by lightness; luminance is relative to the paper; spatial
frequency is in cycles per pixel (c/px). Within a region, values are clipped
to their 0.5th–99.5th percentile range before moments and spectra are
computed, so that small specular highlights do not dominate.
`utils/image_statistics.m` is the definition of every statistic.

| Family | Regions | Statistics |
| --- | --- | --- |
| `chromatic` (47 per region) | cup, surface, subsurface | For each of `Lstar`, `Astar`, `Bstar`, `Chroma`, `Saturation`: `Mean`, `Median`, `Q1`, `Q3`, `Std`, `Skew`, `Kurt`, `P01`, `P99` over the pixels of the region; `Hue_Mean`, `Hue_Std` (chroma-weighted circular mean and standard deviation of the hue angle, degrees) |
| `frequency` (28 per region) | cup, surface, subsurface | Luminance image. `rmsContrast` (standard deviation / mean); `michelsonContrast` (from the 1st and 99th percentiles); `rmsLow`, `rmsLowToMid`, `rmsMidToHigh`, `rmsHigh` (rms contrast below 1/64, 1/64–1/16, 1/16–1/4 and above 1/4 c/px); `LowToHighRatio` (energy below / above 1/16 c/px); `betaSlope` (slope of the amplitude spectrum, 1/128–1/4 c/px); `spectralFlatness`; `f95` (frequency below which 95% of the energy lies); `orientationEntropy`, `orientationConcentration`; `NPS_*`, `NMS_*` (shape of the radial power and amplitude spectrum, normalized to its maximum: `Mean`, `Median`, `Q1`, `Q3`, `Std`, `Skew`, `Kurt`); `haziness`, `hazinessStd` (mean and SD over pairs of 16 × 16 pixel blocks of ‖H_i − H_j‖₁ / ‖H_i + H_j‖₁ between the blocks' lightness histograms; the haziness contrast of Vitor, Shaus & Cardoso, 2023) |
| `saturation` (7 per region) | cup, surface, subsurface | Saturation image: `rmsContrast`, `LowToHighRatio`, `betaSlope`, `spectralFlatness`, `f95`, `orientationEntropy`, `orientationConcentration` (the spatial-frequency measures applied to the saturation image; shown with the spatial-frequency family in Figures 7, 12 and 13; counted as chromatic) |
| `structure` (14 per region, plus 16 for the subsurface) | cup, surface, subsurface | `vertGradient`, `horzGradient` (change of *L\** from top to bottom and from left to right of the region) and the same for `Astar`, `Bstar`, `Chroma`, `Saturation` (`vertGradient_Bstar`, ...); `edgeDensity` (mean gradient magnitude of *L\**, over the pixels more than 2 px inside the region); `highlightFraction` (pixels brighter than the paper); `corrLightnessSaturation`, `corrLightnessBstar` (correlation across pixels). Subsurface only, after Chadwick et al. (2018): the profile of `Saturation`, `Lstar`, `Bstar` and `Chroma` down a vertical line through the liquid body (mean over the central third of its width, upper 85% of its depth), summarised by `lineSpaceConstant_*` (space constant of a single exponential fitted to the profile, in units of the depth analysed, bounded at 2) and `lineGradient_*` (linear slope per unit depth); and the same across a horizontal line from the left to the right side (mean over the central third of the body's height, full width): `horzLineSpaceConstant_*` (the better of the exponentials starting from the left and from the right, since the glow of a backlit liquid is on the side away from the light) and `horzLineGradient_*` (slope per unit width, left to right) |
| `relational` (4) | liquid | `contrastSurfaceSubsurface` (luminance contrast between surface and subsurface); `deltaE_SurfaceSubsurface`, `deltaE_SubsurfacePaper` (CIELAB differences of the region means); `seeThroughContrast` (contrast between 1/64 and 1/4 c/px in the subsurface relative to the background) |

### 5.4 Regions of interest (`data/roi_masks/`)

The three image regions are one template of the glass, measured on a
reference image (`utils/roi_template.m`), placed at the position of the glass
in each image. `glass_pose.csv` lists that position for each of the 50
stimuli: `cx`, the horizontal centre of the glass, and `dy`, its vertical
offset from the reference image, both in pixels of the full-resolution
(896 × 923) image. Images of one mixture taken without moving the glass share
a `placement` number and one estimate; `cx_image` and `dy_image` are the
estimates from the single image. `utils/roi_masks.m` turns a position into
the masks of the cup, the liquid surface and the liquid subsurface.

### 5.5 Stimulus images

`data/stimuli_srgb.mat` holds `srgb.(experiment).(MxAy)`, a tone-mapped
uint8 sRGB rendition of each of the 50 stimuli at half of the original
resolution, used by Figures 2 and 8. `data/stimulus_example.mat` holds one
stimulus (Experiment 1, M3A2) at full resolution, as a CIE XYZ image (`XYZ`)
and its sRGB rendition (`rgb`), used by Figure 3. For the renditions, each
image was white-balanced to its own white paper, the paper was given the
same value in every image, and the values brighter than the paper were
compressed with a smooth shoulder rather than clipped. The HDR stimuli
themselves (CIE XYZ images, 1.3 GB) and the bracketed raw photographs they
were built from (35 GB) are not distributed because of their size. They are
available from the authors on request, as are the code that presented the
experiments, the calibration of the camera and the display, and the scripts
that prepared the stimulus images.

## 6. Third-party code

* `utils/MLCM_MLE.m`, `utils/objMLCM.m`: MLCM fitting by Joshua Harvey.
* `utils/relabelMLCMTrials.m`: by ACH (2020).
* `utils/brewermap.m`: Stephen Cobeldick (BSD licence, see the file header).

## 7. Citation

If you use this code or data, please cite the paper (details will be added on
publication) and this repository.

## 8. License

Released under the [MIT License](LICENSE).

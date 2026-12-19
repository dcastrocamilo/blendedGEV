

<!-- README.md is generated from README.qmd. Please edit that file -->

# blendedGEV

<!-- badges: start -->

<!-- badges: end -->

> **Work in progress.** The package is under active development:
> functions, arguments and results may change without notice, and it is
> not yet ready for use in applied work.

blendedGEV is an R package for the blended generalised extreme value
(bGEV) distribution. It formalises, expands and tests the functions
available in the [bGEV](https://github.com/dcastrocamilo/bGEV)
repository, which holds the R code that reproduces the simulation
studies and the data application in Castro-Camilo et al.
([2022](#ref-castro-camilo2022)). That code was written to reproduce the
article, and this package turns it into documented, tested functions for
general use. Related work on the bGEV distribution includes Vandeskog et
al. ([2021](#ref-vandeskog2021)) and Vandeskog et al.
([2022](#ref-vandeskog2022)).

## Installation

You can install the development version of blendedGEV from
[GitHub](https://github.com/dcastrocamilo/blendedGEV) with:

``` r
# install.packages("pak")
pak::pak("dcastrocamilo/blendedGEV")
```

## Usage

The bGEV functions follow the R convention for distributions: `dbgev()`
gives the density, `pbgev()` the distribution function, `qbgev()` the
quantile function and `rbgev()` random values. They take the location
`mu`, scale `sigma` and shape `xi` of the GEV part, with `xi >= 0`, and
the settings of the blending region, by default `p_a = 0.1`, `p_b = 0.2`
and `c_beta = 5`. The package also has `dgev()`, `pgev()` and `qgev()`
for the GEV.

``` r
library(blendedGEV)

## Density and distribution function
dbgev(c(5, 10, 15), mu = 10, sigma = 2, xi = 0.2)
#> [1] 5.989214e-07 1.839397e-01 3.847968e-02
pbgev(c(5, 10, 15), mu = 10, sigma = 2, xi = 0.2)
#> [1] 6.341434e-08 3.678794e-01 8.766151e-01

## Quantiles and random values
qbgev(c(0.05, 0.15, 0.5), mu = 10, sigma = 2, xi = 0.2)
#> [1]  8.001841  8.800257 10.760561
set.seed(1)
rbgev(5, mu = 10, sigma = 2, xi = 0.2)
#> [1]  9.451141 10.023102 11.241115 15.969485  9.101611
```

Above the quantile of probability `p_b`, the bGEV equals the GEV, so
both give the same return levels, such as the 100-year return level for
annual maxima:

``` r
c(
    bGEV = qbgev(1 - 1 / 100, mu = 10, sigma = 2, xi = 0.2),
    GEV = qgev(1 - 1 / 100, mu = 10, sigma = 2, xi = 0.2)
)
#>     bGEV      GEV 
#> 25.09365 25.09365
```

Below the quantile of probability `p_a`, the bGEV has a Gumbel tail, and
unlike the GEV it has no lower endpoint. The GEV endpoint is
`mu - sigma / xi`, so raising `xi` from 0.2 to 0.5 moves it from 0 to 6.
An observation at 6 then has log density `-Inf` under the GEV (second
column), but a finite one under the bGEV:

``` r
xi <- c(0.2, 0.5)
rbind(
    bGEV = log(dbgev(6, mu = 10, sigma = 2, xi = xi)),
    GEV = log(dgev(6, mu = 10, sigma = 2, xi = xi))
)
#>            [,1]      [,2]
#> bGEV  -7.698533 -12.00729
#> GEV  -10.488276      -Inf
```

The vignette, `vignette("blendedGEV")`, introduces the GEV, its
limitations, the bGEV and its caveats.

## References

<div id="refs" class="references csl-bib-body hanging-indent">

<div id="ref-castro-camilo2022" class="csl-entry">

Castro-Camilo, Daniela, Raphaël Huser, and Håvard Rue. 2022. “Practical
Strategies for Generalized Extreme Value-Based Regression Models for
Extremes.” *Environmetrics* 33 (6): e2742.
<https://doi.org/10.1002/env.2742>.

</div>

<div id="ref-vandeskog2021" class="csl-entry">

Vandeskog, Silius M., Sara Martino, and Daniela Castro-Camilo. 2021.
“Modelling Block Maxima with the Blended Generalised Extreme Value
Distribution.” In *Proceedings of the 22nd European Young Statisticians
Meeting*, edited by Andreas Makridis, Fotios S. Milienos, Panagiotis
Papastamoulis, Christina Parpoula, and Athanasios Rakitzis. Panteion
University of Social and Political Sciences.
<https://www.eysm2021.panteion.gr/files/Proceedings_EYSM_2021.pdf>.

</div>

<div id="ref-vandeskog2022" class="csl-entry">

Vandeskog, Silius M., Sara Martino, Daniela Castro-Camilo, and Håvard
Rue. 2022. “Modelling Sub-Daily Precipitation Extremes with the Blended
Generalised Extreme Value Distribution.” *Journal of Agricultural,
Biological and Environmental Statistics* 27 (4): 598–621.
<https://doi.org/10.1007/s13253-022-00500-7>.

</div>

</div>

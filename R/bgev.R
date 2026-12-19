#' Density of the blended generalised extreme value (bGEV) distribution
#'
#' Density of the bGEV distribution with location `mu`, scale `sigma` and
#' shape `xi`, which blends the lower tail of a Gumbel distribution with the
#' upper tail of a GEV distribution.
#'
#' The bGEV distribution function is
#' \deqn{H(x) = F(x)^{w(x)} G(x)^{1 - w(x)},}
#' where \eqn{F} is the GEV distribution function with parameters `mu`,
#' `sigma` and `xi`, and \eqn{G} is a Gumbel distribution function that
#' agrees with \eqn{F} at the quantiles \eqn{a = F^{-1}(p_a)} and \eqn{b =
#' F^{-1}(p_b)}. The weight \eqn{w} is the distribution function of a
#' Beta(`c_beta`, `c_beta`) distribution evaluated at \eqn{(x - a)/(b - a)}, so
#' the bGEV equals \eqn{G} below \eqn{a} and \eqn{F} above \eqn{b}. Unlike the
#' GEV, the bGEV has no lower endpoint, whatever the parameters.
#'
#' The density is the derivative of \eqn{H}, computed from the derivative of
#' \eqn{\log H}. With `c_beta > 1`, it is continuous at \eqn{a} and \eqn{b}.
#'
#' @param x Vector of quantiles.
#' @param mu Location parameter of the GEV part.
#' @param sigma Scale parameter of the GEV part, positive.
#' @param xi Shape parameter, non-negative.
#' @param p_a,p_b Probabilities that define the blending region, with `0 <
#'     p_a < p_b < 1`.
#' @param c_beta Shape of the Beta weight function, used for both of its
#'     parameters.
#'
#' @return Vector of densities. Arguments `x`, `mu`, `sigma` and `xi` are
#'     recycled to a common length.
#'
#' @references Castro-Camilo, D., Huser, R. and Rue, H. (2022). Practical
#'     strategies for generalized extreme value-based regression models for
#'     extremes. *Environmetrics*, 33(6), e2742. \doi{10.1002/env.2742}
#'
#' @seealso [dgev()] for the GEV.
#'
#' @examples
#' dbgev(c(-1, 0, 1), mu = 0, sigma = 1, xi = 0.2)
#'
#' ## Same as the GEV above b
#' b <- qgev(0.2, mu = 0, sigma = 1, xi = 0.2)
#' x <- b + c(0.5, 1, 2)
#' dbgev(x, mu = 0, sigma = 1, xi = 0.2) - dgev(x, mu = 0, sigma = 1, xi = 0.2)
#'
#' @importFrom stats pbeta dbeta
#' @export
dbgev <- function(x, mu, sigma, xi, p_a = 0.1, p_b = 0.2, c_beta = 5) {
    check_scale(sigma)
    if (any(xi < 0, na.rm = TRUE)) {
        stop("`xi` must be non-negative.", call. = FALSE)
    }
    if (length(p_a) != 1 || length(p_b) != 1) {
        stop("`p_a` and `p_b` must be single numbers.", call. = FALSE)
    }
    if (!(0 < p_a && p_a < p_b && p_b < 1)) {
        stop("`p_a` and `p_b` must satisfy 0 < p_a < p_b < 1.", call. = FALSE)
    }
    if (!(length(c_beta) == 1 && c_beta > 0)) {
        stop("`c_beta` must be a single positive number.", call. = FALSE)
    }
    ## Quantiles that bound the blending region
    a <- qgev(p_a, mu, sigma, xi)
    b <- qgev(p_b, mu, sigma, xi)
    ## Gumbel that agrees with the GEV at a and b
    sg <- (b - a) / (log(-log(p_a)) - log(-log(p_b)))
    mg <- a + sg * log(-log(p_a))
    z <- (x - mg) / sg
    g <- exp(-z - exp(-z)) / sg
    lg <- -exp(-z)
    ## Beta weight and its derivative
    u <- (x - a) / (b - a)
    w <- pbeta(u, c_beta, c_beta)
    dw <- dbeta(u, c_beta, c_beta) / (b - a)
    ## Density in the blending region, from the derivative of log H
    lf <- log(pgev(x, mu, sigma, xi))
    f <- dgev(x, mu, sigma, xi)
    h <- exp(w * lf + (1 - w) * lg) *
        (dw * (lf - lg) + w * f / exp(lf) + (1 - w) * g / exp(lg))
    ifelse(x <= a, g, ifelse(x >= b, f, h))
}

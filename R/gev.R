#' The generalised extreme value (GEV) distribution
#'
#' Density, distribution function and quantile function of the GEV
#' distribution with location `mu`, scale `sigma` and shape `xi`.
#'
#' The GEV distribution function is
#' \deqn{F(x) = \exp\{-[1 + \xi (x - \mu)/\sigma]^{-1/\xi}\},}
#' defined for \eqn{1 + \xi (x - \mu)/\sigma > 0}. The case \eqn{\xi = 0} is
#' the Gumbel distribution, \eqn{F(x) = \exp\{-\exp[-(x - \mu)/\sigma]\}}.
#' Outside the support, the density is 0 and the distribution function is 0
#' or 1.
#'
#' @param x Vector of quantiles.
#' @param p Vector of probabilities.
#' @param mu Location parameter.
#' @param sigma Scale parameter, positive.
#' @param xi Shape parameter.
#'
#' @return `dgev()` gives the density, `pgev()` the distribution function and
#'     `qgev()` the quantile function. Arguments are recycled to a common
#'     length.
#'
#' @references Coles, S. (2001). *An Introduction to Statistical Modeling of
#'     Extreme Values*. Springer, London. \doi{10.1007/978-1-4471-3675-0}
#'
#' @seealso [dbgev()] for the blended GEV.
#'
#' @examples
#' dgev(c(-1, 0, 1), mu = 0, sigma = 1, xi = 0.2)
#' pgev(c(-1, 0, 1), mu = 0, sigma = 1, xi = 0.2)
#' qgev(c(0.1, 0.5, 0.9), mu = 0, sigma = 1, xi = 0.2)
#'
#' @name gev
NULL

#' @rdname gev
#' @export
dgev <- function(x, mu, sigma, xi) {
    check_scale(sigma)
    xi <- rep_len(xi, max(lengths(list(x, mu, sigma, xi))))
    z <- (x - mu) / sigma
    t <- pmax(1 + xi * z, 0)
    ifelse(
        xi == 0,
        exp(-z - exp(-z)) / sigma,
        ifelse(t > 0, t^(-1 / xi - 1) * exp(-t^(-1 / xi)) / sigma, 0)
    )
}

#' @rdname gev
#' @export
pgev <- function(x, mu, sigma, xi) {
    check_scale(sigma)
    xi <- rep_len(xi, max(lengths(list(x, mu, sigma, xi))))
    z <- (x - mu) / sigma
    ifelse(
        xi == 0,
        exp(-exp(-z)),
        exp(-pmax(1 + xi * z, 0)^(-1 / xi))
    )
}

#' @rdname gev
#' @export
qgev <- function(p, mu, sigma, xi) {
    check_scale(sigma)
    xi <- rep_len(xi, max(lengths(list(p, mu, sigma, xi))))
    if (any(p < 0 | p > 1, na.rm = TRUE)) {
        stop("`p` must be between 0 and 1.", call. = FALSE)
    }
    ifelse(
        xi == 0,
        mu - sigma * log(-log(p)),
        mu + sigma * ((-log(p))^(-xi) - 1) / xi
    )
}

## Stops when a scale parameter is not positive
check_scale <- function(sigma) {
    if (any(sigma <= 0, na.rm = TRUE)) {
        stop("`sigma` must be positive.", call. = FALSE)
    }
    invisible(sigma)
}

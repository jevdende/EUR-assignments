import numpy as np


def run_simulation_gmv(beta, mu_f, sigma_f, sigma2_epsilon, T, N, no_simulations):
    iota = np.ones(N).reshape(-1, 1)
    weights = np.zeros((N, no_simulations))

    sigma_f = sigma_f / np.sqrt(12)  # Convert to monthly data
    mu_f = mu_f / 12  # Convert to monthly data
    sigma2_epsilon = sigma2_epsilon / 12  # Convert to monthly data

    for i in range(0, no_simulations):
        # Draw the factor from a normal distribution
        f = np.random.normal(mu_f, sigma_f, T).reshape(-1, 1).T

        # Draw epsilon from the normal distribution
        epsilon = np.random.multivariate_normal(np.zeros(N), sigma2_epsilon, T).T

        # Calculate the excess returns
        R = beta * f + epsilon

        # Calculate sample moments
        mu_hat = np.mean(R, axis=1).reshape(-1,1)
        sigma_hat = np.cov(R, ddof=1)

        # Calculate weights
        sigma_hat_inverse = np.linalg.inv(sigma_hat)
        weight_gmv = sigma_hat_inverse @ iota / (iota.T @ sigma_hat_inverse @ iota)
        weights[:, i] = weight_gmv.reshape(N)

    return weights


def run_simulation_bs(beta, mu_f, sigma_f, sigma2_epsilon, T, N, no_simulations):
    iota = np.ones(N).reshape(-1, 1)
    weights = np.zeros((N, no_simulations))

    sigma_f = sigma_f / np.sqrt(12)  # Convert to monthly data
    mu_f = mu_f / 12  # Convert to monthly data
    sigma2_epsilon = sigma2_epsilon / 12  # Convert to monthly data

    for i in range(0, no_simulations):
        # Draw the factor from a normal distribution
        f = np.random.normal(mu_f, sigma_f, T).reshape(-1, 1).T

        # Draw epsilon from the normal distribution
        epsilon = np.random.multivariate_normal(np.zeros(N), sigma2_epsilon, T).T

        # Calculate the excess returns
        R = beta * f + epsilon

        # Calculate sample moments
        mu_hat = np.mean(R, axis=1).reshape(-1,1)
        sigma_hat = np.cov(R, ddof=1)

        # Calculate weights and mu for gmv portfolio
        sigma_hat_inverse = np.linalg.inv(sigma_hat)
        weight_gmv = sigma_hat_inverse @ iota / (iota.T @ sigma_hat_inverse @ iota)
        mu_hat_gmv = weight_gmv.T @ mu_hat

        # Calculate weights for Bayes Stein estimator
        delta = (N + 2) / (N + 2 + T * (mu_hat - mu_hat_gmv * iota).T @ sigma_hat_inverse @ (mu_hat - mu_hat_gmv * iota))
        mu_hat_bs = delta * mu_hat_gmv * iota + (1 - delta) * mu_hat

        weight_bs = sigma_hat_inverse @ mu_hat_bs / (iota.T @ sigma_hat_inverse @ mu_hat_bs)
        weights[:, i] = weight_bs.reshape(N)

    return weights

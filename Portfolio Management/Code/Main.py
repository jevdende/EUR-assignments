import numpy as np
from tabulate import tabulate
import pandas as pd
from simulations import run_simulation_gmv, run_simulation_bs
import matplotlib.pyplot as plt

# Set seed
seed = 622894
np.random.seed(seed)

# Set print options
np.set_printoptions(precision=3, linewidth=100)

T = 120
N = 10
gamma = 2
no_simulations = 1000

# Set parameters for the factors
mu_f = 0.10
sigma_f = 0.20

# Draw epsilon volatilities from the uniform distribution
low = 0.1
high = 0.3
vol_epsilon = np.random.uniform(low, high, N)
sigma2_epsilon = np.diag(vol_epsilon ** 2) #sigma2_epsilon = np.diag(np.linspace(0.1, 0.3, N, endpoint=True)**2)

# Take beta's to be evenly spaced between 0.5 and 1.5
beta = np.linspace(0.5, 1.5, N, endpoint=True).reshape(-1, 1)

# Calculate population moments
sigma = np.outer(beta, beta) * sigma_f ** 2 + sigma2_epsilon
mu = beta * mu_f

sigma2_epsilon_inverse = np.linalg.inv(sigma2_epsilon)
sigma2_f_inverse = 1 / sigma_f ** 2

# Use Woodbury inversion lemma to compute the inverse
sigma_inverse = sigma2_epsilon_inverse - sigma2_epsilon_inverse @ beta / (beta.T @ sigma2_epsilon_inverse @ beta + sigma2_f_inverse) @ beta.T @ sigma2_epsilon_inverse


def get_moments(w, mu, sigma, gamma):
	w = w.reshape(-1, 1)  # Ensure correct dimensions for the weights
	mu_portfolio = (w.T @ mu)[0][0]  # Convert to float instead of double array
	sigma2_portfolio = (w.T @ sigma @ w)[0][0]  # Convert to float instead of double array
	sigma_portfolio = sigma2_portfolio ** 0.5
	sharpe_ratio = mu_portfolio / sigma_portfolio
	certainty_equivalent = mu_portfolio - gamma / 2 * sigma2_portfolio

	return mu_portfolio, sigma_portfolio, sharpe_ratio, certainty_equivalent
	
	
# Get the tangency portfolio:
iota = np.ones(N).reshape(-1, 1)
weight_tangency = sigma_inverse @ mu / (iota.T @ sigma_inverse @ mu)
results_tangency = get_moments(weight_tangency, mu, sigma, gamma)

# Get the gmv portfolio:
weight_gmv = sigma_inverse @ iota / (iota.T @ sigma_inverse @ iota)
results_gmv = get_moments(weight_gmv, mu, sigma, gamma)

# Get the certainty equivalent portfolio:
weight_ce = 1 / gamma * sigma_inverse @ mu + (1 - 1 / gamma * iota.T @ sigma_inverse @ mu) * sigma_inverse @ iota / (iota.T @ sigma_inverse @ iota)
results_ce = get_moments(weight_ce, mu, sigma, gamma)

# Get the 1/N portfolio:
weight_eq = np.ones(N).reshape(-1, 1) / N
results_eq = get_moments(weight_eq, mu, sigma, gamma)

# Print results
row_names = ["Tangency", "GMV", "Optimal CE", "1/N"]
headers = ["Mean return", "Volatility", "Sharpe Ratio", "Certainty Equivalent"]
table = np.row_stack((results_tangency, results_gmv, results_ce, results_eq))
table = pd.DataFrame(table, index=row_names, columns=headers)
print("Results for question a.")
table = tabulate(table, headers, tablefmt="fancy_grid")
print(table)

opt_SR = results_tangency[2]
opt_CE = results_ce[3]
opt_vol = results_gmv[1]


def plot_data(performance_measures, performance_measures_eq, opt_SR, opt_CE, opt_vol, perc):
	# Extract measures from the portfolio of interest
	volatility = performance_measures[1, :]
	sharpe_ratio = performance_measures[2, :]
	CE = performance_measures[3, :]

	# Extract measures from 1/N portfolio
	eq_vol = performance_measures_eq[1]
	eq_SR = performance_measures_eq[2]
	eq_CE = performance_measures_eq[3]

	# Create a figure with subplots
	fig, axes = plt.subplots(3, 1, figsize=(5, 10))
	bins = 30
	axes[0].hist(sharpe_ratio, bins=bins, color='gray', edgecolor='black')
	axes[0].axvline(eq_SR, color='blue', linestyle='dashed', label="1/N portfolio")
	axes[0].axvline(opt_SR, color='red', linestyle='dashed', label="Theoretical optimum")
	axes[0].set_title('Sharpe Ratios')
	axes[0].legend()

	axes[1].hist(volatility, bins=bins, color='gray', edgecolor='black', range=[np.min(volatility), np.percentile(volatility, 100 - perc)])
	axes[1].axvline(eq_vol, color='blue', linestyle='dashed')
	axes[1].axvline(opt_vol, color='red', linestyle='dashed')
	axes[1].set_title('Volatilities')

	axes[2].hist(CE, bins=bins, color='gray', edgecolor='black', range=[np.percentile(CE, perc), np.max(CE)])
	axes[2].axvline(eq_CE, color='blue', linestyle='dashed')
	axes[2].axvline(opt_CE, color='red', linestyle='dashed')
	axes[2].set_title('Certainty Equivalents')

	fig.legend(["1/N", "Opt"], loc="upper center", bbox_to_anchor=(0.5, 1.05), fontsize=10, ncol=2)

	# Add overall labels and adjust layout
	plt.tight_layout()
	plt.subplots_adjust(top=0.9)  # Adjust space for the title

	# Show plot
	plt.show()


# Part 2
pt2_weights = run_simulation_gmv(beta, mu_f, sigma_f, sigma2_epsilon, T, N, no_simulations)
pt2_performance_measures = np.apply_along_axis(get_moments, axis=0, arr=pt2_weights, **{"mu": mu, "sigma": sigma, "gamma": gamma})
plot_data(pt2_performance_measures, results_eq, opt_SR, opt_CE, opt_vol, 0)

# Part 3
pt3_weights2 = run_simulation_bs(beta, mu_f, sigma_f, sigma2_epsilon, T, N, no_simulations)
pt3_performance_measures = np.apply_along_axis(get_moments, axis=0, arr=pt3_weights2, **{"mu": mu, "sigma": sigma, "gamma": gamma})
plot_data(pt3_performance_measures, results_eq, opt_SR, opt_CE, opt_vol, 0)
plot_data(pt3_performance_measures, results_eq, opt_SR, opt_CE, opt_vol, 10)




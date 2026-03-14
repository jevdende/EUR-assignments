#install.packages("matlib")
#install.packages("readxl")
#install.packages("systemfit")
#install.packages("nlme")
#install.packages("ggplot2)
#install.packages("gridExtra")
#install.packages(grid)
#install.packages(MASS)

library(readxl)
library(matlib)
library(systemfit)
library(nlme)
library(ggplot2)
library(gridExtra)
library(grid)
library(MASS)

# Q1 ----------------------------------------------------------------------
# Read the data
Canvas_FamaFrench_Portfolios = data.frame(read_excel("Data/Data_Assignment_AP23.xlsx", sheet = 1, range = "A457:E1146", col_names = c("Date", "Mkt-RF", "SMB", "HML", "RF")), row.names = 1)
Canvas_Size = data.frame(read_excel("Data/Data_Assignment_AP23.xlsx", sheet = 2, range = "A466:K1155", col_names = c("Date", "Lo 10",	"2-dec",	"3-dec",	"4-dec",	"5-dec",	"6-dec",	"7-dec",	"8-dec",	"9-dec",	"Hi 10")), row.names = 1)
Canvas_RV = data.frame(read_excel("Data/Data_Assignment_AP23.xlsx", sheet = 3, range = "A454:B1143", col_names = c("Date", "RV")), row.names = 1)
FamaFrench_Portfolios = data.frame(sapply(read.csv("Data/25_Portfolios_5x5.CSV", skip=15)[453:1142,], as.double), row.names = 1)

# Construct excess returns
T = nrow(FamaFrench_Portfolios)
n = ncol(FamaFrench_Portfolios)

Portfolio_excess_returns = data.frame(matrix(0, T, n))
for (col in 1:n) {
  Portfolio_excess_returns[,col] = (FamaFrench_Portfolios[,col] - Canvas_FamaFrench_Portfolios["RF"]) / 100
}
colnames(Portfolio_excess_returns) = colnames(FamaFrench_Portfolios)

mkt_portfolio_excess_returns = Canvas_FamaFrench_Portfolios["Mkt.RF"] / 100

T = nrow(FamaFrench_Portfolios)
n = ncol(FamaFrench_Portfolios)

results = vector("list", n)
residual_matrix = matrix(nrow = T, ncol = n)
alpha_hat = matrix(nrow = n, ncol = 1)
beta1_hat = matrix(nrow = n, ncol = 1)
beta2_hat = matrix(nrow = n, ncol = 1)
for (i in 1:n) {
  results[[i]] = lm(Portfolio_excess_returns[,i] ~ mkt_portfolio_excess_returns[["Mkt.RF"]] + Canvas_RV[,1])
  
  residual_matrix[,i] = results[[i]]$residuals
  alpha_hat[i,] = results[[i]]$coefficients[1]
  beta1_hat[i,] = results[[i]]$coefficients[2]
  beta2_hat[i,] = results[[i]]$coefficients[3]
  
}


# Q2 ----------------------------------------------------------------------
avg_portfolio_excess_returns = colMeans(Portfolio_excess_returns)
factors = cbind(mkt_portfolio_excess_returns[["Mkt.RF"]], Canvas_RV[,1])
mu_hat_fa = colMeans(factors)
sigma_tilde_fa = (T-1) / T * var(factors)
sigma = t(residual_matrix) %*% residual_matrix / (T) # Excel file uses population variance

#OLS:
ols_regression = lm(avg_portfolio_excess_returns ~  beta1_hat + beta2_hat - 1)
summary(ols_regression)

#GLS:
P = chol(inv(sigma))

y_gls = P %*% avg_portfolio_excess_returns
beta1_hat_gls = P %*% beta1_hat
beta2_hat_gls = P %*% beta2_hat

gls_regression = lm(y_gls ~ beta1_hat_gls + beta2_hat_gls - 1)
summary(gls_regression)

B = cbind(beta1_hat, beta2_hat)
r_bar = avg_portfolio_excess_returns

lambda_hat_ols = inv(t(B)%*%B)%*%t(B)%*%r_bar
lambda_hat_gls = inv(t(B)%*%inv(sigma)%*%B)%*%t(B)%*%inv(sigma)%*%r_bar

p1 = (inv(t(B) %*% B) %*% t(B) %*% sigma %*% B %*% inv(t(B) %*% B))
p2 = as.numeric(1 + t(lambda_hat_ols) %*% inv(sigma_tilde_fa) %*% lambda_hat_ols)
var_lambda_hat_ols =  (p1 * p2 + sigma_tilde_fa) / T

p3 = inv(t(B) %*% inv(sigma) %*% B)
var_lambda_hat_gls = (p3 * p2 + sigma_tilde_fa) / T

t1_ols = lambda_hat_ols[1] / sqrt(var_lambda_hat_ols[1,1])
t2_ols = lambda_hat_ols[2] / sqrt(var_lambda_hat_ols[2,2])
pt(t1_ols, n - 1, lower.tail = FALSE)
pt(t2_ols, n - 1)
qt(0.95, n - 1)

t1_gls = lambda_hat_gls[1] / sqrt(var_lambda_hat_gls[1,1])
t2_gls = lambda_hat_gls[2] / sqrt(var_lambda_hat_gls[2,2])
pt(t1_gls, n - 1, lower.tail = FALSE)
pt(t2_gls, n - 1)
qt(0.95, n - 1)

# Q3 ----------------------------------------------------------------------
pricing_errors_ols = r_bar - B %*% lambda_hat_ols
pricing_errors_gls = r_bar - B %*% lambda_hat_gls
k = 2

M = diag(n) - B %*% inv(t(B) %*% B) %*% t(B)
var_pricing_errors_ols = M %*% sigma %*% M * p2 / T

M_tilde = diag(n) - B %*% inv(t(B) %*% inv(sigma) %*% B) %*% t(B) %*% inv(sigma)
var_pricing_errors_gls = M_tilde %*% sigma %*% t(M_tilde) * p2 / T

J_ols = as.numeric((T / (1 + t(lambda_hat_ols) %*% inv(sigma_tilde_fa) %*% lambda_hat_ols)) %*% t(pricing_errors_gls) %*% inv(sigma) %*% pricing_errors_gls)
J_gls = as.numeric((T / (1 + t(lambda_hat_gls) %*% inv(sigma_tilde_fa) %*% lambda_hat_gls)) %*% t(pricing_errors_gls) %*% inv(sigma) %*% pricing_errors_gls)

dchisq(J_ols, n - k)
dchisq(J_gls, n - k)
qchisq(0.05, n - k)


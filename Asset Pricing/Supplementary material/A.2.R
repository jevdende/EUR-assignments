#install.packages("matlib")
#install.packages("readxl")
#install.packages("systemfit")

library(readxl)
library(matlib)
library(systemfit)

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

mkt_portfolio_excess_returns = Canvas_FamaFrench_Portfolios["Mkt.RF"] / 100
size_excess_returns = rowSums(Canvas_Size[,1:3]) / 300 - rowSums(Canvas_Size[,8:10]) / 300

mean(size_excess_returns)
var(size_excess_returns)
sqrt(var(size_excess_returns))
min(size_excess_returns)
max(size_excess_returns)
median(size_excess_returns)

mean(size_excess_returns) / sd(size_excess_returns)


# Q2 ----------------------------------------------------------------------
Regression_Q2 = lm(size_excess_returns ~ mkt_portfolio_excess_returns[["Mkt.RF"]])
summary(Regression_Q2)


# Q3 ----------------------------------------------------------------------
T = nrow(FamaFrench_Portfolios)
n = ncol(FamaFrench_Portfolios)
k = 2

results = vector("list", n)
formulas = vector("list", n)

residual_matrix = matrix(nrow = T, ncol = n)
alpha_hat = matrix(nrow = n, ncol = 1)
for (i in 1:n) {
  formulas[[i]] = (colnames(Portfolio_excess_returns)[,i] ~ mkt_portfolio_excess_returns[["Mkt.RF"]] + size_excess_returns)
  results[[i]] = lm(Portfolio_excess_returns[,i] ~ mkt_portfolio_excess_returns[["Mkt.RF"]] + size_excess_returns)
  
  residual_matrix[,i] = results[[i]]$residuals
  alpha_hat[i,] = results[[i]]$coefficients[1]
}
mu_fa = colMeans(data.frame(mkt_portfolio_excess_returns[["Mkt.RF"]], size_excess_returns))
sigma_fa = (T-1) / (T) * var(data.frame(mkt_portfolio_excess_returns[["Mkt.RF"]], size_excess_returns))
sigma_tilde = t(residual_matrix) %*% residual_matrix / T

z = as.numeric((T-n-k) / n / (1 + t(mu_fa) %*% inv(sigma_fa) %*% mu_fa) * t(alpha_hat) %*% inv(sigma_tilde) %*% alpha_hat)

pf(z, n, T-n-k, lower.tail = FALSE)
qf(0.95, n, T-n-k)


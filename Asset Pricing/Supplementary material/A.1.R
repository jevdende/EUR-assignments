#install.packages("matlib")
#install.packages("readxl")
#install.packages("systemfit")
#install.packages("ggplot2")

library(readxl)
library(matlib)
library(systemfit)
library(ggplot2) 


# Q1 ----------------------------------------------------------------------
# Read the data
Canvas_FamaFrench_Portfolios = data.frame(read_excel("Data/Data_Assignment_AP23.xlsx", sheet = 1, range = "A457:E1146", col_names = c("Date", "Mkt-RF", "SMB", "HML", "RF")), row.names = 1)
Canvas_Size = data.frame(read_excel("Data/Data_Assignment_AP23.xlsx", sheet = 2, range = "A466:K1155", col_names = c("Date", "Lo 10",	"2-dec",	"3-dec",	"4-dec",	"5-dec",	"6-dec",	"7-dec",	"8-dec",	"9-dec",	"Hi 10")), row.names = 1)
Canvas_RV = data.frame(read_excel("Data/Data_Assignment_AP23.xlsx", sheet = 3, range = "A454:B1143", col_names = c("Date", "RV")), row.names = 1)
FamaFrench_Portfolios = data.frame(sapply(read.csv("Data/25_Portfolios_5x5.CSV", skip=15)[453:1142,], as.double), row.names = 1)

# Q2 ----------------------------------------------------------------------
# Construct excess returns
T = nrow(FamaFrench_Portfolios)
n = ncol(FamaFrench_Portfolios)

Portfolio_excess_returns = data.frame(matrix(0, T, n))
for (col in 1:n) {
  Portfolio_excess_returns[,col] = (FamaFrench_Portfolios[,col] - Canvas_FamaFrench_Portfolios["RF"]) / 100
}

mkt_portfolio_excess_returns = Canvas_FamaFrench_Portfolios["Mkt.RF"] / 100
mean(mkt_portfolio_excess_returns)
var(mkt_portfolio_excess_returns) # Divides by T-1

colMeans(Portfolio_excess_returns)
var(Portfolio_excess_returns)
cor(mkt_portfolio_excess_returns, Portfolio_excess_returns)

# Q3 ----------------------------------------------------------------------
R_f = 1.0015

Portfolio_avg_gross_returns = as.numeric(colMeans(Portfolio_excess_returns) + R_f)
mkt_avg_gross_returns = as.numeric(colMeans(mkt_portfolio_excess_returns) + R_f)

mu = c(Portfolio_avg_gross_returns, mkt_avg_gross_returns)
sigma = var(data.frame(1+FamaFrench_Portfolios/100, mkt_portfolio_excess_returns + R_f))
rho = cor(data.frame(1+FamaFrench_Portfolios/100, mkt_portfolio_excess_returns + R_f))

iota = rep(1,nrow(sigma))
A = as.numeric(mu %*% inv(sigma) %*% mu)
B = as.numeric(mu %*% inv(sigma) %*% iota)
C = as.numeric(iota %*% inv(sigma) %*% iota)

pi_gmv = inv(sigma) %*% iota / C
sigma2_gmv = 1 / C
mu_gmv = B / C

pi_mu = 1 / B * inv(sigma) %*% mu
sigma2_mu = as.numeric(t(pi_mu) %*% sigma %*% pi_mu)
mu_mu = as.numeric(mu %*% pi_mu) # Equal to A/B

f = function(y) {
  return ((A - 2 * B * y + C * y^2) / (A*C - B^2))
}

# Heatmap plot:
names = colnames(FamaFrench_Portfolios)
split_names = strsplit(names, "[.]")
name_matrix = matrix(nrow = 26, ncol = 2)
for (i in 1:25){
  size = split_names[[i]][1]
  size = gsub("ME1", "SMALL", size)
  size = gsub("ME5", "BIG", size)
  
  value = split_names[[i]][2]
  value = gsub("BM5", "HiBM", value)
  value = gsub("BM1", "LoBM", value)
  
  name_matrix[i, 1] = size
  name_matrix[i, 2] = value
}

name_matrix[26, 1] = "MKT"
name_matrix[26, 2] = "MKT"

heatmap_df = data.frame(Size = factor(name_matrix[,1], levels = unique(name_matrix[,1])), Value = factor(name_matrix[,2], levels = unique(name_matrix[,2])), Weight = pi_gmv)

# Create the heatmap
ggplot(heatmap_df, aes(x = Size, y = Value, fill = Weight)) + theme_bw() +
  geom_tile(color = "black", linetype=1, lwd = 1) +  # Creates the heatmap tiles
  scale_fill_gradient(low = "yellow", high = "blue") +  # Color gradient
  geom_text(aes(label = round(Weight, 2)), color = "black", size = 8) +  # Add the weight values
  labs(title = "Portfolio Weights Heatmap for the global minimum variance portfolio") +
  theme(panel.border = element_rect(linewidth = 2),
        plot.title = element_text(size = 16, face = "bold"),  # Size of plot title
        axis.title.x = element_blank(),  # Custom x-axis label
        axis.title.y = element_blank(),  # Custom y-axis label
        axis.text.x = element_text(size = 14, angle = 45, vjust = 1, hjust = 1, face = "bold"),   # Custom x-axis text
        axis.text.y = element_text(size = 14, face = "bold"),    # Custom y-axis text
  )

heatmap_df2 = data.frame(Size = factor(name_matrix[,1], levels = unique(name_matrix[,1])), Value = factor(name_matrix[,2], levels = unique(name_matrix[,2])), Weight = pi_mu)

# Create the heatmap
ggplot(heatmap_df2, aes(x = Size, y = Value, fill = Weight)) + theme_bw() +
  geom_tile(color = "black", linetype=1, lwd = 1) +  # Creates the heatmap tiles
  scale_fill_gradient(low = "yellow", high = "blue") +  # Color gradient
  geom_text(aes(label = round(Weight, 2)), color = "black", size = 8) +  # Add the weight values
  labs(title = "Portfolio Weights Heatmap for the mu portfolio") +
  theme(panel.border = element_rect(linewidth = 2),
        plot.title = element_text(size = 16, face = "bold"),  # Size of plot title
        axis.title.x = element_blank(),  # Custom x-axis label
        axis.title.y = element_blank(),  # Custom y-axis label
        axis.text.x = element_text(size = 14, angle = 45, vjust = 1, hjust = 1, face = "bold"),   # Custom x-axis text
        axis.text.y = element_text(size = 14, face = "bold"),    # Custom y-axis text
  )

# Q4 ----------------------------------------------------------------------
mu_e = mu - R_f

pi_tang = 1/ (B - C * R_f) * inv(sigma) %*% mu_e
sigma2_tang = as.numeric(t(pi_tang) %*% sigma %*% pi_tang)
mu_tang = as.numeric((mu_e %*% inv(sigma) %*% mu_e) /(iota %*% inv(sigma) %*% mu_e) + R_f)

f2 = function(y) {
  return (y^2 / as.numeric((mu_e %*% inv(sigma) %*% mu_e)))
}

y_values_high = seq(mu_gmv - 0.1, mu_gmv, by = 0.00001)
y_values_low = seq(mu_gmv, mu_gmv + 0.1, by = 0.00001)
y_values_high2 = seq(R_f - 0.1, R_f, by = 0.00001)
y_values_low2 = seq(R_f, R_f + 0.1, by = 0.00001)

par(mar=c(5,5,5,1))
plot(x=sqrt(f(y_values_high)), y=y_values_high, type="l", lwd=3, ylab="Gross Returns", xlab=expression(paste("Volatility (", sigma, ")")), xlim=c(0,0.2), ylim = c(R_f - 0.1, R_f + 0.1), col = "red", main="The mean-variance frontier", lty = 2, axes = FALSE, cex.lab = 1.5, cex.main = 1.5)
lines(x=sqrt(f(y_values_low)), y=y_values_low, lwd=3, col = "red")
lines(x=sqrt(f2(y_values_high2-R_f)), y=y_values_high2, lwd=3, col = "blue", lty = 2)
lines(x=sqrt(f2(y_values_low2-R_f)), y=y_values_low2, lwd=3, col = "blue")
points(x=sqrt(sigma2_tang), y=mu_tang, pch=16, cex = 1.5)
points(x=sqrt(sigma[26,26]), y=1+mkt_avg_gross_returns/100, pch=16, cex = 1.5)
text("Tangency portfolio", x = sqrt(sigma2_tang), y = mu_tang, pos = 3, offset = 1.3, cex = 1.2, font = 4)
text("Market portfolio", x=sqrt(sigma[26,26]), y=1+mkt_avg_gross_returns/100, pos = 4, offset = 1.3, cex = 1.2, font = 4)
axis(side = 1, tick = TRUE, line = 0, lwd = 3, lwd.ticks = 3, cex.axis = 1.3)
axis(side = 2, tick = TRUE, line = 0, lwd = 3, lwd.ticks = 3, cex.axis = 1.3)
legend("topleft", legend = c("Frontier (without riskless asset)", "Frontier (with riskless asset)", "Inefficient frontier"), col = c("red", "blue", "black"), cex = 1, lty = c(1,1,2), lwd = 3, box.lwd = 3, title = expression(bold("Legend:")), title.cex = 1.2, seg.len = 3, inset= 0.03, text.font = 3, text.width = 0.06)

Sharpe_mkt = (mkt_avg_gross_returns - R_f) / sqrt(sigma[26,26])
Sharpe_gmv = (mu_gmv - R_f) / sqrt(sigma2_gmv)
Sharpe_tang = (mu_tang - R_f) / sqrt(sigma2_tang)

# Q5 & Q6 ----------------------------------------------------------------------
results = vector("list", n)
residual_matrix = matrix(nrow = T, ncol = n)
alpha_hat = matrix(nrow = n, ncol = 1)

for (i in 1:n) {
  y = 1 * Portfolio_excess_returns[,i]
  x = 1 * mkt_portfolio_excess_returns[["Mkt.RF"]]
  results[[i]] = lm(y ~ x)
  
  residual_matrix[,i] = results[[i]]$residuals
  alpha_hat[i,] = results[[i]]$coefficients[1]
}
sigma_hat = t(residual_matrix) %*% residual_matrix / (T-2)

X = cbind(rep(1, T), Canvas_FamaFrench_Portfolios[["Mkt.RF"]])
Q = inv(t(X)%*%X)
z = as.numeric((T-n-1) / (n*(T-2)*Q[1,1]) * t(alpha_hat) %*% inv(sigma_hat) %*% alpha_hat)

pf(z, n, T-n-1, lower.tail = FALSE)
qf(0.95, n, T-n-1)

# Construct tables to put in LateX
alpha = vector("list", n)
alpha_std_error = vector("list", n)
alpha_t_stat = vector("list", n)
alpha_p_value = vector("list", n)

beta = vector("list", n)
beta_std_error = vector("list", n)
beta_t_stat = vector("list", n)
beta_p_value = vector("list", n)

for (i in 1:n) {
  portfolio = colnames(FamaFrench_Portfolios)[i]
  regression = results[[i]]
  summary_regression = summary(regression)
  
  alpha[i] = summary_regression[["coefficients"]][1,1]
  alpha_std_error[i] = summary_regression[["coefficients"]][1,2]
  alpha_t_stat[i] = summary_regression[["coefficients"]][1,3]
  alpha_p_value[i] = summary_regression[["coefficients"]][1,4]
  
  beta[i] = summary_regression[["coefficients"]][2,1]
  beta_std_error[i] = summary_regression[["coefficients"]][2,2]
  beta_t_stat[i] = summary_regression[["coefficients"]][2,3]
  beta_p_value[i] = summary_regression[["coefficients"]][2,4]
}
row_names = c("Small", "ME2", "ME3", "ME4", "Big")
column_names = c("Low", "BM2", "BM3", "BM4", "High")

alpha = t(matrix(data=alpha, 5, 5, dimnames = list(column_names, row_names)))
alpha_std_error = t(matrix(data=alpha_std_error, 5, 5, dimnames = list(column_names, row_names)))
alpha_t_stat = t(matrix(data=alpha_t_stat, 5, 5, dimnames = list(column_names, row_names)))
alpha_p_value = t(matrix(data=alpha_p_value, 5, 5, dimnames = list(column_names, row_names)))

beta = t(matrix(data=beta, 5, 5, dimnames = list(column_names, row_names)))
beta_std_error = t(matrix(data=beta_std_error, 5, 5, dimnames = list(column_names, row_names)))
beta_t_stat = t(matrix(data=beta_t_stat, 5, 5, dimnames = list(column_names, row_names)))
beta_p_value = t(matrix(data=beta_p_value, 5, 5, dimnames = list(column_names, row_names)))

sprintf(alpha, fmt = '%#.4f')
sprintf(alpha_std_error, fmt = '%#.4f')
sprintf(alpha_t_stat, fmt = '%#.4f')
sprintf(alpha_p_value, fmt = '%#.4f')

sprintf(beta, fmt = '%#.4f')
sprintf(beta_std_error, fmt = '%#.4f')
sprintf(beta_t_stat, fmt = '%#.4f')
sprintf(beta_p_value, fmt = '%#.4f')

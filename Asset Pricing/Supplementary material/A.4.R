#install.packages("matlib")
#install.packages("readxl")
#install.packages("systemfit")
#install.packages("nlme")
#install.packages("ggplot2)
#install.packages("gridExtra")
#install.packages(grid)
#install.packages(cowplot)
#install.packages(MASS)

library(readxl)
library(matlib)
library(systemfit)
library(nlme)
library(ggplot2)
library(gridExtra)
library(grid)
library(cowplot)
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

Portfolio_excess_returns_1 = Portfolio_excess_returns[1:(T/2),]
Portfolio_excess_returns_2 = Portfolio_excess_returns[(T/2 + 1):T,]

sigma = var(Portfolio_excess_returns_1) # Sample covariance matrix

pca = eigen(sigma)
d = pca$values
alpha = d / sum(d)

plot(y = alpha, x = 1:n, lty = 1, type = "l", lwd = 3, ylab="Share of variation explained", xlab="PC",col = "deepskyblue", main="Scree plot of the variance explained by the PC factors", axes = FALSE, cex.lab = 1.5, cex.main = 1.5, xlim = c(0,25))
axis(side = 2, tick = TRUE, line = 0, lwd = 3, lwd.ticks = 3, cex.axis = 1.3)
axis(side = 1, tick = TRUE, line = 0, lwd = 3, lwd.ticks = 3, cex.axis = 1.3, at = 5 * 0:5)

df = data.frame(index = 1:n, alpha = alpha)
ggplot(df, aes(x = index, y = alpha)) + theme_bw() + # use the constructed object df
  geom_bar( stat="identity",  linewidth=1, color = "black", width=0.7, fill = "deepskyblue") + 
  labs(title = "Scree plot of the variance explained by the PC factors", x = "PC", y = "Share of variation explained") +
  theme(panel.border = element_rect(linewidth = 2),
        plot.title = element_text(size = 20, face = "bold", hjust = 0.5),  # Size of plot title
        axis.title.x = element_text(size = 18, face = "plain"),  # Custom x-axis label
        axis.title.y = element_text(size = 18, face = "plain"),  # Custom y-axis label
        axis.text.x = element_text(size = 16),   # Custom x-axis text
        axis.text.y = element_text(size = 16),    # Custom y-axis text
  ) +
  scale_y_continuous(labels = scales::percent_format(scale = 100), breaks = scales::pretty_breaks(n = 10), limits = c(0,1)) # Convert y-axis to percentages


# Q2 ----------------------------------------------------------------------
no_pc = 3
eigen_values = pca$values[1:no_pc]
loadings = -pca$vectors[, 1:no_pc]

# Construct excess returns
T = nrow(FamaFrench_Portfolios)
n = ncol(FamaFrench_Portfolios)

loadings_df = data.frame(portfolio = factor(colnames(FamaFrench_Portfolios), levels = colnames(FamaFrench_Portfolios)), PC1 = loadings[,1], PC2 = loadings[,2], PC3 = loadings[,3])

# PC 1
p1 = ggplot(loadings_df, aes(x = portfolio, y = PC1)) + theme_bw() + # use the constructed object df
  geom_col(linewidth=1, color = "black", width=0.7, fill = "deepskyblue") + 
  labs(y = "Loadings PC1") +
  theme(panel.border = element_rect(linewidth = 2),
        plot.title = element_blank(),  # Size of plot title
        axis.title.x = element_blank(),  # Custom x-axis label
        axis.title.y = element_text(size = 16, face = "plain"),  # Custom y-axis label
        axis.text.x = element_text(size = 12, angle = 45, vjust = 1, hjust = 1),   # Custom x-axis text
        axis.text.y = element_text(size = 12),    # Custom y-axis text
  )
# PC 2
p2 = ggplot(loadings_df, aes(x = portfolio, y = PC2)) + theme_bw() + # use the constructed object df
  geom_col(linewidth=1, color = "black", width=0.7, fill = "deepskyblue") + 
  labs(y = "Loadings PC2") +
  theme(panel.border = element_rect(linewidth = 2),
        plot.title = element_blank(),  # Size of plot title
        axis.title.x = element_blank(),  # Custom x-axis label
        axis.title.y = element_text(size = 16, face = "plain"),  # Custom y-axis label
        axis.text.x = element_text(size = 12, angle = 45, vjust = 1, hjust = 1),   # Custom x-axis text
        axis.text.y = element_text(size = 12),    # Custom y-axis text
  )
# PC 3
p3 = ggplot(loadings_df, aes(x = portfolio, y = PC3)) + theme_bw() + # use the constructed object df
  geom_col(linewidth=1, color = "black", width=0.7, fill = "deepskyblue") + 
  labs(y = "Loadings PC3") +
  theme(panel.border = element_rect(linewidth = 2),
        plot.title = element_blank(),  # Size of plot title
        axis.title.x = element_blank(),  # Custom x-axis label
        axis.title.y = element_text(size = 16, face = "plain"),  # Custom y-axis label
        axis.text.x = element_text(size = 12, angle = 45, vjust = 1, hjust = 1),   # Custom x-axis text
        axis.text.y = element_text(size = 12),    # Custom y-axis text
  )

# Scree plot
df = data.frame(index = 1:n, alpha = alpha)
p4 = ggplot(df, aes(x = index, y = alpha)) + theme_bw() + # use the constructed object df
  geom_bar( stat="identity",  linewidth=1, color = "black", width=0.7, fill = "deepskyblue") + 
  labs(title = "Scree plot of the variance explained by the PC factors", x = "PC", y = "Share of variation explained") +
  theme(panel.border = element_rect(linewidth = 2),
        plot.title = element_blank(),  # Size of plot title
        axis.title.x = element_text(size = 18, face = "plain"),  # Custom x-axis label
        axis.title.y = element_text(size = 18, face = "plain"),  # Custom y-axis label
        axis.text.x = element_text(size = 16),   # Custom x-axis text
        axis.text.y = element_text(size = 16),    # Custom y-axis text
  ) +
  scale_y_continuous(labels = scales::percent_format(scale = 100), breaks = scales::pretty_breaks(n = 10), limits = c(0,1)) # Convert y-axis to percentages

grid.arrange(p1, p2, p3, nrow = 3, top = textGrob("Plot of the estimated loadings for the top three PCs", gp=gpar(fontsize=20, fontface = "bold")))

right_side = plot_grid(p1, p2, p3, ncol = 1)
combined_plot = plot_grid(p4, NULL, right_side, ncol = 3, rel_widths =c(1,0.1,2))
final_plot = plot_grid(ggdraw() + draw_label("Scree plot and plot of the estimated loadings for the top three PCs", fontface = 'bold', size = 24), combined_plot, ncol =1, rel_heights = c(0.1,1))
print(final_plot)

# Q3 ----------------------------------------------------------------------
portfolios_names = colnames(FamaFrench_Portfolios)

small_portfolio_names = portfolios_names[1:10]
large_portfolio_names = portfolios_names[16:25]

high_portfolio_names = portfolios_names[5 * (1:5)]
low_portfolio_names = portfolios_names[5 * (1:5) - 4]

# For SMB, difference between average of returns of the 40% small stock portfolios and 40% large stock portfolios
SMB = rowSums(Portfolio_excess_returns[small_portfolio_names]) / 10 - rowSums(Portfolio_excess_returns[large_portfolio_names]) / 10


# For HML, difference between average of returns of the two value portfolios and two growth portfolios
HML = rowSums(Portfolio_excess_returns[high_portfolio_names]) / 5 - rowSums(Portfolio_excess_returns[low_portfolio_names]) / 5

MKT1 = mkt_portfolio_excess_returns[1:(T/2),]
SMB1 = SMB[1:(T/2)]
HML1 = HML[1:(T/2)]

MKT2 = mkt_portfolio_excess_returns[(T/2+1):T,]
SMB2 = SMB[(T/2+1):T]
HML2 = HML[(T/2+1):T]

factors = as.matrix(Portfolio_excess_returns_1) %*% loadings

mean(factors[,1])
mean(MKT1)
var(factors[,1])
var(MKT1)
sd(factors[,1])
sd(MKT1)
mean(factors[,1]) / sd(factors[,1])
mean(MKT1) / sd(MKT1)
cor(factors[,1], MKT1)

mean(factors[,2])
mean(SMB1)
var(factors[,2])
var(SMB1)
sd(factors[,2])
sd(SMB1)
mean(factors[,2]) / sd(factors[,2])
mean(SMB1) / sd(SMB1)
cor(factors[,2], SMB1)

mean(factors[,3])
mean(HML1)
var(factors[,3])
var(HML1)
sd(factors[,3])
sd(HML1)
mean(factors[,3]) / sd(factors[,3])
mean(HML1) / sd(HML1)
cor(factors[,3], HML1)


# Q4 ----------------------------------------------------------------------
# GRS for PCA model
OOS_factors = as.matrix(Portfolio_excess_returns_2) %*% loadings

T = nrow(Portfolio_excess_returns_2)
n = ncol(Portfolio_excess_returns_2)
k = ncol(OOS_factors)

results = vector("list", n)
residual_matrix = matrix(nrow = T, ncol = n)
alpha_hat = matrix(nrow = n, ncol = 1)

for (i in 1:n) {
  results[[i]] = lm(Portfolio_excess_returns_2[,i] ~ OOS_factors[,1] + OOS_factors[,2] + OOS_factors[,3])
  
  residual_matrix[,i] = results[[i]]$residuals
  alpha_hat[i,] = results[[i]]$coefficients[1]
}
mu_fa = colMeans(OOS_factors)
sigma_fa = (T-1) / (T) * var(OOS_factors)
sigma_tilde = t(residual_matrix) %*% residual_matrix / T

z_pca = as.numeric((T-n) / (n-k) / (1 + t(mu_fa) %*% inv(sigma_fa) %*% mu_fa) * t(alpha_hat) %*% ginv(sigma_tilde) %*% alpha_hat)

pf(z_pca, n-k, T-n, lower.tail = FALSE)
qf(0.95, n-k, T-n)

# GRS for FAMA model
ff_factors = data.frame(MKT2, SMB2, HML2)

T = nrow(Portfolio_excess_returns_2)
n = ncol(Portfolio_excess_returns_2)
k = ncol(ff_factors) - 1

results = vector("list", n)
residual_matrix = matrix(nrow = T, ncol = n)
alpha_hat = matrix(nrow = n, ncol = 1)

for (i in 1:n) {
  results[[i]] = lm(Portfolio_excess_returns_2[,i] ~ ff_factors[,1] + ff_factors[,2] + ff_factors[,3])
  
  residual_matrix[,i] = results[[i]]$residuals
  alpha_hat[i,] = results[[i]]$coefficients[1]
}
mu_fa = colMeans(OOS_factors)
sigma_fa = (T-1) / (T) * var(OOS_factors)
sigma_tilde = t(residual_matrix) %*% residual_matrix / T

z_ff = as.numeric((T-n) / (n-k) / (1 + t(mu_fa) %*% inv(sigma_fa) %*% mu_fa) * t(alpha_hat) %*% ginv(sigma_tilde) %*% alpha_hat)

pf(z_ff, n-k, T-n, lower.tail = FALSE)
qf(0.95, n-k, T-n)






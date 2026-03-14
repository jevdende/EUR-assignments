#install.packages("matlib")
#install.packages("readxl")
#install.packages("systemfit")
#install.packages("nlme")

library(readxl)
library(matlib)
library(systemfit)
library(nlme)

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

Portfolio_cumulative_returns = data.frame(matrix(0, T - 12, n))
for (t in 13:T){
  Portfolio_cumulative_returns[t-12,] = colSums(FamaFrench_Portfolios[(t-12):(t-2),]) / 100
}

colMeans(Portfolio_cumulative_returns)
mean(colMeans(Portfolio_cumulative_returns))

# Q2 ----------------------------------------------------------------------

thetas = rep(0 , T-12)
std_errors = rep(0 , T-12)
for (t in 13:T){
  r_t = t(FamaFrench_Portfolios[t,] / 100)
  c_t = t(Portfolio_cumulative_returns[t-12,])
  regression = gls(r_t ~ c_t)
  
  thetas[t-12] = regression$coefficients[2]
  std_errors[t-12] = summary(regression)[["tTable"]][2,2]
}

time_values = as.Date(paste0(rownames(Canvas_FamaFrench_Portfolios)[1:(T-12)], "-01"), format = "%Y%m-%d")

par(mar=c(5,5,5,0))
plot(x = time_values, y = thetas, lty = 1, type = "l", lwd = 3, ylab=expression(paste("Slope coefficient (", theta, ")")), xlab="Time",col = "blue", main="The slope coefficients of the first step of the Fama-MacBeth procedure", axes = FALSE, cex.lab = 1.5, cex.main = 1.5)
axis(side = 2, tick = TRUE, line = 0, lwd = 3, lwd.ticks = 3, cex.axis = 1.3)
axis.Date(1, at = time_values, tcl = -0.3)

plot(x = rownames(Canvas_FamaFrench_Portfolios)[1:(T-12)], y = thetas, lty = 1, type = "l", lwd = 3, ylab=expression(paste("Slope coefficient (", theta, ")")), xlab="Time",col = "blue", main="The slope coefficients of the first step of the Fama-MacBeth procedure", axes = FALSE, cex.lab = 1.5, cex.main = 1.5)
axis(side = 2, tick = TRUE, line = 0, lwd = 3, lwd.ticks = 3, cex.axis = 1.3)
axis.Date(1, at = time_values, tcl = -0.3)


plot(x = time_values, y = std_errors, lty = 1, type = "l", lwd = 3, ylab="Standard error", xlab="Time",col = "blue", main="The standard errors of the slope coefficients of the first step of the Fama-MacBeth procedure", axes = FALSE, cex.lab = 1.5, cex.main = 1.5)
axis(side = 2, tick = TRUE, line = 0, lwd = 3, lwd.ticks = 3, cex.axis = 1.3)
axis.Date(1, at = time_values, tcl = -0.3)

mean(thetas)

# Q3 ----------------------------------------------------------------------

theta_bar = mean(thetas)
theta_var = var(thetas)
t_stat = theta_bar / (sqrt(theta_var / (T - 12)))

t.test(thetas)

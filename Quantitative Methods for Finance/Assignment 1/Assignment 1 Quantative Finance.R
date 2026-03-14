#install.packages("readxl") # for data import
#install.packages("moments") # for Skewness, Kurtosis and Jarque-Bera test
#install.packages("tseries") # for autocorrelation and autovariance
#install.packages("dplyr")
#install.packages("ggplot2")
#install.packages("rugarch")
#install.packages("xts")
#install.packages("GAS")

library(readxl)
library(moments)
library(tseries)
library(dplyr)
library(ggplot2)
library(rugarch)
library(xts)
library(GAS)

#Load and rename data
EUROSTOXX50 <- read_excel("C:/Users/jesse/OneDrive/Documents/Studie/Jaar 3/Quantative Methods for Finance/Assignment 1/EUROSTOXX50.xlsx", col_types = c("date", "numeric", "numeric"))[-1,][-1,]
returns = as.numeric(EUROSTOXX50[[2]])
dates = EUROSTOXX50[[1]]
dates = as.Date(dates)
time_series_data = xts(x=returns, order.by = dates)

# A1.1 --------------------------------------------------------------------
#Returns
absolute_returns = abs(returns)
mean(returns)
skewness(returns)
kurtosis(returns)
sd(returns)
median(returns)
jarque.bera.test(returns)

plot(time_series_data, type="l", lwd = 3, col=c("blue"), ylab = "Returns", xlab = "Date", main = "Returns of the Euro STOXX 50 index", yaxis.ticks = 10, yaxis.right = FALSE, cex.axis = 1.1, ylim = c(-10,10))

histogram_returns = hist(returns, freq = FALSE, breaks = 30, ylim = c(0,0.5), xlim = c(-10,10), xlab = "Returns", col = "lightblue", main = "Histogram of the returns")
lines(y = density(returns)$y, x = density(returns)$x, lwd =3, col = "red")
lines(y = dnorm(density(returns)$x, mean=mean(returns), sd = sd(returns)), x = density(returns)$x, lwd =3, col = "green")
legend("topright", legend = c("Histogram", "Kernel density", "Normal density"), col = c("lightblue", "red", "green"), lty=1, lwd=c(15,2,2))

#Squared returns
squared_returns = returns^2
mean(squared_returns)
skewness(squared_returns)
kurtosis(squared_returns)
sd(squared_returns)
median(squared_returns)
jarque.bera.test(squared_returns)

#Realized variance
realized_variance = as.numeric(EUROSTOXX50[[3]])
mean(realized_variance)
skewness(realized_variance)
kurtosis(realized_variance)
sd(realized_variance)
median(realized_variance)
jarque.bera.test(realized_variance)

histogram_realized_variance = hist(realized_variance, freq = FALSE, breaks = 100, ylim = c(0,0.8), xlim = c(-1,20), xlab = "Realized variance", col = "lightblue", main = "Histogram of the realized variance")
lines(y = density(realized_variance)$y, x = density(realized_variance)$x, lwd =3, col = "red")
lines(y = dnorm(density(realized_variance)$x, mean=mean(realized_variance), sd = sd(realized_variance)), x = density(realized_variance)$x, lwd =3, col = "green")
legend("topright", legend = c("Histogram", "Kernel density", "Normal density"), col = c("lightblue", "red", "green"), lty=1, lwd=c(15,2,2))

#Log realized variance
log_realized_variance = log(realized_variance)
mean(log_realized_variance)
skewness(log_realized_variance)
kurtosis(log_realized_variance)
sd(log_realized_variance)
median(log_realized_variance)
jarque.bera.test(log_realized_variance)

histogram_log_realized_variance = hist(log_realized_variance, freq = FALSE, breaks = 30, ylim = c(0,0.5), xlim = c(-5,5), xlab = "Log realized variance", col = "lightblue", main = "Histogram of the log realized variance")
lines(y = density(log_realized_variance)$y, x = density(log_realized_variance)$x, lwd =3, col = "red")
lines(y = dnorm(density(log_realized_variance)$x, mean=mean(log_realized_variance), sd = sd(log_realized_variance)), x = density(log_realized_variance)$x, lwd =3, col = "green")
legend("topright", legend = c("Histogram", "Kernel density", "Normal density"), col = c("lightblue", "red", "green"), lty=1, lwd=c(15,2,2))

#Compute autocorrelations
acf_normal = acf(returns, lag.max = 200, plot = FALSE)$acf[-1]
acf_absolute = acf(absolute_returns, lag.max = 200, plot = FALSE)$acf[-1]
acf_squared = acf(squared_returns, lag.max = 200, plot = FALSE)$acf[-1]
lags = 1:200
n = length(returns)
confidence_interval = qnorm((1 + 0.95)/2) / sqrt(n)

#Plot the autocorrelations
plot(x=lags, y=acf_normal, type="l", lwd = 3, col="blue", ylab = "Autocorrelation", 
     xlab = "Lag", main = "Autocorrelation functions of returns", ylim = c(-0.1,0.4))
lines(acf_absolute, lwd = 3, col = "red")
lines(acf_squared, lwd = 3, col = "green")
abline(h = confidence_interval, lty = 2)
abline(h = -confidence_interval, lty = 2)
legend("topright", legend = c("Normal returns", "Absolute returns", "Squared returns"), col = c("blue", "red", "green"), lty=1)

#Plot the autocorrelations of realized variance
acf_rv = acf(realized_variance, lag.max = 200, plot = FALSE)$acf[-1]
acf_log_rv = acf(log_realized_variance, lag.max = 200, plot = FALSE)$acf[-1]
plot(x=lags, y=acf_squared, type="l", lwd = 3, col="blue", ylab = "Autocorrelation", 
     xlab = "Lag", main = "Autocorrelation functions of realized variance", ylim = c(0.0,0.8))
lines(acf_rv, lwd = 3, col = "red")
lines(acf_log_rv, lwd = 3, col = "green")
abline(h = confidence_interval, lty=2)
abline(h = -confidence_interval, lty = 2)
legend("topright", legend = c("Squared returns", "Realized variance", "Log realized variance"), col = c("blue", "red", "green"), lty=1)

# A1.2 --------------------------------------------------------------------
moving_window= c(63,126,252)
hist_volatility = matrix(ncol = 3, nrow = n)
annualized_time = 252

for (y in 1:3) {
  L = moving_window[y]
  
  #Construct volatility
  for (x in (L+1):n) {
    squared_sum = sum(returns[(x-L):(x-1)]^2)
    hist_volatility[x,y]=sqrt(squared_sum/L)
  }
}

#Plot the data
hist_ts = xts(x=hist_volatility, order.by = dates)
colnames(hist_ts) = c("T=63", "T=126", "T=252")

plot(hist_ts, type="l", lwd = 3, col=c("blue","red","green"), ylab = "Estimated standard deviation", xlab = "Date", main = "Historical volatility estimates", yaxis.ticks = 10, yaxis.right = FALSE, cex.axis = 1.1)
addLegend("topright", legend.names = colnames(hist_ts), col = c("blue", "red", "green"), lty = 1, lwd = 3, cex = 1.3, bty = "o")


# A1.3 --------------------------------------------------------------------
lambda = 0.94
L=63
start_value = (hist_volatility[L+1,1])^2

RiskMetric_volatility = rep(NA, n)
RiskMetric_volatility[L+1]=start_value
for (x in (L+2):n) {
  RiskMetric_volatility[x]=sqrt(lambda*RiskMetric_volatility[x-1]^2 + (1-lambda) * returns[x]^2)
}

#Construct dataframe with dates
RiskMetric_ts = xts(x=data.frame(hist_volatility[,1], RiskMetric_volatility), order.by = dates)
colnames(RiskMetric_ts) = c("Historic volatility (T=63)", "Riskmetrics")

#Plot the data
plot(RiskMetric_ts, type="l", lwd = 3, col=c("red","blue"), ylab = "Estimated standard deviation", xlab = "Date", main = "RiskMetrics volatility estimates", yaxis.ticks = 10, yaxis.right = FALSE, cex.axis = 1.1)
addLegend("topleft", legend.names = colnames(RiskMetric_ts), col = c("red", "blue"), lty = 1, lwd = 3, cex = 1.3, bty = "o")

# A1.4 --------------------------------------------------------------------
# Estimate model via GARCH(1,1)
GARCH_spec = ugarchspec(variance.model = list(model = "sGARCH", garchOrder = c(1, 1), variance.targeting = FALSE), mean.model = list(armaOrder = c(0, 0)), distribution.model = "norm")
GARCH_garch.fit = ugarchfit(data = time_series_data, GARCH_spec, out.sample = 5343-2532)
show(GARCH_garch.fit)

#Construct standardized residuals
GARCH_z = rugarch::residuals(GARCH_garch.fit, standardize = TRUE)
kurtosis(GARCH_z)
skewness(GARCH_z)
jarque.bera.test(GARCH_z)

# A1.5 --------------------------------------------------------------------
# Estimate model via ARCH(1)
ARCH_spec = ugarchspec(variance.model = list(model = "sGARCH", garchOrder = c(1, 0), variance.targeting = FALSE), mean.model = list(armaOrder = c(0, 0)), distribution.model = "norm")
setbounds(ARCH_spec)<-list(mu=c(-0.15,0.15))
ARCH_garch.fit = ugarchfit(data = time_series_data, ARCH_spec, out.sample = 5343-2532)
show(ARCH_garch.fit)

#Construct standardized residuals
ARCH_z = rugarch::residuals(ARCH_garch.fit, standardize = TRUE)
kurtosis(ARCH_z)
skewness(ARCH_z)
jarque.bera.test(ARCH_z)

#Plot the data
A1.5_ts = xts(x=data.frame(hist_volatility[1:2532,1], RiskMetric_volatility[1:2532], sigma(GARCH_garch.fit)[1:2532], sigma(ARCH_garch.fit)[1:2532]), order.by = dates[1:2532])
colnames(A1.5_ts) = c("Historic volatility (T=63)", "Riskmetrics", "GARCH(1,1)", "ARCH(1)")
plot(A1.5_ts, type="l", lwd = 3, col=c("red","green", "orange","blue"), ylim = c(0,6), ylab = "Estimated standard deviation", xlab = "Date", main = "Volatility estimates", yaxis.ticks = 10, yaxis.right = FALSE, cex.axis = 1.1)
addLegend("topleft", legend.names = colnames(A1.5_ts), col = c("red","green", "orange", "blue"), lty = 1, lwd = 3, cex = 1.3, bty = "o")

#Plot autocorrelation functions
ARCH_acf_z2 = acf(ARCH_z^2, lag.max = 200, plot = FALSE)$acf[-1]
GARCH_acf_z2 = acf(GARCH_z^2, lag.max = 200, plot = FALSE)$acf[-1]
lags = 1:200
confidence_interval = qnorm((1 + 0.95)/2) / sqrt(n)

plot(x=lags, y=ARCH_acf_z2, type="l", lwd = 3, col="blue", ylab = "Autocorrelation", xlab = "Lag", main = "Autocorrelation functions of squared standardized residuals", ylim = c(-0.1,0.4))
lines(GARCH_acf_z2, lwd = 3, col = "red")
abline(h = confidence_interval, lty = 2)
abline(h = -confidence_interval, lty = 2)
legend("topright", legend = c("ARCH(1)", "GARCH(1,1)"), col = c("blue", "red"), lty=1)

# A1.6 --------------------------------------------------------------------
#Threshold GARCH(1,1) model
TGARCH_spec = ugarchspec(variance.model = list(model = "gjrGARCH", garchOrder = c(1, 1), variance.targeting = FALSE), mean.model = list(armaOrder = c(0, 0)), distribution.model = "norm")
TGARCH_garch.fit = ugarchfit(data = time_series_data, TGARCH_spec, out.sample = 5343-2532)
show(TGARCH_garch.fit)

#GARCHX(1,1) model
X = xts(x=EUROSTOXX50[[3]], order.by = c(dates, as.Date("2021-01-01", format = "%Y-%m-%d"))[-1])
GARCHX_spec = ugarchspec(variance.model = list(model = "sGARCH", garchOrder = c(1, 1), variance.targeting = FALSE, external.regressors = X), mean.model = list(armaOrder = c(0, 0)), distribution.model = "norm")
setbounds(GARCHX_spec) = list(vxreg1 = c(-15,15))
GARCHX_garch.fit = ugarchfit(data = time_series_data[-1], GARCHX_spec, out.sample = 5343-2532)
show(GARCHX_garch.fit)

#Plot conditional standard deviation
A1.6_ts = xts(x=data.frame(sigma(GARCH_garch.fit),sigma(TGARCH_garch.fit), c(NA,sigma(GARCHX_garch.fit))), order.by=dates[1:2532])
colnames(A1.6_ts) = c("GARCH(1,1)", "TGARCH(1,1)", "GARCHX(1,1)")
plot(A1.6_ts, type="l", lwd = 3, col=c("blue","red","green"), ylab = "Standard deviation", xlab = "Date", main = "Conditional standard deviation in the GARCH models", yaxis.ticks = 10, yaxis.right = FALSE, cex.axis = 1.1)
addLegend("topleft", legend.names = c(colnames(A1.6_ts),"January 21, 2008"), col = c("blue","red", "green","black"), lty = c(1,1,1,2), lwd = 3, cex = 1.3, bty = "o")
addEventLines(events = xts(x="", order.by = dates[2038]), lwd = 3, lty = 2)

#Plot conditional standard deviation following January 21, 2008
plot(A1.6_ts[2038:2532], type="l", lwd = 3, col=c("blue","red","green"), ylim = c(0,7), ylab = "Standard deviation", xlab = "Date", main = "Conditional standard deviation in the GARCH models following January 21, 2008", yaxis.ticks = 10, yaxis.right = FALSE, cex.axis = 1.1)
addLegend("topleft", legend.names = colnames(A1.6_ts), col = c("blue","red","green"), lty = c(1,1,1,2), lwd = 3, cex = 1.3, bty = "o")

# A1.7 --------------------------------------------------------------------
#Make forecasts based on GARCH models from 2010-2020
forecast_ARCH = ugarchforecast(fitORspec = ARCH_garch.fit, n.ahead = 1, n.roll = 5343-2532)
forecast_GARCH = ugarchforecast(fitORspec = GARCH_garch.fit, n.ahead = 1, n.roll = 5343-2532)
forecast_TGARCH = ugarchforecast(fitORspec = TGARCH_garch.fit, n.ahead = 1, n.roll = 5343-2532)
forecast_GARCHX = ugarchforecast(fitORspec = GARCHX_garch.fit, n.ahead = 1, n.roll = 5343-2532, external.forecasts = list(vregfor = X[2532:5343]))

forecast_sigma_ARCH = sigma(forecast_ARCH)
forecast_sigma_GARCH = sigma(forecast_GARCH)
forecast_sigma_TGARCH = sigma(forecast_TGARCH)
forecast_sigma_GARCHX = sigma(forecast_GARCHX)

#test
mu = coef(GARCH_garch.fit)["mu"]
omega = coef(GARCH_garch.fit)["omega"]
alpha = coef(GARCH_garch.fit)["alpha1"]
beta = coef(GARCH_garch.fit)["beta1"]

forecast_test = rep(0, 5344-2532)
epsilon = returns[2532] - mu
forecast_test[1] = omega + alpha * epsilon^2 + beta*GARCH_garch.fit@fit$sigma[2532]^2

for(t in 2534:5344) {
  epsilon = returns[t-1] - mu
  forecast_test[t-2532] = omega + alpha * epsilon^2 + beta * forecast_test[t-1-2532]
}
test=xts(x = data.frame(forecast_test, as.numeric(forecast_sigma_GARCH)^2), order.by = dates[2532:5343])

#test2
mu = coef(GARCHX_garch.fit)["mu"]
omega = coef(GARCHX_garch.fit)["omega"]
alpha = coef(GARCHX_garch.fit)["alpha1"]
beta = coef(GARCHX_garch.fit)["beta1"]
vxreg = coef(GARCHX_garch.fit)["vxreg1"]

forecast_test2 = rep(0, 5344-2532)
epsilon = returns[2532] - mu
forecast_test2[1] = omega + alpha * epsilon^2 + beta*sigma(GARCHX_garch.fit)[2532-1]^2 + vxreg * as.numeric(X[2532])

for(t in 2534:5344) {
  epsilon = returns[t-1] - mu
  forecast_test2[t-2532] = omega + alpha * epsilon^2 + beta * forecast_test2[t-1-2532] + vxreg * X[t-1]
}
test2=xts(x = data.frame(forecast_test2, as.numeric(forecast_sigma_GARCHX)^2), order.by = dates[2532:5343])

#MSPE
fpm(forecast_ARCH) #compares returns with mu
fpm(forecast_GARCH)
fpm(forecast_TGARCH)
fpm(forecast_GARCHX)

MSPE_ARCH_returns = mean((forecast_sigma_ARCH[-2812]^2 - returns[2533:5343]^2)^2)
MSPE_GARCH_returns = mean((forecast_sigma_GARCH[-2812]^2 - returns[2533:5343]^2)^2)
MSPE_TGARCH_returns = mean((forecast_sigma_TGARCH[-2812]^2 - returns[2533:5343]^2)^2)
MSPE_GARCHX_returns = mean((forecast_sigma_GARCHX[-2812]^2 - returns[2533:5343]^2)^2)

MSPE_ARCH_volatility = mean((forecast_sigma_ARCH[-2812]^2 - realized_variance[2533:5343])^2)
MSPE_GARCH_volatility = mean((forecast_sigma_GARCH[-2812]^2 - realized_variance[2533:5343])^2)
MSPE_TGARCH_volatility = mean((forecast_sigma_TGARCH[-2812]^2 - realized_variance[2533:5343])^2)
MSPE_GARCHX_volatility = mean((forecast_sigma_GARCHX[-2812]^2 - realized_variance[2533:5343])^2)

#Plot forecasted standard deviation during
start = 2533
end = 5343
A1.7_ts = xts(x=data.frame(forecast_sigma_GARCH[(start-2532):(end-2532)]^2,forecast_sigma_TGARCH[(start-2532):(end-2532)]^2, forecast_sigma_GARCHX[(start-2532):(end-2532)]^2, realized_variance[start:end]), order.by=dates[start:end])
colnames(A1.7_ts) = c("GARCH(1,1)", "TGARCH(1,1)", "GARCHX(1,1)", "Realized Variance")
plot(A1.7_ts, type="l", lwd = 3, col=c("blue","red","green","orange"), ylab = "Forecasted variance", xlab = "Date", main = "Forecasted variance for the GARCH(1,1), TGARCH(1,1) and GARCHX(1,1) models", yaxis.ticks = 10, yaxis.right = FALSE, cex.axis = 1.1)
addLegend("topleft", legend.names = c(colnames(A1.7_ts),"June 24, 2016","December 6, 2018"), col = c("blue","red", "green","orange","black","black"), lty = c(1,1,1,1,2,3), lwd = c(3,3,3,3,2,2), cex = 1.2, bty = "o")
addEventLines(events = xts(x="", order.by = dates[4192]), lwd = 2, lty = 2)
addEventLines(events = xts(x="", order.by = dates[4820]), lwd = 2, lty = 3)


#Plot forecasted standard deviation during June-August 2016
start = 4175
end = 4240
A1.7_ts = xts(x=data.frame(forecast_sigma_GARCH[(start-2532):(end-2532)]^2,forecast_sigma_TGARCH[(start-2532):(end-2532)]^2, forecast_sigma_GARCHX[(start-2532):(end-2532)]^2, realized_variance[start:end]), order.by=dates[start:end])
colnames(A1.7_ts) = c("GARCH(1,1)", "TGARCH(1,1)", "GARCHX(1,1)", "Realized Variance")
plot(A1.7_ts, type="l", lwd = 3, col=c("blue","red","green","orange"), ylab = "Forecasted variance", xlab = "Date", main = "Forecasted variance for the GARCH(1,1), TGARCH(1,1) and GARCHX(1,1) models June-August 2016", yaxis.ticks = 10, yaxis.right = FALSE, cex.axis = 1.1)
addLegend("topright", legend.names = c(colnames(A1.7_ts),"June 24, 2016"), col = c("blue","red", "green","orange","black"), lty = c(1,1,1,1,2), lwd = 3, cex = 1.3, bty = "o")
addEventLines(events = xts(x="", order.by = dates[4192]), lwd = 3, lty = 2)

#Plot forecasted standard deviation during December 2018
start = 4817
end = 4836
A1.7_ts = xts(x=data.frame(forecast_sigma_GARCH[(start-2532):(end-2532)]^2,forecast_sigma_TGARCH[(start-2532):(end-2532)]^2, forecast_sigma_GARCHX[(start-2532):(end-2532)]^2, realized_variance[start:end]), order.by=dates[start:end])
colnames(A1.7_ts) = c("GARCH(1,1)", "TGARCH(1,1)", "GARCHX(1,1)", "Realized Variance")
plot(A1.7_ts, type="l", lwd = 3, col=c("blue","red","green","orange"), ylab = "Forecasted variance", xlab = "Date", main = "Forecasted variance for the GARCH(1,1), TGARCH(1,1) and GARCHX(1,1) models during December 2018", yaxis.ticks = 10, yaxis.right = FALSE, cex.axis = 1.1)
addLegend("topright", legend.names = c(colnames(A1.7_ts),"December 6, 2018"), col = c("blue","red", "green","orange","black"), lty = c(1,1,1,1,2), lwd = 3, cex = 1.3, bty = "o")
addEventLines(events = xts(x="", order.by = dates[4820]), lwd = 3, lty = 2)

# A1.8_historical_volatility_VaR ------------------------------------------
mean_historical_volatility= mean(returns[1:2532])
VaR.estimate_historical_volatility = matrix(nrow=2811, ncol=3)
moving_quantile=c(0.10, 0.05, 0.01)
for (y in 1:3){
  q = moving_quantile[y]
  for (x in 1:2811){
    VaR.estimate_historical_volatility[x,y]=mean_historical_volatility+qnorm(q)*sqrt(hist_volatility[2532+x,2])
  }
}

plot(x = dates[2533:5343], y = returns[2533:5343], type="l", col="blue", lwd=2, xlab="Dates", ylab="VaR", main = "VaR based on historical volatility versus returns")
lines(x = dates[2533:5343], y=VaR.estimate_historical_volatility[,1], col="green", lwd=3)
lines(x = dates[2533:5343], y=VaR.estimate_historical_volatility[,2], col="yellow", lwd=3)
lines(x = dates[2533:5343], y=VaR.estimate_historical_volatility[,3], col="red", lwd=3)
legend("topright", legend = c("Return", "VaR(0.90,1)", "VaR(0.95,1)", "VaR(0.99,1)"), col=c("blue", "green", "yellow", "red"), lty=1, cex=0.5, )

#Test for unconditional coverage
T_1_historical_volatility = c(0,0,0)
for (j in 1:3){
  for (i in 1:2811){
    if(returns[2532+i] < VaR.estimate_historical_volatility[i,j]){
      T_1_historical_volatility[j] = T_1_historical_volatility[j] + 1
    }
  }
}

pi_historical_volatility=c(0,0,0)
for (x in 1:3){
  pi_historical_volatility[x]=T_1_historical_volatility[x]/2811
}

LR_stat_historical_volatility=c(0,0,0)
for (z in 1:3){
  numerator = (2811-T_1_historical_volatility[z])*log(1-moving_quantile[z])+T_1_historical_volatility[z]*log(moving_quantile[z])
  denominator = (2811-T_1_historical_volatility[z])*log(1-pi_historical_volatility[z])+T_1_historical_volatility[z]*log(pi_historical_volatility[z])
  LR_stat_historical_volatility[z]=-2*(numerator-denominator)
}
pvalue_historical_volatility=c(0,0,0)
pvalue_historical_volatility[1] = pchisq(LR_stat_historical_volatility[1], 1, lower.tail = FALSE)
pvalue_historical_volatility[2] = pchisq(LR_stat_historical_volatility[2], 1, lower.tail = FALSE)
pvalue_historical_volatility[3] = pchisq(LR_stat_historical_volatility[3], 1, lower.tail = FALSE)

#Test for independence
T_00_historical_volatility=c(0,0,0)
T_01_historical_volatility=c(0,0,0)
T_11_historical_volatility=c(0,0,0)
T_10_historical_volatility=c(0,0,0)
for (j in 1:3){
  for (i in 1:1076){
    if(returns[2532+i] < VaR.estimate_historical_volatility[i,j]){
      if (returns[2532+i+1] < VaR.estimate_historical_volatility[i+1,j]){
        T_11_historical_volatility[j]=T_11_historical_volatility[j]+1
      }
    }
    if(returns[2532+i] > VaR.estimate_historical_volatility[i,j]){
      if (returns[2532+i+1] > VaR.estimate_historical_volatility[i+1,j]){
        T_00_historical_volatility[j]=T_00_historical_volatility[j]+1
      }
    }
    if(returns[2532+i] < VaR.estimate_historical_volatility[i,j]){
      if (returns[2532+i+1] > VaR.estimate_historical_volatility[i+1,j]){
        T_10_historical_volatility[j]=T_10_historical_volatility[j]+1
      }
    } 
    if(returns[2532+i] > VaR.estimate_historical_volatility[i,j]){
      if (returns[2532+i+1] < VaR.estimate_historical_volatility[i+1,j]){
        T_01_historical_volatility[j]=T_01_historical_volatility[j]+1
      }
    } 
  }
}

pi_01_historical_volatility=c(0,0,0)
for (x in 1:3){
  pi_01_historical_volatility[x]=T_01_historical_volatility[x]/(T_01_historical_volatility[x]+T_00_historical_volatility[x])
}

pi_11_historical_volatility=c(0,0,0)
for (x in 1:3){
  pi_11_historical_volatility[x]=T_11_historical_volatility[x]/(T_11_historical_volatility[x]+T_10_historical_volatility[x])
}

pi_2_historical_volatility=c(0,0,0)
for (x in 1:3){
  pi_2_historical_volatility[x]=(T_11_historical_volatility[x]+T_01_historical_volatility[x])/(T_11_historical_volatility[x]+T_10_historical_volatility[x]+T_01_historical_volatility[x]+T_00_historical_volatility[x])
}

LR_stat_indep_historical_volatility=c(0,0,0)
for (z in 1:3){
  numerator = (T_00_historical_volatility[z]+T_10_historical_volatility[z])*log(1-pi_2_historical_volatility[z])+(T_01_historical_volatility[z]+T_11_historical_volatility[z])*log(pi_2_historical_volatility[z])
  denominator = T_00_historical_volatility[z]*log(1-pi_01_historical_volatility[z])+T_01_historical_volatility[z]*log(pi_01_historical_volatility[z])+T_10_historical_volatility[z]*log(1-pi_11_historical_volatility[z])+T_11_historical_volatility[z]*log(pi_11_historical_volatility[z])
  LR_stat_indep_historical_volatility[z]=-2*(numerator-denominator)
}
pvalue_indep_historical_volatility=c(0,0,0)
pvalue_indep_historical_volatility[1]=pchisq(LR_stat_indep_historical_volatility[1], 1, lower.tail = FALSE)
pvalue_indep_historical_volatility[2]=pchisq(LR_stat_indep_historical_volatility[2], 1, lower.tail = FALSE)
pvalue_indep_historical_volatility[3]=pchisq(LR_stat_indep_historical_volatility[3], 1, lower.tail = FALSE)
# A1.8_riskmetrics_VaR ----------------------------------------------------
mean_riskmetrics= mean(returns[1:2532])
VaR.estimate_riskmetrics = matrix(nrow=2811, ncol=3)
moving_quantile=c(0.10, 0.05, 0.01)
for (y in 1:3){
  q = moving_quantile[y]
  for (x in 1:2811){
    VaR.estimate_riskmetrics[x,y]=mean_riskmetrics+qnorm(q)*RiskMetric_volatility[2532+x]
  }
}

plot(x = dates[2533:5343], y = returns[2533:5343], type="l", col="blue", lwd=2, xlab="Dates", ylab="VaR", main = "VaR based on riskmetrics versus returns")
lines(x = dates[2533:5343], y=VaR.estimate_riskmetrics[,1], col="green", lwd=2)
lines(x = dates[2533:5343], y=VaR.estimate_riskmetrics[,2], col="yellow", lwd=2)
lines(x = dates[2533:5343], y=VaR.estimate_riskmetrics[,3], col="red", lwd=2)
legend("topright", legend = c("Return", "VaR(0.90,1)", "VaR(0.95,1)", "VaR(0.99,1)"), col=c("blue", "green", "yellow", "red"), lty=1, cex=0.5, )

#Test for unconditional coverage
T_1_riskmetrics = c(0,0,0)
for (j in 1:3){
  for (i in 1:2811){
    if(returns[2532+i] < VaR.estimate_riskmetrics[i,j]){
      T_1_riskmetrics[j] = T_1_riskmetrics[j] + 1
    }
  }
}

pi_riskmetrics=c(0,0,0)
for (x in 1:3){
  pi_riskmetrics[x]=T_1_riskmetrics[x]/2811
}

LR_stat_riskmetrics=c(0,0,0)
for (z in 1:3){
  numerator = (2811-T_1_riskmetrics[z])*log(1-moving_quantile[z])+T_1_riskmetrics[z]*log(moving_quantile[z])
  denominator = (2811-T_1_riskmetrics[z])*log(1-pi_riskmetrics[z])+T_1_riskmetrics[z]*log(pi_riskmetrics[z])
  LR_stat_riskmetrics[z]=-2*(numerator-denominator)
}
pvalue_riskmetrics=c(0,0,0)
pvalue_riskmetrics[1] = pchisq(LR_stat_riskmetrics[1], 1, lower.tail = FALSE)
pvalue_riskmetrics[2] = pchisq(LR_stat_riskmetrics[2], 1, lower.tail = FALSE)
pvalue_riskmetrics[3] = pchisq(LR_stat_riskmetrics[3], 1, lower.tail = FALSE)

#Test for independence
T_00_riskmetrics=c(0,0,0)
T_01_riskmetrics=c(0,0,0)
T_11_riskmetrics=c(0,0,0)
T_10_riskmetrics=c(0,0,0)
for (j in 1:3){
  for (i in 1:1076){
    if(returns[2532+i] < VaR.estimate_riskmetrics[i,j]){
      if (returns[2532+i+1] < VaR.estimate_riskmetrics[i+1,j]){
        T_11_riskmetrics[j]=T_11_riskmetrics[j]+1
      }
    }
    if(returns[2532+i] > VaR.estimate_riskmetrics[i,j]){
      if (returns[2532+i+1] > VaR.estimate_riskmetrics[i+1,j]){
        T_00_riskmetrics[j]=T_00_riskmetrics[j]+1
      }
    }
    if(returns[2532+i] < VaR.estimate_riskmetrics[i,j]){
      if (returns[2532+i+1] > VaR.estimate_riskmetrics[i+1,j]){
        T_10_riskmetrics[j]=T_10_riskmetrics[j]+1
      }
    } 
    if(returns[2532+i] > VaR.estimate_riskmetrics[i,j]){
      if (returns[2532+i+1] < VaR.estimate_riskmetrics[i+1,j]){
        T_01_riskmetrics[j]=T_01_riskmetrics[j]+1
      }
    } 
  }
}

pi_01_riskmetrics=c(0,0,0)
for (x in 1:3){
  pi_01_riskmetrics[x]=T_01_riskmetrics[x]/(T_01_riskmetrics[x]+T_00_riskmetrics[x])
}

pi_11_riskmetrics=c(0,0,0)
for (x in 1:3){
  pi_11_riskmetrics[x]=T_11_riskmetrics[x]/(T_11_riskmetrics[x]+T_10_riskmetrics[x])
}

pi_2_riskmetrics=c(0,0,0)
for (x in 1:3){
  pi_2_riskmetrics[x]=(T_11_riskmetrics[x]+T_01_riskmetrics[x])/(T_11_riskmetrics[x]+T_10_riskmetrics[x]+T_01_riskmetrics[x]+T_00_riskmetrics[x])
}

LR_stat_indep_riskmetrics=c(0,0,0)
for (z in 1:3){
  numerator = (T_00_riskmetrics[z]+T_10_riskmetrics[z])*log(1-pi_2_riskmetrics[z])+(T_01_riskmetrics[z]+T_11_riskmetrics[z])*log(pi_2_riskmetrics[z])
  denominator = T_00_riskmetrics[z]*log(1-pi_01_riskmetrics[z])+T_01_riskmetrics[z]*log(pi_01_riskmetrics[z])+T_10_riskmetrics[z]*log(1-pi_11_riskmetrics[z])+T_11_riskmetrics[z]*log(pi_11_riskmetrics[z])
  LR_stat_indep_riskmetrics[z]=-2*(numerator-denominator)
}
pvalue_indep_riskmetrics=c(0,0,0)
pvalue_indep_riskmetrics[1]=pchisq(LR_stat_indep_riskmetrics[1], 1, lower.tail = FALSE)
pvalue_indep_riskmetrics[2]=pchisq(LR_stat_indep_riskmetrics[2], 1, lower.tail = FALSE)
pvalue_indep_riskmetrics[3]=pchisq(LR_stat_indep_riskmetrics[3], 1, lower.tail = FALSE)
# A1.8_GARCH_VaR ----------------------------------------------------------
mean_garch= GARCH_garch.fit@fit$coef[1]
VaR.estimate_garch = matrix(nrow=2811, ncol=3)
moving_quantile=c(0.10, 0.05, 0.01)
for (y in 1:3){
  q = moving_quantile[y]
  for (x in 1:2811){
    VaR.estimate_garch[x,y]=mean_garch+qnorm(q)*sqrt(forecast_sigma_GARCH[x])
  }
}

plot(x = dates[2533:5343], y = returns[2533:5343], type="l", col="blue", lwd=2, xlab="Dates", ylab="VaR", main = "VaR based on GARCH(1,1) versus returns")
lines(x = dates[2533:5343], y=VaR.estimate_garch[,1], col="green", lwd=2)
lines(x = dates[2533:5343], y=VaR.estimate_garch[,2], col="yellow", lwd=2)
lines(x = dates[2533:5343], y=VaR.estimate_garch[,3], col="red", lwd=2)
legend("topright", legend = c("Return", "VaR(0.90,1)", "VaR(0.95,1)", "VaR(0.99,1)"), col=c("blue", "green", "yellow", "red"), lty=1, cex=0.5, )

#Test for unconditional coverage
T_1_garch = c(0,0,0)
for (j in 1:3){
  for (i in 1:2811){
    if(returns[2532+i] < VaR.estimate_garch[i,j]){
      T_1_garch[j] = T_1_garch[j] + 1
    }
  }
}

pi_garch=c(0,0,0)
for (x in 1:3){
  pi_garch[x]=T_1_garch[x]/2811
}

LR_stat_garch=c(0,0,0)
for (z in 1:3){
  numerator = (2811-T_1_garch[z])*log(1-moving_quantile[z])+T_1_garch[z]*log(moving_quantile[z])
  denominator = (2811-T_1_garch[z])*log(1-pi_garch[z])+T_1_garch[z]*log(pi_garch[z])
  LR_stat_garch[z]=-2*(numerator-denominator)
}
pvalue_garch=c(0,0,0)
pvalue_garch[1] = pchisq(LR_stat_garch[1], 1, lower.tail = FALSE)
pvalue_garch[2] = pchisq(LR_stat_garch[2], 1, lower.tail = FALSE)
pvalue_garch[3] = pchisq(LR_stat_garch[3], 1, lower.tail = FALSE)

#Test for independence
T_00_garch=c(0,0,0)
T_01_garch=c(0,0,0)
T_11_garch=c(0,0,0)
T_10_garch=c(0,0,0)
for (j in 1:3){
  for (i in 1:1076){
    if(returns[2532+i] < VaR.estimate_garch[i,j]){
      if (returns[2532+i+1] < VaR.estimate_garch[i+1,j]){
        T_11_garch[j]=T_11_garch[j]+1
      }
    }
    if(returns[2532+i] > VaR.estimate_garch[i,j]){
      if (returns[2532+i+1] > VaR.estimate_garch[i+1,j]){
        T_00_garch[j]=T_00_garch[j]+1
      }
    }
    if(returns[2532+i] < VaR.estimate_garch[i,j]){
      if (returns[2532+i+1] > VaR.estimate_garch[i+1,j]){
        T_10_garch[j]=T_10_garch[j]+1
      }
    } 
    if(returns[2532+i] > VaR.estimate_garch[i,j]){
      if (returns[2532+i+1] < VaR.estimate_garch[i+1,j]){
        T_01_garch[j]=T_01_garch[j]+1
      }
    } 
  }
}

pi_01_garch=c(0,0,0)
for (x in 1:3){
  pi_01_garch[x]=T_01_garch[x]/(T_01_garch[x]+T_00_garch[x])
}

pi_11_garch=c(0,0,0)
for (x in 1:3){
  pi_11_garch[x]=T_11_garch[x]/(T_11_garch[x]+T_10_garch[x])
}

pi_2_garch=c(0,0,0)
for (x in 1:3){
  pi_2_garch[x]=(T_11_garch[x]+T_01_garch[x])/(T_11_garch[x]+T_10_garch[x]+T_01_garch[x]+T_00_garch[x])
}

LR_stat_indep_garch=c(0,0,0)
for (z in 1:3){
  numerator = (T_00_garch[z]+T_10_garch[z])*log(1-pi_2_garch[z])+(T_01_garch[z]+T_11_garch[z])*log(pi_2_garch[z])
  denominator = T_00_garch[z]*log(1-pi_01_garch[z])+T_01_garch[z]*log(pi_01_garch[z])+T_10_garch[z]*log(1-pi_11_garch[z])+T_11_garch[z]*log(pi_11_garch[z])
  LR_stat_indep_garch[z]=-2*(numerator-denominator)
}
pvalue_indep_garch=c(0,0,0)
pvalue_indep_garch[1]=pchisq(LR_stat_indep_garch[1], 1, lower.tail = FALSE)
pvalue_indep_garch[2]=pchisq(LR_stat_indep_garch[2], 1, lower.tail = FALSE)
pvalue_indep_garch[3]=pchisq(LR_stat_indep_garch[3], 1, lower.tail = FALSE)
# A1.8_TGARCH_VaR ----------------------------------------------------------
mean_tgarch= TGARCH_garch.fit@fit$coef[1]
VaR.estimate_tgarch = matrix(nrow=2811, ncol=3)
moving_quantile=c(0.10, 0.05, 0.01)
for (y in 1:3){
  q = moving_quantile[y]
  for (x in 1:2811){
    VaR.estimate_tgarch[x,y]=mean_tgarch+qnorm(q)*sqrt(forecast_sigma_TGARCH[x])
  }
}

plot(x = dates[2533:5343], y = returns[2533:5343], type="l", col="blue", lwd=2, xlab="Dates", ylab="VaR", main = "VaR based on TGARCH(1,1) versus returns")
lines(x = dates[2533:5343], y=VaR.estimate_tgarch[,1], col="green", lwd=2)
lines(x = dates[2533:5343], y=VaR.estimate_tgarch[,2], col="yellow", lwd=2)
lines(x = dates[2533:5343], y=VaR.estimate_tgarch[,3], col="red", lwd=2)
legend("topright", legend = c("Return", "VaR(0.90,1)", "VaR(0.95,1)", "VaR(0.99,1)"), col=c("blue", "green", "yellow", "red"), lty=1, cex=0.5, )

#Test for unconditional coverage
T_1_tgarch = c(0,0,0)
for (j in 1:3){
  for (i in 1:2811){
    if(returns[2532+i] < VaR.estimate_tgarch[i,j]){
      T_1_tgarch[j] = T_1_tgarch[j] + 1
    }
  }
}

pi_tgarch=c(0,0,0)
for (x in 1:3){
  pi_tgarch[x]=T_1_tgarch[x]/2811
}

LR_stat_tgarch=c(0,0,0)
for (z in 1:3){
  numerator = (2811-T_1_tgarch[z])*log(1-moving_quantile[z])+T_1_tgarch[z]*log(moving_quantile[z])
  denominator = (2811-T_1_tgarch[z])*log(1-pi_tgarch[z])+T_1_tgarch[z]*log(pi_tgarch[z])
  LR_stat_tgarch[z]=-2*(numerator-denominator)
}
pvalue_tgarch=c(0,0,0)
pvalue_tgarch[1] = pchisq(LR_stat_tgarch[1], 1, lower.tail = FALSE)
pvalue_tgarch[2] = pchisq(LR_stat_tgarch[2], 1, lower.tail = FALSE)
pvalue_tgarch[3] = pchisq(LR_stat_tgarch[3], 1, lower.tail = FALSE)

#Test for independence
T_00_tgarch=c(0,0,0)
T_01_tgarch=c(0,0,0)
T_11_tgarch=c(0,0,0)
T_10_tgarch=c(0,0,0)
for (j in 1:3){
  for (i in 1:1076){
    if(returns[2532+i] < VaR.estimate_tgarch[i,j]){
      if (returns[2532+i+1] < VaR.estimate_tgarch[i+1,j]){
        T_11_tgarch[j]=T_11_tgarch[j]+1
      }
    }
    if(returns[2532+i] > VaR.estimate_tgarch[i,j]){
      if (returns[2532+i+1] > VaR.estimate_tgarch[i+1,j]){
        T_00_tgarch[j]=T_00_tgarch[j]+1
      }
    }
    if(returns[2532+i] < VaR.estimate_tgarch[i,j]){
      if (returns[2532+i+1] > VaR.estimate_tgarch[i+1,j]){
        T_10_tgarch[j]=T_10_tgarch[j]+1
      }
    } 
    if(returns[2532+i] > VaR.estimate_tgarch[i,j]){
      if (returns[2532+i+1] < VaR.estimate_tgarch[i+1,j]){
        T_01_tgarch[j]=T_01_tgarch[j]+1
      }
    } 
  }
}

pi_01_tgarch=c(0,0,0)
for (x in 1:3){
  pi_01_tgarch[x]=T_01_tgarch[x]/(T_01_tgarch[x]+T_00_tgarch[x])
}

pi_11_tgarch=c(0,0,0)
for (x in 1:3){
  pi_11_tgarch[x]=T_11_tgarch[x]/(T_11_tgarch[x]+T_10_tgarch[x])
}

pi_2_tgarch=c(0,0,0)
for (x in 1:3){
  pi_2_tgarch[x]=(T_11_tgarch[x]+T_01_tgarch[x])/(T_11_tgarch[x]+T_10_tgarch[x]+T_01_tgarch[x]+T_00_tgarch[x])
}

LR_stat_indep_tgarch=c(0,0,0)
for (z in 1:3){
  numerator = (T_00_tgarch[z]+T_10_tgarch[z])*log(1-pi_2_tgarch[z])+(T_01_tgarch[z]+T_11_tgarch[z])*log(pi_2_tgarch[z])
  denominator = T_00_tgarch[z]*log(1-pi_01_tgarch[z])+T_01_tgarch[z]*log(pi_01_tgarch[z])+T_10_tgarch[z]*log(1-pi_11_tgarch[z])+T_11_tgarch[z]*log(pi_11_tgarch[z])
  LR_stat_indep_tgarch[z]=-2*(numerator-denominator)
}
pvalue_indep_tgarch=c(0,0,0)
pvalue_indep_tgarch[1]=pchisq(LR_stat_indep_tgarch[1], 1, lower.tail = FALSE)
pvalue_indep_tgarch[2]=pchisq(LR_stat_indep_tgarch[2], 1, lower.tail = FALSE)
pvalue_indep_tgarch[3]=pchisq(LR_stat_indep_tgarch[3], 1, lower.tail = FALSE)
# A1.8_GARCHX_VaR ----------------------------------------------------------
mean_garchx= GARCHX_garch.fit@fit$coef[1]
VaR.estimate_garchx = matrix(nrow=2811, ncol=3)
moving_quantile=c(0.10, 0.05, 0.01)
for (y in 1:3){
  q = moving_quantile[y]
  for (x in 1:2811){
    VaR.estimate_garchx[x,y]=mean_garchx+qnorm(q)*sqrt(forecast_sigma_GARCHX[x])
  }
}

plot(x = dates[2533:5343], y = returns[2533:5343], type="l", col="blue", lwd=2, xlab="Dates", ylab="VaR", main = "VaR based on GARCHX(1,1) versus returns")
lines(x = dates[2533:5343], y=VaR.estimate_garchx[,1], col="green", lwd=2)
lines(x = dates[2533:5343], y=VaR.estimate_garchx[,2], col="yellow", lwd=2)
lines(x = dates[2533:5343], y=VaR.estimate_garchx[,3], col="red", lwd=2)
legend("topright", legend = c("Return", "VaR(0.90,1)", "VaR(0.95,1)", "VaR(0.99,1)"), col=c("blue", "green", "yellow", "red"), lty=1, cex=0.5, )

#Test for unconditional coverage
T_1_garchx = c(0,0,0)
for (j in 1:3){
  for (i in 1:2811){
    if(returns[2532+i] < VaR.estimate_garchx[i,j]){
      T_1_garchx[j] = T_1_garchx[j] + 1
    }
  }
}

pi_garchx=c(0,0,0)
for (x in 1:3){
  pi_garchx[x]=T_1_garchx[x]/2811
}

LR_stat_garchx=c(0,0,0)
for (z in 1:3){
  numerator = (2811-T_1_garchx[z])*log(1-moving_quantile[z])+T_1_garchx[z]*log(moving_quantile[z])
  denominator = (2811-T_1_garchx[z])*log(1-pi_garchx[z])+T_1_garchx[z]*log(pi_garchx[z])
  LR_stat_garchx[z]=-2*(numerator-denominator)
}
pvalue_garchx=c(0,0,0)
pvalue_garchx[1] = pchisq(LR_stat_garchx[1], 1, lower.tail = FALSE)
pvalue_garchx[2] = pchisq(LR_stat_garchx[2], 1, lower.tail = FALSE)
pvalue_garchx[3] = pchisq(LR_stat_garchx[3], 1, lower.tail = FALSE)

#Test for independence
T_00_garchx=c(0,0,0)
T_01_garchx=c(0,0,0)
T_11_garchx=c(0,0,0)
T_10_garchx=c(0,0,0)
for (j in 1:3){
  for (i in 1:1076){
    if(returns[2532+i] < VaR.estimate_garchx[i,j]){
      if (returns[2532+i+1] < VaR.estimate_garchx[i+1,j]){
        T_11_garchx[j]=T_11_garchx[j]+1
      }
    }
    if(returns[2532+i] > VaR.estimate_garchx[i,j]){
      if (returns[2532+i+1] > VaR.estimate_garchx[i+1,j]){
        T_00_garchx[j]=T_00_garchx[j]+1
      }
    }
    if(returns[2532+i] < VaR.estimate_garchx[i,j]){
      if (returns[2532+i+1] > VaR.estimate_garchx[i+1,j]){
        T_10_garchx[j]=T_10_garchx[j]+1
      }
    } 
    if(returns[2532+i] > VaR.estimate_garchx[i,j]){
      if (returns[2532+i+1] < VaR.estimate_garchx[i+1,j]){
        T_01_garchx[j]=T_01_garchx[j]+1
      }
    } 
  }
}

pi_01_garchx=c(0,0,0)
for (x in 1:3){
  pi_01_garchx[x]=T_01_garchx[x]/(T_01_garchx[x]+T_00_garchx[x])
}

pi_11_garchx=c(0,0,0)
for (x in 1:3){
  pi_11_garchx[x]=T_11_garchx[x]/(T_11_garchx[x]+T_10_garchx[x])
}

pi_2_garchx=c(0,0,0)
for (x in 1:3){
  pi_2_garchx[x]=(T_11_garchx[x]+T_01_garchx[x])/(T_11_garchx[x]+T_10_garchx[x]+T_01_garchx[x]+T_00_garchx[x])
}

LR_stat_indep_garchx=c(0,0,0)
for (z in 1:3){
  numerator = (T_00_garchx[z]+T_10_garchx[z])*log(1-pi_2_garchx[z])+(T_01_garchx[z]+T_11_garchx[z])*log(pi_2_garchx[z])
  denominator = T_00_garchx[z]*log(1-pi_01_garchx[z])+T_01_garchx[z]*log(pi_01_garchx[z])+T_10_garchx[z]*log(1-pi_11_garchx[z])+T_11_garchx[z]*log(pi_11_garchx[z])
  LR_stat_indep_garchx[z]=-2*(numerator-denominator)
}
pvalue_indep_garchx=c(0,0,0)
pvalue_indep_garchx[1]=pchisq(LR_stat_indep_garchx[1], 1, lower.tail = FALSE)
pvalue_indep_garchx[2]=pchisq(LR_stat_indep_garchx[2], 1, lower.tail = FALSE)
pvalue_indep_garchx[3]=pchisq(LR_stat_indep_garchx[3], 1, lower.tail = FALSE)





ES.estimate_historical_volatility = matrix(nrow=2811, ncol=3)
moving_quantile=c(0.10, 0.05, 0.01)
for (y in 1:3){
  q = moving_quantile[y]
  for (x in 1:2811){
    ES.estimate_historical_volatility[x,y]=mean_historical_volatility-sqrt(hist_volatility[2532+x,2])*dnorm(qnorm(q))/q
  }
}

plot(x = dates[2533:5343], y = returns[2533:5343], type="l", col="blue", lwd=2, xlab="Dates", ylab="VaR", main = "ES based on historical volatility versus returns")
lines(x = dates[2533:5343], y=ES.estimate_historical_volatility[,1], col="green", lwd=3)
lines(x = dates[2533:5343], y=ES.estimate_historical_volatility[,2], col="yellow", lwd=3)
lines(x = dates[2533:5343], y=ES.estimate_historical_volatility[,3], col="red", lwd=3)
legend("topright", legend = c("Return", "ES(0.90,1)", "ES(0.95,1)", "ES(0.99,1)"), col=c("blue", "green", "yellow", "red"), lty=1, cex=0.5, )


# A1.8 Expected Shortfall evaluation --------------------------------------
FZLoss(data = returns[2533:5343], VaR = VaR.estimate_historical_volatility, ES = ES.estimate_historical_volatility)


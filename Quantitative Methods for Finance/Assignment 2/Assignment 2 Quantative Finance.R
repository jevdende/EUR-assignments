#install.packages("readxl") # for data import
#install.packages("moments") # for Skewness, Kurtosis and Jarque-Bera test
#install.packages("tseries") # for autocorrelation and autovariance
#install.packages("dplyr")
#install.packages("ggplot2")
#install.packages("rugarch")
#install.packages("xts")
#install.packages("GAS")
#install.packages("forecast")

library(readxl)
library(moments)
library(tseries)
library(dplyr)
library(ggplot2)
library(rugarch)
library(xts)
library(GAS)
library(forecast)

USYIELDSLW_8521 <- read_excel("USYIELDSLW - 8521.xlsx")

USYIELDSLW_estimation = USYIELDSLW_8521[1:240,]
USYIELDSLW_forecast = USYIELDSLW_8521[241:444,]
USYIELDSLW_forecast_lag = USYIELDSLW_8521[235:438,]
T = 60 #Estimation window

# Random Walk -------------------------------------------------------------
#Normal
forecasts_RW = matrix(nrow = 444-240, ncol = 17)
for (i in 2:18) {
  forecasts_RW[,i-1] = USYIELDSLW_forecast_lag[[i]]
}

#Rolling window
forecasts_RW_Roll = matrix(nrow = 444-240, ncol = 17)
for (i in 2:18) {
  forecasts_RW_Roll[,i-1] = USYIELDSLW_forecast_lag[[i]]
}

# AR1 ---------------------------------------------------------------------
#Normal
C_AR1 = matrix(ncol = 2, nrow = 17)
forecasts_AR1 = matrix(nrow = 444-240, ncol = 17)
for (i in 2:18) {
  AR1 = lm(USYIELDSLW_estimation[[i]] ~ lag(USYIELDSLW_estimation[[i]], 6))
  C_AR1[i-1,] = AR1$coef
  forecasts_AR1[,i-1] = C_AR1[i-1,1] + USYIELDSLW_forecast_lag[[i]]*C_AR1[i-1,2]
  #for (j in 1:204) {
  #  forecasts_AR1[j,i-1] = C[i-1,2] + USYIELDSLW_forecast_lag[[i]][j]*C[i-1,1]
  #}
}

#Rolling window
C_AR1_Roll = matrix(ncol = 2, nrow = 17)
forecasts_AR1_Roll = matrix(nrow = 444-240, ncol = 17)
for (t in 241:444) {
  for (i in 2:18) {
    forecast_sample = USYIELDSLW_8521[[i]][(t-T):(t-1)]
    AR1_Roll = lm(forecast_sample ~ lag(forecast_sample, 6))
    C_AR1_Roll[i-1,] = AR1_Roll$coef
    forecasts_AR1_Roll[t-240,i-1] = C_AR1_Roll[i-1,1] + USYIELDSLW_forecast_lag[[t-240,i]]*C_AR1_Roll[i-1,2]
  }
}

# VAR1 --------------------------------------------------------------------
#Normal
forecasts_VAR1 = matrix(nrow = 444-240, ncol = 17)
C_VAR1 = matrix(ncol = 18, nrow = 17)
for (i in 2:18) {
  VAR1 = lm(USYIELDSLW_estimation[[i]] ~ lag(USYIELDSLW_estimation[[2]], 6)+lag(USYIELDSLW_estimation[[3]], 6)
            +lag(USYIELDSLW_estimation[[4]], 6)+lag(USYIELDSLW_estimation[[5]], 6)
            +lag(USYIELDSLW_estimation[[6]], 6)+lag(USYIELDSLW_estimation[[7]], 6)
            +lag(USYIELDSLW_estimation[[8]], 6)+lag(USYIELDSLW_estimation[[9]], 6)
            +lag(USYIELDSLW_estimation[[10]], 6)+lag(USYIELDSLW_estimation[[11]], 6)
            +lag(USYIELDSLW_estimation[[12]], 6)+lag(USYIELDSLW_estimation[[13]], 6)
            +lag(USYIELDSLW_estimation[[14]], 6)+lag(USYIELDSLW_estimation[[15]], 6)
            +lag(USYIELDSLW_estimation[[16]], 6)+lag(USYIELDSLW_estimation[[17]], 6)
            +lag(USYIELDSLW_estimation[[18]], 6))
  C_VAR1[i-1,] = VAR1$coef
  forecasts_VAR1[,i-1] = C_VAR1[i-1,1] + USYIELDSLW_forecast_lag[[2]]*C_VAR1[i-1,2] + 
    USYIELDSLW_forecast_lag[[3]]*C_VAR1[i-1,3] + USYIELDSLW_forecast_lag[[4]]*C_VAR1[i-1,4] + 
    USYIELDSLW_forecast_lag[[5]]*C_VAR1[i-1,5] + USYIELDSLW_forecast_lag[[6]]*C_VAR1[i-1,6] + 
    USYIELDSLW_forecast_lag[[7]]*C_VAR1[i-1,7] + USYIELDSLW_forecast_lag[[8]]*C_VAR1[i-1,8] + 
    USYIELDSLW_forecast_lag[[9]]*C_VAR1[i-1,9] + USYIELDSLW_forecast_lag[[10]]*C_VAR1[i-1,10] + 
    USYIELDSLW_forecast_lag[[11]]*C_VAR1[i-1,11] + USYIELDSLW_forecast_lag[[12]]*C_VAR1[i-1,12] + 
    USYIELDSLW_forecast_lag[[13]]*C_VAR1[i-1,13] + USYIELDSLW_forecast_lag[[14]]*C_VAR1[i-1,14] + 
    USYIELDSLW_forecast_lag[[15]]*C_VAR1[i-1,15] + USYIELDSLW_forecast_lag[[16]]*C_VAR1[i-1,16] + 
    USYIELDSLW_forecast_lag[[17]]*C_VAR1[i-1,17] + USYIELDSLW_forecast_lag[[18]]*C_VAR1[i-1,18]
}

#Rolling window
forecasts_VAR1_Roll = matrix(nrow = 444-240, ncol = 17)
C_VAR1_Roll = matrix(ncol = 18, nrow = 17)
for (t in 241:444) {
  for (i in 2:18) {
    forecast_sample = USYIELDSLW_8521[(t-T):(t-1),]
    VAR1_Roll = lm(forecast_sample[[i]] ~ lag(forecast_sample[[2]], 6)+lag(forecast_sample[[3]], 6)
                 +lag(forecast_sample[[4]], 6)+lag(forecast_sample[[5]], 6)
                 +lag(forecast_sample[[6]], 6)+lag(forecast_sample[[7]], 6)
                 +lag(forecast_sample[[8]], 6)+lag(forecast_sample[[9]], 6)
                 +lag(forecast_sample[[10]], 6)+lag(forecast_sample[[11]], 6)
                 +lag(forecast_sample[[12]], 6)+lag(forecast_sample[[13]], 6)
                 +lag(forecast_sample[[14]], 6)+lag(forecast_sample[[15]], 6)
                 +lag(forecast_sample[[16]], 6)+lag(forecast_sample[[17]], 6)
                 +lag(forecast_sample[[18]], 6))
    C_VAR1_Roll[i-1,] = VAR1_Roll$coef
    forecasts_VAR1_Roll[t-240,i-1] = C_VAR1_Roll[i-1,1] + USYIELDSLW_forecast_lag[[t-240,2]]*C_VAR1_Roll[i-1,2] + 
    USYIELDSLW_forecast_lag[[t-240,3]]*C_VAR1_Roll[i-1,3] + USYIELDSLW_forecast_lag[[t-240,4]]*C_VAR1_Roll[i-1,4] + 
    USYIELDSLW_forecast_lag[[t-240,5]]*C_VAR1_Roll[i-1,5] + USYIELDSLW_forecast_lag[[t-240,6]]*C_VAR1_Roll[i-1,6] + 
    USYIELDSLW_forecast_lag[[t-240,7]]*C_VAR1_Roll[i-1,7] + USYIELDSLW_forecast_lag[[t-240,8]]*C_VAR1_Roll[i-1,8] + 
    USYIELDSLW_forecast_lag[[t-240,9]]*C_VAR1_Roll[i-1,9] + USYIELDSLW_forecast_lag[[t-240,10]]*C_VAR1_Roll[i-1,10] + 
    USYIELDSLW_forecast_lag[[t-240,11]]*C_VAR1_Roll[i-1,11] + USYIELDSLW_forecast_lag[[t-240,12]]*C_VAR1_Roll[i-1,12] + 
    USYIELDSLW_forecast_lag[[t-240,13]]*C_VAR1_Roll[i-1,13] + USYIELDSLW_forecast_lag[[t-240,14]]*C_VAR1_Roll[i-1,14] + 
    USYIELDSLW_forecast_lag[[t-240,15]]*C_VAR1_Roll[i-1,15] + USYIELDSLW_forecast_lag[[t-240,16]]*C_VAR1_Roll[i-1,16] + 
    USYIELDSLW_forecast_lag[[t-240,17]]*C_VAR1_Roll[i-1,17] + USYIELDSLW_forecast_lag[[t-240,18]]*C_VAR1_Roll[i-1,18]
  }
}


# Principal Components ------------------------------------------------------------------
#Normal
rho_1985_2004 = cor(USYIELDSLW_estimation[,2:18])
E_1985_2004 = eigen(rho_1985_2004)$vectors
lambda_1985_2004 = eigen(rho_1985_2004)$values

eigen_vector1 = E_1985_2004[,1]
eigen_vector2 =E_1985_2004[,2]
eigen_vector3 =E_1985_2004[,3]
PC1 = t(eigen_vector1%*%t(as.matrix(USYIELDSLW_8521[,2:18])))
PC2 = t(eigen_vector2%*%t(as.matrix(USYIELDSLW_8521[,2:18])))
PC3 = t(eigen_vector3%*%t(as.matrix(USYIELDSLW_8521[,2:18])))
PC_matrix = matrix(nrow = 444, ncol = 3)
PC_matrix[,1]= PC1
PC_matrix[,2]= PC2
PC_matrix[,3]= PC3

forecasts_PC = matrix(nrow = 444-240, ncol = 3)
C_PC = matrix(ncol = 4, nrow = 3)
for (i in 1:3) {
  #PC = lm(PC_matrix[1:240,i] ~ lag(PC1[1:240], 6)+lag(PC2[1:240], 6)+lag(PC3[1:240], 6))
  #PC = lm(PC_matrix[7:240,i] ~ lag(PC1[1:240], 6)[7:240]+lag(PC2[1:240], 6)[7:240]+lag(PC3[1:240], 6)[7:240])
  PC = lm(PC_matrix[7:240,i] ~ PC1[(7:240)-6]+PC2[(7:240)-6]+PC3[(7:240)-6])
  C_PC[i,] = PC$coef
  forecasts_PC[,i] = C_PC[i,1] + PC1[235:438]*C_PC[i,2]+ PC2[235:438]*C_PC[i,3]+ PC3[235:438]*C_PC[i,4]
}
forecasts_yield_PC = t(E_1985_2004[,1:3]%*%t(forecasts_PC))

#Rolling window
forecasts_PC_Roll = matrix(nrow = 444-240, ncol = 3)
forecasts_yield_PC_Roll = matrix(nrow = 444-240, ncol = 17)
for (t in 241:444){
  rho_Roll = cor(USYIELDSLW_8521[(t-T):(t-1),2:18])
  E_Roll = eigen(rho_Roll)$vectors
  lambda_Roll = eigen(rho_Roll)$values
  
  eigen_vector1 = E_Roll[,1]
  eigen_vector2 = E_Roll[,2]
  eigen_vector3 = E_Roll[,3]
  PC1 = t(eigen_vector1%*%t(as.matrix(USYIELDSLW_8521[(t-T):(t-1),2:18])))
  PC2 = t(eigen_vector2%*%t(as.matrix(USYIELDSLW_8521[(t-T):(t-1),2:18])))
  PC3 = t(eigen_vector3%*%t(as.matrix(USYIELDSLW_8521[(t-T):(t-1),2:18])))
  PC_matrix = matrix(nrow = T, ncol = 3)
  PC_matrix[,1]= PC1
  PC_matrix[,2]= PC2
  PC_matrix[,3]= PC3

  C_PC = matrix(ncol = 4, nrow = 3)
  for (i in 1:3) {
    PC = lm(PC_matrix[,i] ~ lag(PC1, 6)+lag(PC2, 6)+lag(PC3, 6))
    C_PC[i,] = PC$coef
    forecasts_PC_Roll[t-240,i] = C_PC[i,1] + PC1[T-5]*C_PC[i,2]+ PC2[T-5]*C_PC[i,3]+ PC3[T-5]*C_PC[i,4]
  }
  forecasts_yield_PC_Roll[t-240,] = E_Roll[,1:3]%*%forecasts_PC_Roll[t-240,]
}

# MSPE/Bias ---------------------------------------------------------------
#Normal forecasts
MSPE_RW = colMeans((forecasts_RW - USYIELDSLW_forecast[2:18])^2)
MSPE_AR1 = colMeans((forecasts_AR1 - USYIELDSLW_forecast[2:18])^2)
MSPE_VAR1 = colMeans((forecasts_VAR1 - USYIELDSLW_forecast[2:18])^2)
MSPE_PC = colMeans((forecasts_yield_PC - USYIELDSLW_forecast[2:18])^2)
MSPE_dataframe = data.frame(MSPE_RW, MSPE_AR1, MSPE_VAR1, MSPE_PC)

BIAS_RW = colMeans((forecasts_RW - USYIELDSLW_forecast[2:18]))
BIAS_AR1 = colMeans((forecasts_AR1 - USYIELDSLW_forecast[2:18]))
BIAS_VAR1 = colMeans((forecasts_VAR1 - USYIELDSLW_forecast[2:18]))
BIAS_PC = colMeans((forecasts_yield_PC - USYIELDSLW_forecast[2:18]))
BIAS_dataframe = data.frame(BIAS_RW, BIAS_AR1, BIAS_VAR1, BIAS_PC)

BIAS2_RW = colMeans((forecasts_RW - USYIELDSLW_forecast[2:18])/USYIELDSLW_forecast[2:18])
BIAS2_AR1 = colMeans((forecasts_AR1 - USYIELDSLW_forecast[2:18])/USYIELDSLW_forecast[2:18])
BIAS2_VAR1 = colMeans((forecasts_VAR1 - USYIELDSLW_forecast[2:18])/USYIELDSLW_forecast[2:18])
BIAS2_PC = colMeans((forecasts_yield_PC - USYIELDSLW_forecast[2:18])/USYIELDSLW_forecast[2:18])
BIAS2_dataframe = data.frame(BIAS2_RW, BIAS2_AR1, BIAS2_VAR1, BIAS2_PC)

#Rolling forecasts
MSPE_RW_Roll = colMeans((forecasts_RW_Roll - USYIELDSLW_forecast[2:18])^2)
MSPE_AR1_Roll = colMeans((forecasts_AR1_Roll - USYIELDSLW_forecast[2:18])^2)
MSPE_VAR1_Roll = colMeans((forecasts_VAR1_Roll - USYIELDSLW_forecast[2:18])^2)
MSPE_PC_Roll = colMeans((forecasts_yield_PC_Roll - USYIELDSLW_forecast[2:18])^2)
MSPE_dataframe_Roll = data.frame(MSPE_RW_Roll, MSPE_AR1_Roll, MSPE_VAR1_Roll, MSPE_PC_Roll)

BIAS_RW_Roll = colMeans((forecasts_RW_Roll - USYIELDSLW_forecast[2:18]))
BIAS_AR1_Roll = colMeans((forecasts_AR1_Roll - USYIELDSLW_forecast[2:18]))
BIAS_VAR1_Roll = colMeans((forecasts_VAR1_Roll - USYIELDSLW_forecast[2:18]))
BIAS_PC_Roll = colMeans((forecasts_yield_PC_Roll - USYIELDSLW_forecast[2:18]))
BIAS_dataframe_Roll = data.frame(BIAS_RW_Roll, BIAS_AR1_Roll, BIAS_VAR1_Roll, BIAS_PC_Roll)

BIAS2_RW_Roll = colMeans((forecasts_RW_Roll - USYIELDSLW_forecast[2:18])/USYIELDSLW_forecast[2:18])
BIAS2_AR1_Roll = colMeans((forecasts_AR1_Roll - USYIELDSLW_forecast[2:18])/USYIELDSLW_forecast[2:18])
BIAS2_VAR1_Roll = colMeans((forecasts_VAR1_Roll - USYIELDSLW_forecast[2:18])/USYIELDSLW_forecast[2:18])
BIAS2_PC_Roll = colMeans((forecasts_yield_PC_Roll - USYIELDSLW_forecast[2:18])/USYIELDSLW_forecast[2:18])
BIAS2_dataframe_Roll = data.frame(BIAS2_RW_Roll, BIAS2_AR1_Roll, BIAS2_VAR1_Roll, BIAS2_PC_Roll)

# test --------------------------------------------------------------------
test_coef = matrix(ncol = 4, nrow = 17)
test_forecasts = matrix(nrow = 444-240, ncol = 17)

for (i in 2:18) {
  test_coef[i-1,] = lm(USYIELDSLW_estimation[[i]]~PC1[1:240]+PC2[1:240]+PC3[1:240])$coef
  test_forecasts[,i-1] = test_coef[i-1,1] + PC1[241:444]*test_coef[i-1,2]+PC2[241:444]*test_coef[i-1,3]+PC2[241:444]*test_coef[i-1,4]
}
test_MSPE = colMeans((test_forecasts - USYIELDSLW_forecast[2:18])^2)

test2_forecasts = matrix(nrow = 444-240, ncol = 17)
for (i in 2:18) {
  test2_forecasts[,i-1] = PC1[241:444]*E_1985_2004[i-1,1]+PC2[241:444]*E_1985_2004[i-1,2]+PC2[241:444]*E_1985_2004[i-1,3]
}
test2_MSPE = colMeans((test2_forecasts - USYIELDSLW_forecast[2:18])^2)

# Q1 ----------------------------------------------------------------------
dataframe = data.frame(USYIELDSLW_8521[,2:18])
statistics_matrix = matrix(nrow = 17, ncol = 8)
for (i in 1:17){
  statistics_matrix[i,1] = mean(dataframe[,i])
  statistics_matrix[i,2] = var(dataframe[,i])
  statistics_matrix[i,3] = skewness(dataframe[,i])
  statistics_matrix[i,4] = kurtosis(dataframe[,i])
  statistics_matrix[i,5:7] = acf(dataframe[,i], lag.max=3, plot = FALSE)$acf[-1]
  statistics_matrix[i,8] = acf(dataframe[,i], lag.max=12, plot = FALSE)$acf[-1][12]
}
V = cov(dataframe)
rho = cor(dataframe)

# Q2 ----------------------------------------------------------------------
lambda = eigen(rho)$values
E = eigen(rho)$vectors
fraction = c(NA)
for (i in 1:17){
  fraction[i] = lambda[i]/17
}

individual_variance = matrix(nrow = 17, ncol = 17)
for (i in 1:17){
  for (j in 1:17){
    individual_variance[i,j] = E[i,j]^2*lambda[j]
  }
}

# Q3_firstsample ----------------------------------------------------------
dataframe_1985_2008 = data.frame(USYIELDSLW_8521[1:288,2:18])
V_1985_2008 = cov(dataframe_1985_2008)
rho_1985_2008 = cor(dataframe_1985_2008)

lambda_1985_2008 = eigen(rho_1985_2008)$values
E_1985_2008 = eigen(rho_1985_2008)$vectors
fraction_1985_2008 = c(NA)
for (i in 1:17){
  fraction_1985_2008[i] = lambda_1985_2008[i]/17
}

individual_variance_1985_2008 = matrix(nrow = 17, ncol = 17)
for (i in 1:17){
  for (j in 1:17){
    individual_variance_1985_2008[i,j] = E_1985_2008[i,j]^2*lambda_1985_2008[j]
  }
}

# Q3_secondsample ----------------------------------------------------------
dataframe_2009_2021 = data.frame(USYIELDSLW_8521[289:444,2:18])
V_2009_2021 = cov(dataframe_2009_2021)
rho_2009_2021 = cor(dataframe_2009_2021)

lambda_2009_2021 = eigen(rho_2009_2021)$values
E_2009_2021 = eigen(rho_2009_2021)$vectors
fraction_2009_2021 = c(NA)
for (i in 1:17){
  fraction_2009_2021[i] = lambda_2009_2021[i]/17
}

individual_variance_2009_2021 = matrix(nrow = 17, ncol = 17)
for (i in 1:17){
  for (j in 1:17){
    individual_variance_2009_2021[i,j] = E_2009_2021[i,j]^2*lambda_2009_2021[j]
  }
}
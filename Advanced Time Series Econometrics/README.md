# Advanced Time Series Econometrics

## Overview
This folder contains the completed assignment package for Advanced Time Series Econometrics, including data, code, and written material.

## Structure
- `assignment.pdf`: original assignment statement.
- `Code.pdf`: submitted code document.
- `data.csv`, `data.mat`, `data.xlsx`: datasets in CSV, MATLAB, and Excel formats.
- `Code/`: MATLAB implementations, split by question.

### Code/Q1
- `Q1_Markov_Switching.m`: main script for Question 1.
- `Hamilton_filter_EM.m`, `Hamilton_filter_FM.m`, `Hamilton_filter_MS.m`: Hamilton filter variants.
- `Hamilton_smoother_EM.m`: smoothing step.
- `EM_step.m`: expectation-maximization update step.
- `NegativeLogLikelihood_EM.m`, `NegativeLogLikelihood_FM.m`, `NegativeLogLikelihood_MS.m`: objective functions.

### Code/Q2
- `Q2_State_Space.m`: main script for Question 2.
- `KF_2d.m`, `KS_2d.m`: Kalman filter and smoother (2D).
- `KF_AR.m`, `KF_ARMA.m`: AR and ARMA Kalman filtering.
- `EM_step_2d.m`: expectation-maximization step.
- `NegativeLogLikelihood_2d.m`, `NegativeLogLikelihood_AR.m`, `NegativeLogLikelihood_ARMA.m`: objective functions.

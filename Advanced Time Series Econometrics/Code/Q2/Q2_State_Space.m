% 622894-618200-615695-743254

%% Script for State Space models
clear; clc;

%% Load the data
load('data.mat')

% Use only the first 189 observations for estimation
T = 189;
DATE = data{1:T, 1}.';
INDPRO = data{1:T, 2}.';
RPI = data{1:T, 3}.';
PAYEMS = data{1:T, 4}.';

% Store the last 18 observations from the data for forecasting
DATE_f = data{(T+1):end, 1}.';
INDPRO_f = data{(T+1):end, 2}.';
RPI_f = data{(T+1):end, 3}.';
PAYEMS_f = data{(T+1):end, 4}.';

%% De-mean the data
INDPRO = INDPRO - mean(INDPRO);
RPI = RPI - mean(RPI);
PAYEMS = PAYEMS - mean(PAYEMS);

%% Set options for maximumlikelihood
options = optimset('fmincon');
options = optimset(options , 'MaxFunEvals' , 1000);
options = optimset(options , 'MaxIter' ,1000);
options = optimset(options , 'TolFun' , 1e-8);
options = optimset(options , 'TolX' , 11e-8);
options = optimset(options, 'Display', 'off'); % Set this to final to display optimization results

warning('off', 'MATLAB:colon:operandsNotRealScalar') % Set warning off for colon operator
%% Question a
AR_model = arima(1,0,0);
AR_model.Constant = 0;

% Estimate AR models
AR1_INDPRO = AR_model.estimate(INDPRO.');
AR1_RPI = AR_model.estimate(RPI.');
AR1_PAYEMS = AR_model.estimate(PAYEMS.');

% Estimate AR models pt2
phi_INDPRO = INDPRO(1:end-1).'\INDPRO(2:end).'; % OLS estimation for AR(1) model INDPRO
var_INDPRO = var(INDPRO(2:end).' - INDPRO(1:end-1).' * phi_INDPRO);

phi_RPI = RPI(1:end-1).'\RPI(2:end).'; % OLS estimation for AR(1) model for RPI
var_RPI = var(RPI(2:end).' - RPI(1:end-1).' * phi_RPI);

phi_PAYEMS = PAYEMS(1:end-1).'\PAYEMS(2:end).'; % OLS estimation for AR(1) model PAYEMS
var_PAYEMS = var(PAYEMS(2:end).' - PAYEMS(1:end-1).' * phi_PAYEMS);

disp('AR OLS parameter estimates')
disp(phi_INDPRO)
disp(phi_RPI)
disp(phi_PAYEMS)

disp('AR OLS error variance estimates')
disp(var_INDPRO)
disp(var_RPI)
disp(var_PAYEMS)

%% Question b
% Set multiple starting values for the variance of epsilon. 
% For Q and F we use the calculated variance and phi of the AR(1) model of question a.
R0 = [10; 50; 100; 500; 1000; 2000; 5000; 10000];

% Set bounds for the parameters
lb = [0;  0; -Inf];
ub = [10000;10000; Inf];

% Initialise the (negative) likelihoods to be very postive
Qb_ML_LogL_INDPRO_opt = Inf;
Qb_ML_LogL_RPI_opt = Inf;
Qb_ML_LogL_PAYEMS_opt = Inf;

Qb_ML_parameters_INDPRO_opt = [];
Qb_ML_parameters_RPI_opt = [];
Qb_ML_parameters_PAYEMS_opt = [];

% Run ML for mulitple initialisations of R
for i=1:size(R0)
    [Qb_ML_parameters_INDPRO, Qb_ML_LogL_INDPRO] = fmincon('NegativeLogLikelihood_AR', [var_INDPRO;R0(i);phi_INDPRO],[],[],[],[],lb,ub,[],options,INDPRO);
    [Qb_ML_parameters_RPI, Qb_ML_LogL_RPI] = fmincon('NegativeLogLikelihood_AR', [var_RPI;R0(i);phi_RPI],[],[],[],[],lb,ub,[],options,RPI);
    [Qb_ML_parameters_PAYEMS, Qb_ML_LogL_PAYEMS] = fmincon('NegativeLogLikelihood_AR', [var_PAYEMS;R0(i);phi_PAYEMS],[],[],[],[],lb,ub,[],options,PAYEMS);
    
    % Set optimal parameters if negative likelihood is smaller than the
    % current optimal likelihood (i.e. the likelihood is larger than the
    % current optimallikelihood).
    if Qb_ML_LogL_INDPRO < Qb_ML_LogL_INDPRO_opt
        Qb_ML_parameters_INDPRO_opt = Qb_ML_parameters_INDPRO;
        Qb_ML_LogL_INDPRO_opt = Qb_ML_LogL_INDPRO;
    end
    if Qb_ML_LogL_RPI < Qb_ML_LogL_RPI_opt
        Qb_ML_parameters_RPI_opt = Qb_ML_parameters_RPI;
        Qb_ML_LogL_RPI_opt = Qb_ML_LogL_RPI;
    end
    if Qb_ML_LogL_PAYEMS < Qb_ML_LogL_PAYEMS_opt
        Qb_ML_parameters_PAYEMS_opt = Qb_ML_parameters_PAYEMS;
        Qb_ML_LogL_PAYEMS_opt = Qb_ML_LogL_PAYEMS;
    end
end

clear Qb_ML_LogL_INDPRO Qb_ML_LogL_RPI Qb_ML_LogL_PAYEMS Qb_ML_parameters_INDPRO Qb_ML_parameters_RPI Qb_ML_parameters_PAYEMS

%% Question c
% Set multiple starting values for the variance of epsilon and theta. 
% For sigma_eta^2 and the first element of F we use the calculated variance and phi of the AR(1) model of question a.
R0 = [1; 5; 10; 50; 100; 500; 1000];
theta0 = [-10, -1, 0, 1, 10];

% Set bounds for the parameters
lb = [0;  0; -Inf; -Inf];
ub = [10000;10000; Inf; Inf];

% Initialise the (negative) likelihoods to be very postive
Qc_ML_LogL_INDPRO_opt = Inf;
Qc_ML_LogL_RPI_opt = Inf;
Qc_ML_LogL_PAYEMS_opt = Inf;

Qc_ML_parameters_INDPRO_opt = [];
Qc_ML_parameters_RPI_opt = [];
Qc_ML_parameters_PAYEMS_opt = [];

% Run ML for mulitple initialisations of R
for i=1:size(R0)
    for j=1:size(theta0)
        R = R0(i);
        theta = theta0(j);

        starting_values_INDPRO = [var_INDPRO; R; phi_INDPRO; theta];
        starting_values_RPI = [var_RPI; R; phi_RPI; theta];
        starting_values_PAYEMS = [var_PAYEMS; R; phi_PAYEMS; theta];

        [Qc_ML_parameters_INDPRO, Qc_ML_LogL_INDPRO] = fmincon('NegativeLogLikelihood_ARMA', starting_values_INDPRO,[],[],[],[],lb,ub,[],options,INDPRO);
        [Qc_ML_parameters_RPI, Qc_ML_LogL_RPI] = fmincon('NegativeLogLikelihood_ARMA', starting_values_RPI,[],[],[],[],lb,ub,[],options,RPI);
        [Qc_ML_parameters_PAYEMS, Qc_ML_LogL_PAYEMS] = fmincon('NegativeLogLikelihood_ARMA', starting_values_PAYEMS,[],[],[],[],lb,ub,[],options,PAYEMS);
        
        % Set optimal parameters if negative likelihood is smaller than the
        % current optimal likelihood (i.e. the likelihood is larger than the
        % current optimallikelihood).
        if Qc_ML_LogL_INDPRO < Qc_ML_LogL_INDPRO_opt
            Qc_ML_parameters_INDPRO_opt = Qc_ML_parameters_INDPRO;
            Qc_ML_LogL_INDPRO_opt = Qc_ML_LogL_INDPRO;
        end
        if Qc_ML_LogL_RPI < Qc_ML_LogL_RPI_opt
            Qc_ML_parameters_RPI_opt = Qc_ML_parameters_RPI;
            Qc_ML_LogL_RPI_opt = Qc_ML_LogL_RPI;
        end
        if Qc_ML_LogL_PAYEMS < Qc_ML_LogL_PAYEMS_opt
            Qc_ML_parameters_PAYEMS_opt = Qc_ML_parameters_PAYEMS;
            Qc_ML_LogL_PAYEMS_opt = Qc_ML_LogL_PAYEMS;
        end
    end
end

clear Qc_ML_LogL_INDPRO Qc_ML_LogL_RPI Qc_ML_LogL_PAYEMS Qc_ML_parameters_INDPRO Qc_ML_parameters_RPI Qc_ML_parameters_PAYEMS


%% Question d
% Run a bunch of EM steps
format long
y = [INDPRO; RPI; PAYEMS];
delta_y = diff(y,1,2);

% Initial parameter values for EM algorithm
F = 0.85;                % Initial AR(1) coefficient for the common factor
Q = 1.0;          % Initial variance for state noise in AR(1)
H = [1, 1, 1];        % Initial factor loadings (transpose of lambda)
R = 0.2 * cov(delta_y');  % Initial covariance matrix of idiosyncratic errors
f0 = 0;
P0 = 10^6;

for k=1:1000
    % There is no k in this section. This loop just evaluates this section
    % 10000 times.
    [Q, R, H, F, f0, P0]=EM_step_2d( Q, R, H, F, y, f0, P0);
    % Report the output parameters Q and R - and repeat
    if k == 20
        Qd_parameter_vector_20 = [Q;H';F;f0;P0;reshape(R, [9,1])];
        Qd_EM_LogL_20 = NegativeLogLikelihood_2d(Qd_parameter_vector_20,y);
    end
end

Qd_parameter_vector_1000 = [Q;H';F;f0;P0;reshape(R, [9,1])];
Qd_EM_LogL_1000 = NegativeLogLikelihood_2d(Qd_parameter_vector_1000,y);
[xi, ~, ~, ~] = KF_2d( Q, R, F, H, y, f0, P0 );
[smoothedxi, ~, ~, ~] = KS_2d( Q, R, F, H, y, f0, P0 );

%% Plot the data
figure
plot([y',xi', smoothedxi'],'LineWidth',2)
legend({'INDPRO', 'RPI', 'PAYEMS', 'Filtered factor', 'Smoothed factor'})

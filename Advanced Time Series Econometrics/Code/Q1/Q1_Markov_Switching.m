% 622894-618200-615695-743254

%% Script for Markov Switching models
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


%% Question a
% Set starting values
p1 = 0.8;
mu1 = mean(RPI);
mu2 = mean(RPI);
sigma1 = 0.5 * std(RPI);
sigma2 = 1.5 * std(RPI);
starting_values_a = [p1; mu1; mu2; sigma1; sigma2];

% Get a reference point for the Negative Log Likelihood (we should beat this!)
NegativeLogLikelihood_FM(starting_values_a,RPI)

% Optimise using fminunc
clearvars options
options  =  optimset('fminunc'); % This sets the options at their standard values
options  =  optimset(options , 'MaxFunEvals' , 10^6) ; % extra iterations
options  =  optimset(options , 'TolFun'      , 1e-6); % extra precision
options  =  optimset(options , 'TolX'        , 1e-6); % extra precision

[Qa_parameters_ML1,Qa_LogL_ML1] = fminunc('NegativeLogLikelihood_FM',starting_values_a,options,RPI);

% Optimise using fmincon
clearvars options
options  =  optimset('fmincon'); % This sets the options at their standard values
options  =  optimset(options , 'MaxFunEvals' , 10^6) ; % extra iterations
options  =  optimset(options , 'TolFun'      , 1e-6); % extra precision
options  =  optimset(options , 'TolX'        , 1e-6); % extra precision

lb = [0;-100;-100;0;0]; % Lower bound for the parameter vector [p_1,mu_1,mu_2,sigma_1,sigma_2]
ub = [1;100;100;100;100]; % Upper bound

[Qa_parameters_ML2,Qa_LogL_ML2] = fmincon('NegativeLogLikelihood_FM', starting_values_a,[],[],[],[],lb,ub,[],options,RPI);

% Calculate the asked probability of being in state 2 given y_t = 0
first_prob = Qa_parameters_ML2(1) * normpdf(0 , Qa_parameters_ML2(2) , Qa_parameters_ML2(4));
second_prob = (1-Qa_parameters_ML2(1)) * normpdf(0 , Qa_parameters_ML2(3) , Qa_parameters_ML2(5));
Qa_probability = (second_prob)/(first_prob + second_prob);

%% Question b
% Set starting values
p11 = 0.8;
p22 = 0.8;
mu1 = mean(RPI);
mu2 = mean(RPI);
sigma1 = 0.5 * std(RPI);
sigma2 = 1.5 * std(RPI);
starting_values_b = [p11; p22; mu1; mu2; sigma1; sigma2];
initialisation_method = "state 1"; % Should be "state 1", "state 2" or "long-term mean"

% Optimise using fminunc
clearvars options
options  =  optimset('fminunc'); % This sets the options at their standard values
options  =  optimset(options , 'MaxFunEvals' , 10^6) ; % extra iterations
options  =  optimset(options , 'TolFun'      , 1e-6); % extra precision
options  =  optimset(options , 'TolX'        , 1e-6); % extra precision

[Qb_parameters_ML1,Qb_LogL_ML1] = fminunc('NegativeLogLikelihood_MS',starting_values_b,options,initialisation_method,RPI);

% Optimise using fmincon
clearvars options
options  =  optimset('fmincon'); % This sets the options at their standard values
options  =  optimset(options , 'MaxFunEvals' , 10^6) ; % extra iterations
options  =  optimset(options , 'TolFun'      , 1e-6); % extra precision
options  =  optimset(options , 'TolX'        , 1e-6); % extra precision

lb = [0;0;-100;-100;0;0]; % Lower bound for the parameter vector [p_{11},p_{22},mu_1,mu_2,sigma_1,sigma_2]
ub = [1;1;100;100;100;100]; % Upper bound

[Qb_parameters_ML2,Qb_LogL_ML2] = fmincon('NegativeLogLikelihood_MS', starting_values_b,[],[],[],[],lb,ub,[],options,initialisation_method,RPI);

%% Question c
% Get the parameters (and make sure the initialisation method is "state 1").
Y2020_Q1 = 190; % Index of the obersvation we want to forecast for

if ~matches(initialisation_method, "state 1")
    throw(MException('ERROR:initialisation_method', 'Initialisation method hould be "state 1", is currently "%s"', initialisation_method))
end

p11 = Qb_parameters_ML2(1);
p22 = Qb_parameters_ML2(2);
mu = Qb_parameters_ML2(3:4);
sigma = Qb_parameters_ML2(5:6);

% Run the Hamilton filter 
[ Qc_filteredxi , Qc_predictedxi ] = Hamilton_filter_MS(p11,p22,mu,sigma,initialisation_method, [RPI, RPI_f]);

% Retrieve the asked probabilities
Qc_predicted_prob = Qc_predictedxi(2, Y2020_Q1);
Qc_filtered_prob = Qc_filteredxi(2, Y2020_Q1);

%% Question d
format long

% Set starting values
p11 = 0.8;
p22 = 0.8;
mu1 = mean(RPI);
mu2 = mean(RPI);
sigma1 = 0.5 * std(RPI);
sigma2 = 1.5 * std(RPI);
rho1 = 0.5;

xi0_in = [rho1; 1-rho1];

% Run EM algorithm without space augmentation
iteration = 0;
for k=1:1000 % there is no k here, we just repeat this section 100 times
    % Increase counter
    iteration = iteration+1;
    % Run EM step
    [p11,p22,mu1,mu2,sigma1,sigma2,xi0_out]=EM_step(p11,p22,mu1,mu2,sigma1,sigma2,xi0_in,RPI);
    % Set in=out to make sure we update:
    xi0_in = xi0_out;
    % Save the parameters
    parameters_EM(:,iteration) = [p11;p22;mu1;mu2;sigma1;sigma2;xi0_out];
    % Calculate the log-likelihood at these parameters
    LogL_EM(iteration) = - NegativeLogLikelihood_EM([p11;p22;mu1;mu2;sigma1;sigma2],RPI,xi0_out);
end

% Print the parameter values and likelihoods for iteration 10 and 1000
disp("Iteration 10:")
disp(parameters_EM(:, 10))
disp(LogL_EM(10))

disp("Iteration 1000:")
disp(parameters_EM(:, 1000))
disp(LogL_EM(1000))



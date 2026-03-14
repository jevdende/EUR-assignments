% 622894-618200-615695-743254
function [ xi,P,predictedxi,predictedP ] = KF_AR( Q, R, F, y )
% This function runs the Kalman filter for AR(1) plus noise model

    % Extract lenght of the data
    T = size(y,2);
        
    predictedxi = zeros(1,T);
    predictedP = zeros(1,T);
    
    xi = zeros(1,T);
    P = zeros(1,T);
    
    % The first prediction is based on unconditional moments of the AR variable
    predictedxi(1)  = 0; % unconditial mean is 0
    predictedP(1)   = Q / (1 - F^2); % unconditial variance is sigma_eta^2 / (1-phi^2)
    
    % The first updating step
    xi(1)  = predictedxi(1) + predictedP(1) * 1 / ( predictedP(1) + R ) * ( y(1) - predictedxi(1) );
    P(1)   = predictedP(1)  - predictedP(1) * 1 / ( predictedP(1) + R ) * predictedP(1);

    % The Kalman filter
    for t=2:T
    
        % Further predictions are based on previous updates
        predictedxi(t) = F*xi(t-1);
        predictedP(t)  = F*P(t-1)*F.' + Q;
    
        % Update
        xi(t)  = predictedxi(t)  + predictedP(t) * 1 / ( predictedP(t) + R ) * ( y(t) - predictedxi(t) );
        P(t)   = predictedP(t)   - predictedP(t) * 1 / ( predictedP(t) + R ) * predictedP(t);
    end
end
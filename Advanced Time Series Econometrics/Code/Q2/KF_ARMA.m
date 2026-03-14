% 622894-618200-615695-743254
function [ xi,P,predictedxi,predictedP ] = KF_ARMA( Q, R, F, H, y )
% This function runs the Kalman filter for ARMA(1) plus noise model

    % Extract lenght of the data
    T = size(y,2);
    k = size(F,2);
        
    predictedxi = zeros(k,T);
    predictedP = zeros(k,k,T);
    
    xi = zeros(k,T);
    P = zeros(k,k,T);
    
    theta = F(1,2);
    phi = F(1,1);
    sigma_eta2 = Q(1,1);

    unc_variance_mu = (1 + theta^2) / (1 - phi^2) * sigma_eta2;
    unc_variance_eta = sigma_eta2;
    

    % The first prediction is based on unconditional moments of the AR variable
    predictedxi(:,1)  = zeros(k,1); % unconditial mean is 0
    predictedP(:,:,1)   = [unc_variance_mu, 0; 0, unc_variance_eta]; % unconditial variance 

    % The first updating step
    sigma = H.' * predictedP(:,:,1) * H + R;
    error = y(1) - H.' * predictedxi(:,1);
    xi(:,1) = predictedxi(:,1) + predictedP(:,:,1) * H * (sigma \ error);
    P(:,:,1)   = predictedP(:,:,1)  - predictedP(:,:,1) * H * (sigma \ H.' * predictedP(:,:,1));

    % The Kalman filter
    for t=2:T
    
        % Further predictions are based on previous updates
        predictedxi(:,t) = F * xi(:,t-1);
        predictedP(:,:,t)  = F * P(:,:,t-1) * F.' + Q;
    
        % Update
        sigma = H.' * predictedP(:,:,t) * H + R;
        error = y(t) - H.' * predictedxi(:,t);
        xi(:,t) = predictedxi(:,t) + predictedP(:,:,t) * H * (sigma \ error);
        P(:,:,t) = predictedP(:,:,t)  - predictedP(:,:,t) * H * (sigma \ H.' * predictedP(:,:,t));
        
        % Set P to be symmetric
        P(:,:,t) = (P(:,:,t) + P(:,:,t)')/2;
    end
end

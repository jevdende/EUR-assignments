% 622894-618200-615695-743254
function [ xi,P,predictedxi,predictedP ] = KF_2d( Q, R, F, H, y, xi0, P0 )
% This function runs the Kalman filter for the model of question 2d

    % Extract lenght of the data
    T = size(y,2);
    k = size(F,2);
        
    predictedxi = zeros(k,T);
    predictedP = zeros(k,k,T);
    
    xi = zeros(k,T);
    P = zeros(k,k,T);
   
    % The first prediction is based xi and P0
    predictedxi(:,1)  = F * xi0; 
    predictedP(:,:,1)   = F * P0 * F' + Q; 

    % The first updating step
    sigma = H.' * predictedP(:,:,1) * H + R;
    error = y(:,1) - H.' * predictedxi(:,1);
    xi(:,1) = predictedxi(:,1) + predictedP(:,:,1) * H * (sigma \ error);
    P(:,:,1)   = predictedP(:,:,1)  - predictedP(:,:,1) * H * (sigma \ H.' * predictedP(:,:,1));

    % The Kalman filter
    for t=2:T
    
        % Further predictions are based on previous updates
        predictedxi(:,t) = F * xi(:,t-1);
        predictedP(:,:,t)  = F * P(:,:,t-1) * F.' + Q;
    
        % Update
        sigma = H.' * predictedP(:,:,t) * H + R;
        error = y(:,t) - H.' * predictedxi(:,t);
        xi(:,t) = predictedxi(:,t) + predictedP(:,:,t) * H * (sigma \ error);
        P(:,:,t) = predictedP(:,:,t)  - predictedP(:,:,t) * H * (sigma \ H.' * predictedP(:,:,t));
        
        % Set P to be symmetric
        P(:,:,t) = (P(:,:,t) + P(:,:,t)')/2;
    end
end
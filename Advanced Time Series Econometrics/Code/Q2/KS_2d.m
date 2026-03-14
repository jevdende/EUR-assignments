% 622894-618200-615695-743254
function [ smoothedxi,smoothedP,smoothedPcross,xi0_out,P0_out  ] = KS_2d( Q, R, F, H, y, xi0, P0 )
% This function runs the Kalman filter/smoother for the model of question
% 2d.

    % Extract lenght of the data
    T = size(y,2);
    k = size(F,2);
    
    % Run the Kalman filter
    [xi,P,predictedxi,predictedP]=KF_2d( Q, R, F, H, y, xi0, P0 );
    
    smoothedxi = zeros(k,T);
    smoothedP = zeros(k,k,T);
    
    % Initialise the smoother at the end
    smoothedxi(T)   = xi(:,T);
    smoothedP(T)    = P(:,:,T);

    % Run the Kalman smoother 
    for j=1:(T-1)
        t = T-j;
        smoothedxi(:,t) = xi(:,t) + P(:,:,t) * F' * 1/predictedP(:,:,t+1) * ( smoothedxi(:,t+1) - predictedxi(:,t+1) ) ;
        smoothedP(:,:,t)  = P(:,:,t)  - P(:,:,t) * F' * 1/predictedP(:,:,t+1) * ( predictedP(:,:,t+1) - smoothedP(:,:,t+1) ) * 1/predictedP(:,:,t+1) * F * P(:,:,t) ;
    end

    % Calculate the xi0 and P0 separately
    xi0_out = xi0 + P0 * F' * 1/predictedP(:,:,1) * ( smoothedxi(:,1) - predictedxi(:,1) ) ;
    P0_out  = P0  - P0 * F' * 1/predictedP(:,:,1) * ( predictedP(:,:,1) - smoothedP(:,:,1) ) * 1/predictedP(:,:,1) * F * P0 ;
    
    % Run the loop to get the cross terms where smoothedPcross(t)=P_{t,t-1|T}
    smoothedPcross = zeros(k,k,T);
    for t=1:T
        if t==1
            smoothedPcross(:,:,t) = smoothedP(:,:,t) * 1/predictedP(:,:,t) * F * P0;
        else
            smoothedPcross(:,:,t) = smoothedP(:,:,t) * 1/predictedP(:,:,t) * F * P(:,:,t-1);
        end
    end

end


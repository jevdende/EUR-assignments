% 622894-618200-615695-743254
function [output] = NegativeLogLikelihood_ARMA(parameter_vector,y)    
    % Extract the stuff we need from the input arguments
    sigma_eta2 = parameter_vector(1,1);
    R = parameter_vector(2,1);
    phi = parameter_vector(3,1);
    theta = parameter_vector(4,1);

    % Construct the matrices needed for the optimalisation
    Q = sigma_eta2 * ones(2,2);
    F = [phi, theta; 0, 0];
    H = [1; 0];
    
    % Run the Kalman filter
    [~,~,predictedxi,predictedP]=KF_ARMA(Q, R , F, H, y);

    T = length(y);
    LL = zeros(1,T);
    k = size(R,1);

    % Collect a row vector of log likelihood per observation
    for t=1:T
        Sigma   = H.' * predictedP(:,:,t)* H+R;
        mu      = H.' * predictedxi(:,t);
        e       = y(t) - mu;
        LL(t)   = -k/2*log(2*pi) - 0.5 * log(det(Sigma)) - 0.5 * (e' * (Sigma \ e));
    end
    
    % Sum over all observations 
    output = - sum( LL );

end


% 622894-618200-615695-743254
function [output] = NegativeLogLikelihood_2d(parameter_vector,y)    
    % Extract the stuff we need from the input arguments
    sigma_eta2 = parameter_vector(1,1);
    lambda = parameter_vector(2:4,1);
    phi = parameter_vector(5,1);
    f0 = parameter_vector(6,1);
    P0 = parameter_vector(7,1);
    vec_sigma = parameter_vector(8:end,1);

    % Construct the matrices needed for the optimalisation
    Q = sigma_eta2;
    F = phi;
    H = lambda';
    R = reshape(vec_sigma, [3,3]);
    xi0 = f0;

    % Run the Kalman filter
    [~,~,predictedxi,predictedP]=KF_2d(Q, R , F, H, y, xi0, P0);

    T = length(y);
    LL = zeros(1,T);
    k = size(y,1);

    % Collect a row vector of log likelihood per observation
    for t=1:T
        Sigma   = H.' * predictedP(:,:,t)* H+R;
        mu      = H.' * predictedxi(:,t);
        e       = y(:,t) - mu;
        LL(t)   = -k/2*log(2*pi) - 0.5 * log(det(Sigma)) - 0.5 * (e' * (Sigma \ e));
    end
    

    % Sum over all observations 
    output = - sum( LL );

end


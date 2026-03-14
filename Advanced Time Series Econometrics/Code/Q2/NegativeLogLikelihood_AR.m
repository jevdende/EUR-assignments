% 622894-618200-615695-743254
function [output] = NegativeLogLikelihood_AR(parameter_vector,y)

    % Extract the stuff we need from the input arguments
    Q = parameter_vector(1,1);
    R = parameter_vector(2,1);
    F = parameter_vector(3,1); % phi
    
    % Run the Kalman filter
    [~,~,predictedxi,predictedP]=KF_AR(Q, R , F, y);

    T = length(y);
    LL = zeros(1,T);

    % Collect a row vector of log likelihood per observation
    for t=1:T
        Sigma   = predictedP(t)+R;
        mu      = predictedxi(t);
        LL(t)   = log(normpdf(y(t), mu, sqrt(Sigma)));
    end
    
    % Sum over all observations 
    output = - sum( LL );               

end


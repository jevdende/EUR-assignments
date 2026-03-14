% 622894-618200-615695-743254
function [output] = NegativeLogLikelihood_FM(parameter_vector,y)

    % Extract the stuff we need from the input arguments
    p1   = parameter_vector(1);
    mu    = [ parameter_vector(2) ; parameter_vector(3) ];
    sigma = [ parameter_vector(4) ; parameter_vector(5) ];
   
    % Run the Hamilton filter
    [~,predictedxi] = Hamilton_filter_FM(p1,mu,sigma,y);
    
    % Collect a row vector of log likelihood per observation
    LL =  log( predictedxi(1,:) .* normpdf( y , mu(1) , sigma(1) ) + predictedxi(2,:) .* normpdf( y , mu(2) , sigma(2) ) );
    
    % Sum over all observations and put a minus sign in front
    output = - sum( LL(1:end) );               

end
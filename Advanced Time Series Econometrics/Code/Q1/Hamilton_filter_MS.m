% 622894-618200-615695-743254
function [ filteredxi , predictedxi ] = Hamilton_filter_MS(p11,p22,mu,sigma,initialisation_method,y)

    % Extract length of data
    T = size(y,2);
    
    % Build transition matrix from p11 and p22
    P   = [ p11 , 1-p22 ; 1-p11 , p22];
    
    % Initialise the arrays
    predictedxi = nan(2,T);
    likelihood = nan(2,T);
    filteredxi = nan(2,T);

    % Initialise the state variable xi
    if matches(initialisation_method, "state 1")
       predictedxi(:,1) = P * [ 1 ; 0 ]; % Initialise such that we start in state 1 for xhi_0_0
    elseif matches(initialisation_method, "state 2")
       predictedxi(:,1) = P * [ 0 ; 1 ]; % Initialise such that we start in state 2 for xhi_0_0
    elseif matches(initialisation_method, "long-term mean")
       predictedxi(:,1) = P * [ (1-p22) / (2-p11-p22) ; (1-p11)/(2-p11-p22) ]; % Initialise such that we start at the unconditional probabilities for xhi_0_0
    else
       throw(MException('ERROR:initialisation_method', 'Initialisation method "%s" does not exist. Should be one of "state 1", "state 2" or "long-term mean"', initialisation_method))
    end
    
    % Run the Hamilton filter
    for i = 1:T
       likelihood(:,i)   = [ normpdf(y(1,i),mu(1),sigma(1)) ; normpdf(y(1,i),mu(2),sigma(2)) ];
       filteredxi(:,i)   = predictedxi(:,i) .* likelihood(:,i) / ([1,1]*(predictedxi(:,i).*likelihood(:,i)) );
       predictedxi(:,i+1)= P * filteredxi(:,i) ;
    end
    
    % Delete the last prediction, because we want filteredxi and predictedxi to have the same length
    predictedxi = predictedxi(:,1:T);

end 


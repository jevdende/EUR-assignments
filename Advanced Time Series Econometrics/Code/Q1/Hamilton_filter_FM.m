% 622894-618200-615695-743254
function [ filteredxi , predictedxi ] = Hamilton_filter_FM(p1,mu,sigma,y)

    % Extract length of data
    T = size(y,2);
    
    % Build transition matrix from p1
    P   = [ p1 , p1 ; 1-p1 , 1-p1];
    
    % Initialise the arrays
    predictedxi = nan(2,T);
    likelihood = nan(2,T);
    filteredxi = nan(2,T);

    % Initialise the state variable xi
    predictedxi(:,1) = P * [ 1 ; 0 ]; % Initialise such that we start in state 1 for xhi_0_0
    predictedxi(:,1) = P * [ 0 ; 1 ]; % Initialise such that we start in state 2 for xhi_0_0
    predictedxi(:,1) = P * [ p1 ; (1-p1) ]; % Initialise such that we start at the unconditional probabilities for xhi_0_0
    % Note that in this case it does not matter which initialization we choose as they are all the same.
    
    % Run the Hamilton filter
    for i = 1:T
       likelihood(:,i)   = [ normpdf(y(i),mu(1),sigma(1)) ; normpdf(y(i),mu(2),sigma(2)) ];
       filteredxi(:,i)   = predictedxi(:,i) .* likelihood(:,i) / ([1,1]*(predictedxi(:,i).*likelihood(:,i)) ); % Updating step
       predictedxi(:,i+1)= P * filteredxi(:,i) ; % Prediction step
    end

    % Delete the last prediction, because we want filteredxi and predictedxi to have the same length
    predictedxi = predictedxi(:,1:T);
end 

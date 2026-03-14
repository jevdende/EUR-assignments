% 622894-618200-615695-743254
function [ filteredxi , predictedxi ] = Hamilton_filter_EM(p11,p22,mu,sigma,xi0_in,y)

    % Extract length of data
    T = size(y,2);
    
    % Build transition matrix from p11 and p22
    P   = [ p11 , 1-p22 ; 1-p11 , p22];
    
    % Initialise by being in state 1
    predictedxi = nan(2,T);
    likelihood = nan(2,T);
    filteredxi = nan(2,T);
    
    predictedxi(:,1) = P * xi0_in;
    
    % Run the Hamilton filter
    
    for i = 1:T
       likelihood(:,i)   = [ normpdf(y(1,i),mu(1),sigma(1)) ; normpdf(y(1,i),mu(2),sigma(2)) ];
       filteredxi(:,i)   = predictedxi(:,i) .* likelihood(:,i) / ([1,1]*(predictedxi(:,i).*likelihood(:,i)) );
       predictedxi(:,i+1)= P * filteredxi(:,i) ;
    end
    
    % Delete the last prediction, because we want filteredxi and predictedxi to have the same length
    predictedxi = predictedxi(:,1:T);

end 


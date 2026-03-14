% 622894-618200-615695-743254
function [ smoothedxi ,xi0_out , Pstar ] = Hamilton_smoother_EM(p11,p22,mu,sigma,xi0_in,y)
  
  % Extract length of data
  T = length(y);
  
  % Build transition matrix from p11 and p22
  P   = [ p11 , 1-p22 ; 1-p11 , p22];
  
  % Run the Hamilton filter
  [ filteredxi , predictedxi ] = Hamilton_filter_EM(p11,p22,mu,sigma,xi0_in,y);
  
  % Initialise the smoother at time T
  smoothedxi = nan(size(filteredxi,1),T);
  smoothedxi(:,T) = filteredxi(:,T);
  
  % Run the `Kim smoother' backwards
  for t = T-1:-1:1 
    smoothedxi(:,t) = filteredxi(:,t) .* ( P' * ( smoothedxi(:,t+1) ./ predictedxi(:,t+1) ) );
  end  
  
  % But now we can get a smoothed estimate of xi0
  xi0_out = xi0_in .* ( P' * ( smoothedxi(:,1) ./ predictedxi(:,1) ) );
  
  %Get the cross terms
  Pstar = nan(2,2,T);
  Pstar(:,:,1) = P.* (smoothedxi(:,1) * xi0_in') ./ ( predictedxi(:,1) * [1,1]);
  for t = 2:T
    Pstar(:,:,t) = P.* (smoothedxi(:,t) * filteredxi(:,t-1)') ./ ( predictedxi(:,t) * [1,1]) ;
  end
  
end


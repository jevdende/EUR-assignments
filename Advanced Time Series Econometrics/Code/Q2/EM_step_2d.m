% 622894-618200-615695-743254
function [ Q_out,R_out,H_out,F_out,xi0_out,P0_out ] = EM_step_2d( Q_in, R_in, H, F, y, xi0, P0  )

% When running EM, we are really looking for a fixed point, such that "output = input" holds.
% If this holds, then we are done.... but generally it doesn't, which is why
% we iterate. In theory we should iterate an infinite number of times to
% get convergence. 
% However, in practice, we use some convergence criterion, which says that we stop
% when the ouput and input differ by 'only a little bit'. 
% For example, we could stop when the input and output are the same up to M decimal places, 
% for some pre-specified precision level M.

%% Extract length of the data
T = size(y,2);

%% E-step: Run the Kalman smoother

[smoothedxi,smoothedP,smoothedPcross,xi0_out,P0_out] = KS_2d( Q_in , R_in, F, H, y, xi0, P0 ) ;

% The Kalman smoother has more outputs than usual. It outputs the cross
% covariance smoothedPcross, as well as xi0_out and P0_out. 

%% Optimise over Q
Q_estimate = zeros(1,1,T);
for t=1:T
    if t==1
        Q_estimate(:,:,t) = smoothedxi(:,t) * smoothedxi(:,t)' + smoothedP(:,:,t) - F *  ( xi0_out          * smoothedxi(:,t)'  + smoothedPcross(:,:,t)' ) - ( smoothedxi(:,t) * xi0_out'        + smoothedPcross(:,:,t) ) * F' +  F*( xi0_out * xi0_out'                 + P0_out         )*F' ;
    else
        Q_estimate(:,:,t) = smoothedxi(:,t) * smoothedxi(:,t)' + smoothedP(:,:,t) - F * ( smoothedxi(:,t-1)  * smoothedxi(:,t)'  + smoothedPcross(:,:,t)' ) - ( smoothedxi(:,t) * smoothedxi(:,t-1)' + smoothedPcross(:,:,t) ) * F' + F* ( smoothedxi(:,t-1) * smoothedxi(:,t-1)' + smoothedP(:,:,t-1) ) *F' ;
    end
end

Q_asym = mean(Q_estimate);

% Ensure symmetry
Q_out = (Q_asym+Q_asym')/2;

clear Q_estimate
%% Optimise over F
F_numerator = 0;
F_denominator = 0;
for t=1:T
    if t==1
        F_numerator = F_numerator + smoothedxi(:,t)*xi0_out'+smoothedPcross(:,:,t);
    else
        F_numerator = F_numerator + smoothedxi(:,t)*smoothedxi(:,t-1)'+smoothedPcross(:,:,t); 
    end    
end

for t=0:(T-1)
    if t==0
        F_denominator = F_denominator + xi0_out*xi0_out'+P0_out;
    else
        F_denominator = F_denominator + smoothedxi(:,t)*smoothedxi(:,t)'+smoothedP(:,:,t); 
    end
end

F_out = F_numerator/F_denominator;
%% Optimise over R

R_estimate = zeros(3,3,T);
for t=1:T
    R_estimate(:,:,t) =  y(:,t)*y(:,t)' - H' * smoothedxi(:,t) * y(:,t)'  - y(:,t) * smoothedxi(:,t)'*H + H'*( smoothedxi(:,t) * smoothedxi(:,t)' + smoothedP(:,:,t) )*H ;
end

R_asym = mean(R_estimate,3) ;

% Ensure symmetry
R_out = (R_asym+R_asym')/2;

clear R_estimate

%%Close the function
%% Optimise over H
H_numerator = 0;
H_denominator = 0;
for t=1:T
    H_numerator = H_numerator + y(:,t)*smoothedxi(:,t)';
    H_denominator = H_denominator + smoothedxi(:,t)*smoothedxi(:,t)' + smoothedP(:,:,t);
end

H_out = H_numerator'/H_denominator;

%clear H_numerator, H_denominator;
end
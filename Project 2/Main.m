%--------------------------------------------------------------------------
% One-Dimensional Pore Pressure Diffusion and Settlement
%
% Computes pore pressure evolution using an explicit finite-difference
% method, calculates settlement over time, and plots settlement and pore
% pressure profiles at requested times.
%
% Author:
%   Evan M. Stearns
%   University of Minnesota
%
% Version:
%   11 December 2026
%--------------------------------------------------------------------------
% Defs
clear;
close all;

h = 1;
n = 20;
delta_Z = h/n;
alpha = 1/4;
delta_T = alpha * delta_Z^2;
C_v = (alpha * (delta_Z^2)) / (delta_T);

T_requested = [0.1, 0.2, 0.5, 1, 2, 10];

time = 0;
timeIndex = time + 1;

% Pore Presure Matrix int (W)
% W = 1 for 0 <= z <= 1 at time T = 0.
z = (h:-delta_Z:0)';

nRow = size(z,1);
nCol = ceil((max(T_requested)/delta_T) + 1);

W = zeros(nRow, nCol);

porePressure = ones(size(z));
porePressure(1,1) = 0;

W(:,timeIndex) = porePressure;

% Build the finite-difference update matrix
multiMatrix = zeros(size(z,1));
multiMatrix(1,1) = 1;
multiMatrix(end,end-1:end) = alpha * [2, -2];
for i = 2:(size(z,1) - 1)
    multiMatrix(i,i-1:i+1) = alpha * [1, -2, 1];

end
    
% Calc the W matix
for timeIndex = 2:size(W,2)
    % Prior Step
    porePressure = W(:, timeIndex - 1);

    % Calc this St
    porePressure = porePressure + multiMatrix * porePressure;
    W(:, timeIndex) = porePressure;

    time = time + 1;
    timeIndex = timeIndex + 1;
end

U = 1 - trapz((0:delta_Z:h),W);

%Display Function
timeValues = (0:size(W, 2)-1) * delta_T;
requestedIndices = round(T_requested / delta_T) + 1;

figure;
hold on;
plot(timeValues, U, '-');
set(gca,'XScale','log')
set(gca,'YDir','reverse')
xticks([0.001,0.01,0.1,1,10])
xticklabels({[0.001,0.01,0.1,1,10]})
xlim([0.001 10])

xlabel('Time'); ylabel('Settlement');
title('Settlement vs Log Time')
grid on;

figure;
hold on;

plot(W(:, requestedIndices), z, '-');
xlabel('p/p_0'); 
ylabel('z/h');
title('Pore Pressure Profiles at Requested Times');
grid on;


hold off;
%% simulateSingleLink.m
% Simulates and plots average transmissions for different K values

clear; clc; close all;

% Given parameters
K_values = [1, 5, 15, 50, 100];
N = 1000;                          % number of iterations
p_values = 0:0.05:0.9;             % range of failure probabilities

% Pre-allocate
simResults = zeros(length(K_values), length(p_values));
calcResults = zeros(length(K_values), length(p_values));

%% Run simulations
for k = 1:length(K_values)
    K = K_values(k);
    
    for j = 1:length(p_values)
        p = p_values(j);
        
        % Run simulation
        simResults(k,j) = runSingleLinkSim(K,p,N);
        
        % Calculated result using formula
        calcResults(k,j) = K / (1 - p);
    end
    
    % ---- Plot for each K ----
    figure;
    semilogy(p_values, calcResults(k,:), 'LineWidth', 1.8); hold on;
    semilogy(p_values, simResults(k,:), 'o', 'MarkerSize', 6);
    xlabel('Probability of Failure (p)');
    ylabel('Average Number of Transmissions (log scale)');
    title(['Single Link Simulation for K = ', num2str(K)]);
    legend('Calculated', 'Simulated', 'Location', 'northwest');
    grid on;
end

%% ---- Combined Figure ----
figure;
colors = lines(length(K_values));
for k = 1:length(K_values)
    semilogy(p_values, calcResults(k,:), '-', 'Color', colors(k,:), 'LineWidth', 1.8); hold on;
    semilogy(p_values, simResults(k,:), 'o', 'Color', colors(k,:), 'MarkerSize', 5);
end
xlabel('Probability of Failure (p)');
ylabel('Average Number of Transmissions (log scale)');
title('Calculated vs Simulated Results for All K Values');
legendStrings = arrayfun(@(K) sprintf('K=%d', K), K_values, 'UniformOutput', false);
legend(legendStrings, 'Location', 'northwest');
grid on;
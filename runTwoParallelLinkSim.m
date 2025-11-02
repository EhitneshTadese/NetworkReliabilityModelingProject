function runTwoParallelLinkSim()
% runTwoParallelLinkSim()
% Simulates transmission across a two-parallel-link network for multiple K values.
% All links have the same probability p of packet failure.
%
% Each packet is transmitted across both links simultaneously, and is
% successful if at least one link succeeds in transmission.

clc; clear; close all;

K_values = [1, 5, 15, 50, 100];
N = 1000;                      % number of simulation runs
p_values = 0:0.05:0.9;         % failure probabilities

simResults = zeros(length(K_values), length(p_values));

fprintf('Running Two-Parallel-Link Network Simulation...\n');

for k = 1:length(K_values)
    K = K_values(k);
    fprintf('  Simulating for K = %d\n', K);

    for j = 1:length(p_values)
        p = p_values(j);
        simResults(k, j) = simulateTwoParallelLink(K, p, N);
    end

    % Plot for each K
    figure;
    semilogy(p_values, simResults(k, :), 'o', 'MarkerSize', 6, ...
        'DisplayName', sprintf('Simulated (K=%d)', K));
    xlabel('Probability of Failure (p)');
    ylabel('Average Number of Transmissions (log scale)');
    title(sprintf('Two-Parallel-Link Network Simulation (K = %d)', K));
    legend('show', 'Location', 'northwest');
    grid on;
end

% Combined plot
figure;
colors = lines(length(K_values));
for k = 1:length(K_values)
    semilogy(p_values, simResults(k, :), 'o-', 'Color', colors(k, :), ...
        'MarkerSize', 5, 'DisplayName', sprintf('K = %d', K_values(k)));
    hold on;
end
xlabel('Probability of Failure (p)');
ylabel('Average Number of Transmissions (log scale)');
title('Two-Parallel-Link Network Simulation (All K Values)');
legend('show', 'Location', 'northwest');
grid on;

fprintf('Simulation complete.\n');
end

% ------------------------------------------------------------------------
% Local helper function
% ------------------------------------------------------------------------
function result = simulateTwoParallelLink(K, p, N)
% Simulate average number of transmissions required to send K packets
% across a two-parallel-link network, each with failure probability p.

    simResults = zeros(1, N);

    for i = 1:N
        txCount = 0;
        pktSuccess = 0;

        while pktSuccess < K
            % Each transmission sends across both links simultaneously
            r1 = rand;
            r2 = rand;
            txCount = txCount + 1;

            % A packet succeeds if at least one link succeeds
            while (r1 < (1 - p) && r2 < (1 - p)) == 0
                r1 = rand;
                r2 = rand;
                txCount = txCount + 1;
            end

            pktSuccess = pktSuccess + 1;
        end

        simResults(i) = txCount;
    end

    result = mean(simResults);
end
function runTwoSeriesLinkSim()
% Runs the two-series-link network simulation for various K and p values.
% (Self-contained: includes the local function below.)

clc; clear; close all;

K_values = [1, 5, 15, 50, 100];
N = 1000;
p_values = 0:0.05:0.9;

simResults = zeros(length(K_values), length(p_values));
calcResults = zeros(length(K_values), length(p_values));

fprintf('Running Two-Series-Link Network Simulation...\n');

for k = 1:length(K_values)
    K = K_values(k);
    fprintf('  Simulating for K = %d\n', K);

    for j = 1:length(p_values)
        p = p_values(j);
        simResults(k, j) = simulateTwoSeriesLink(K, p, N);
        calcResults(k, j) = K / ((1 - p)^2);
    end

    figure;
    semilogy(p_values, calcResults(k, :), 'LineWidth', 1.8); hold on;
    semilogy(p_values, simResults(k, :), 'o', 'MarkerSize', 6);
    xlabel('Probability of Failure (p)');
    ylabel('Average Number of Transmissions (log scale)');
    title(['Two-Series-Link Network Simulation (K = ', num2str(K), ')']);
    legend('Calculated', 'Simulated', 'Location', 'northwest');
    grid on;
end

figure;
colors = lines(length(K_values));
for k = 1:length(K_values)
    semilogy(p_values, calcResults(k, :), '-', 'Color', colors(k, :), 'LineWidth', 1.8); hold on;
    semilogy(p_values, simResults(k, :), 'o', 'Color', colors(k, :), 'MarkerSize', 5);
end
xlabel('Probability of Failure (p)');
ylabel('Average Number of Transmissions (log scale)');
title('Two-Series-Link Network: Calculated vs Simulated (All K Values)');
legend(arrayfun(@(K) sprintf('K=%d', K), K_values, 'UniformOutput', false), 'Location', 'northwest');
grid on;

fprintf('Simulation complete.\n');
end


% ------------------------------------------------------------------------
% Local helper function
% ------------------------------------------------------------------------
function result = simulateTwoSeriesLink(K, p, N)
    simResults = zeros(1, N);

    for i = 1:N
        txCount = 0;
        pktSuccess = 0;

        while pktSuccess < K
            % Link 1
            r1 = rand;
            txCount = txCount + 1;
            while r1 < p
                r1 = rand;
                txCount = txCount + 1;
            end

            % Link 2
            r2 = rand;
            txCount = txCount + 1;
            while r2 < p
                r2 = rand;
                txCount = txCount + 1;
            end

            pktSuccess = pktSuccess + 1;
        end
        simResults(i) = txCount;
    end

    result = mean(simResults);
end
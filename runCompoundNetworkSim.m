function runCompoundNetworkSim()
% runCompoundNetworkSim()
% Simulates transmission across a compound network:
% A packet must pass two series links, then two parallel links.
%
% Each link has the same failure probability p.

clc; clear; close all;

K_values = [1, 5, 15, 50, 100];
N = 1000;                      % number of simulation runs
p_values = 0:0.05:0.9;         % failure probabilities

simResults = zeros(length(K_values), length(p_values));

fprintf('Running Compound Network Simulation...\n');

for k = 1:length(K_values)
    K = K_values(k);
    fprintf('  Simulating for K = %d\n', K);

    for j = 1:length(p_values)
        p = p_values(j);
        simResults(k, j) = simulateCompoundNetwork(K, p, N);
    end

    % Plot for each K
    figure;
    semilogy(p_values, simResults(k, :), 'o', 'MarkerSize', 6, ...
        'DisplayName', sprintf('Simulated (K=%d)', K));
    xlabel('Probability of Failure (p)');
    ylabel('Average Number of Transmissions (log scale)');
    title(sprintf('Compound Network Simulation (K = %d)', K));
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
title('Compound Network Simulation (All K Values)');
legend('show', 'Location', 'northwest');
grid on;

fprintf('Simulation complete.\n');
end

% ------------------------------------------------------------------------
% Local helper function
% ------------------------------------------------------------------------
function result = simulateCompoundNetwork(K, p, N)
% Simulate average number of transmissions required to send K packets
% through a compound network: two series links followed by two parallel links.

    simResults = zeros(1, N);

    for i = 1:N
        txCount = 0;
        pktSuccess = 0;

        while pktSuccess < K
            success = false;

            % Keep transmitting until a packet passes through the network
            while ~success
                txCount = txCount + 1;

                % --- Series part (both must succeed) ---
                r1 = rand; 
                r2 = rand;
                seriesSuccess = (r1 > p) && (r2 > p);

                if ~seriesSuccess
                    continue; % fail, try again
                end

                % --- Parallel part (at least one succeeds) ---
                r3 = rand;
                r4 = rand;
                parallelSuccess = (r3 > p) || (r4 > p);

                if parallelSuccess
                    success = true; % packet made it through
                end
            end

            pktSuccess = pktSuccess + 1;
        end

        simResults(i) = txCount;
    end

    result = mean(simResults);
end
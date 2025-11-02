function runCustomCompoundNetworkSim()
% runCustomCompoundNetworkSim()
% Simulates a compound network (two series links, then two parallel links)
% where each link can have its own failure probability.
%
% Generates six figures based on the table described in the assignment.

clc; clear; close all;

N = 1000;              % number of simulation runs
K_values = [1, 5, 10]; % per the task requirement
p_range = 0.01:0.01:0.99;  % range for varying one of the probabilities

fprintf('Running Custom Compound Network Simulation...\n');

% ------------------------------------------------------------
% Figure setup table (each defines which link's p varies)
% ------------------------------------------------------------
figConfigs = {
    % Figure, p1, p2, varying p3, p4
    struct(num=1, p1=0.10, p2=0.60, vary='p3', fixed=0.99), 
    struct(num=2, p1=0.60, p2=0.10, vary='p3', fixed=0.99),
    struct(num=3, p1=0.10, p2='var', vary='p2', fixed=0.60), 
    struct(num=4, p1=0.60, p2='var', vary='p2', fixed=0.10), 
    struct(num=5, p1='var', p2=0.10, vary='p1', fixed=0.60), 
    struct(num=6, p1='var', p2=0.60, vary='p1', fixed=0.10)
};

% ------------------------------------------------------------
% Run all figure configurations
% ------------------------------------------------------------
for f = 1:length(figConfigs)
    cfg = figConfigs{f};
    figure; hold on;
    colors = lines(length(K_values));
    fprintf('  Figure %d...\n', cfg.num);

    for k = 1:length(K_values)
        K = K_values(k);
        results = zeros(size(p_range));

        for j = 1:length(p_range)
            % Assign varying probabilities
            p1 = getProb(cfg, 'p1', p_range(j));
            p2 = getProb(cfg, 'p2', p_range(j));
            p3 = getProb(cfg, 'p3', p_range(j));
            p4 = getProb(cfg, 'p4', p_range(j));

            results(j) = simulateCustomCompoundNetwork(K, p1, p2, p3, p4, N);
        end

        semilogy(p_range, results, 'o-', 'Color', colors(k,:), ...
            'MarkerSize', 5, 'DisplayName', sprintf('K = %d', K));
    end

    xlabel(sprintf('Varying Probability (%s)', cfg.vary));
    ylabel('Average Number of Transmissions (log scale)');
    title(sprintf('Custom Compound Network (Figure %d)', cfg.num));
    legend('show', 'Location', 'northwest');
    grid on;
end

fprintf('All simulations complete.\n');
end

% ------------------------------------------------------------------------
% Helper: return correct p-value depending on which varies
% ------------------------------------------------------------------------
function p = getProb(cfg, name, pVar)
    switch name
        case cfg.vary
            p = pVar;
        case 'p1'
            if ischar(cfg.p1) && strcmp(cfg.p1, 'var')
                p = pVar;
            else
                p = cfg.p1;
            end
        case 'p2'
            if ischar(cfg.p2) && strcmp(cfg.p2, 'var')
                p = pVar;
            else
                p = cfg.p2;
            end
        case 'p3'
            if ischar(cfg.p3) && strcmp(cfg.p3, 'var')
                p = pVar;
            else
                p = cfg.fixed; % default fixed
            end
        case 'p4'
            p = cfg.fixed;
        otherwise
            p = 0;
    end
end

% ------------------------------------------------------------------------
% Local simulation function for compound network with different p's
% ------------------------------------------------------------------------
function result = simulateCustomCompoundNetwork(K, p1, p2, p3, p4, N)
% Two series links (p1, p2), then two parallel links (p3, p4)

    simResults = zeros(1, N);

    for i = 1:N
        txCount = 0;
        pktSuccess = 0;

        while pktSuccess < K
            success = false;

            while ~success
                txCount = txCount + 1;

                % --- Series part (both must succeed) ---
                r1 = rand;
                r2 = rand;
                if ~(r1 > p1 && r2 > p2)
                    continue; % fail at series stage
                end

                % --- Parallel part (at least one succeeds) ---
                r3 = rand;
                r4 = rand;
                if (r3 > p3) || (r4 > p4)
                    success = true; % packet succeeded
                end
            end

            pktSuccess = pktSuccess + 1;
        end

        simResults(i) = txCount;
    end

    result = mean(simResults);
end
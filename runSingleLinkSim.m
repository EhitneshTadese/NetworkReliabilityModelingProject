%% Function runSingleLinkSim()
% Parameters:
%   K - the number of packets in the application message
%   p - the probability of failure
%   N - the number of simulations to run
%
% Returns:
%   result - the average number of transmissions across all simulations

function result = runSingleLinkSim(K, p, N)

    simResults = ones(1, N); % store result of each simulation

    for i = 1:N
        txAttemptCount = 0;    % total number of transmissions
        pktSuccessCount = 0;   % successful packet counter

        while pktSuccessCount < K
            r = rand;                      % generate random number
            txAttemptCount = txAttemptCount + 1; % first attempt

            % keep trying until successful (r > p)
            while r < p
                r = rand;
                txAttemptCount = txAttemptCount + 1;
            end

            % packet successfully transmitted
            pktSuccessCount = pktSuccessCount + 1;
        end

        simResults(i) = txAttemptCount; % record total attempts
    end

    % return average over N simulations
    result = mean(simResults);
end
function points = Points(roll)
    if sum(roll)>0
        for i = 1:max(roll)
            multiplicityOf(i) = length(find(roll(:)==i));
        end
        if multiplicityOf(1) == 1
            points = 0;
            return
        elseif multiplicityOf(1) > 1
            roll(roll==1) = [];
            points = 5^multiplicityOf(1) + Points(roll);
        elseif max(multiplicityOf(:))>1
            x = find(multiplicityOf(:) == max(multiplicityOf(:)));
            roll(roll == x(1)) = [];
            points = multiplicityOf(x(1))*x(1)*(2^(multiplicityOf(x(1))-1)) + Points(roll);
        else
            points = sum(roll);
            return
        end
    else
        points = 0;
        return
    end
end
% test values
clc
% t(1) = Points([1,1]); % 25
% t(2) = Points([1,5]); % 0
% t(3) = Points([3,5]); % 8
% t(4) = Points([3,3]); % 12
% t(5) = Points([1,1,1,5,5,20,20,20,8]) %393
% t(6) = Points([3,4,5,5,5,6,6,1,98,2,2,2,2]) %0
% r = Roll();
% p = Points(r);
% g = TakeTurn(0,10)
% [sh,w] = Simulate(3,[10,20,30],100)
function roll = Roll(n,sides,probDist)
    arguments
        %edit default roll parameters
        n = 2
        sides = 6 
        probDist = []
      
    end
    persistent cashedPD cashedSides
    
    if ~isempty(probDist)
        roll = random(probDist, 1, n);
        return
    end

    if isempty(cashedPD) || isempty(cashedSides) || cashedSides ~= sides
        cashedPD = DiceDist(1, sides);
        cashedSides = sides;
    end

    %pd = DiceDist(1,sides);
    roll = random(cashedPD,1,n);
end
function pd = DiceDist(numberOfDice,sides)
    % Takes input of number of dice and number of sides of those dice
    % To add: using different dice, using weighted dice
    probabilities = {};
    for i = 1:numberOfDice
        probabilities{i} = 1/sides * ones(1,sides);
    end
    p_sum = probabilities{1};
    for i = 2 : length(probabilities)
        p_sum = conv(p_sum, probabilities{i});
    end
    sum_vals = (numberOfDice) : (sides * numberOfDice);
    % bar(sum_vals, p_sum)
    % title('Distribution of the Sum of Two Dice')
    % xlabel('Sum')
    % ylabel('Probability')
    pd = makedist('multinomial', 'probabilities', p_sum);
end
function newPotentialGain = TakeTurn(currentPotentialGain,holdAtValue)
    % function that rolls until currentPotentialGain < holdAtValue, or newPotentialGain = 0
    if currentPotentialGain < holdAtValue
        % "rolling again"
        roll = Roll();
        pointsRolled = Points(roll);
        if pointsRolled ~= 0
            gain = currentPotentialGain + pointsRolled;
            tryAgain = TakeTurn(gain,holdAtValue);
            if tryAgain ~= 0
                newPotentialGain = tryAgain;
            else
                newPotentialGain = 0;
                % "failed"
                return
            end
        else
            newPotentialGain = 0;
            % "failed"
            return
        end
    else
        newPotentialGain = currentPotentialGain;
        % "above hold value"
        return
    end
end
function [scoreHistory, winnerID] = Simulate(numPlayers, playerHoldValues, targetScore)
    %simulation, returns a matrix of each player's score at the end of each
    %round, rows represent the round, and columns represent the player.
    currentRound = 1;
    for i = 1:numPlayers
        scoreHistory(currentRound,i) = TakeTurn(0,playerHoldValues(i));
    end
    while ~any(scoreHistory>targetScore)
        currentRound = currentRound+1;
        for i = 1:numPlayers
            scoreHistory(currentRound,i) = scoreHistory(currentRound-1,i) + TakeTurn(0,playerHoldValues(i));
        end
    end
    winnerID = find(max(scoreHistory) == max(max(scoreHistory)));
    if length(winnerID) > 1
        % its a tie
        winnerID = 0;
    end
end

% Parameter sweep (optimized with AI to parallel process bc I'm impatient)
sweepRange = 1:100;
targetScore = 100;
realizationCount = 100;
peaceOfMind = 1;
n = numel(sweepRange);

% Generate parameter combinations
[J,K] = meshgrid(sweepRange(1:end), sweepRange(1:end));

% Preallocate temporary results
results = zeros(numel(J),1);

% Parallelize parameter combinations
parfor c = 1:numel(J)

    j = J(c);
    k = K(c);

    winners = zeros(realizationCount,1);

    for i = 1:realizationCount
        [~,winners(i)] = Simulate(2,[j,k],targetScore);
        

    end

    wins1 = nnz(winners == 1);
    wins2 = nnz(winners == 2);

    if wins2 ~= 0
        results(c) = wins1/wins2;
    else
        results(c) = Inf;
    end

end

% Reconstruct winRatios outside parfor
winRatios = zeros(n,n);

for c = 1:numel(J)
    winRatios(J(c),K(c)) = results(c);
end

% Find maximum
maxRatio = max(winRatios(:));
[x,y] = find(winRatios == maxRatio);

%disp(winRatios)
disp([x,y])



%%% My unoptimized parameter sweep (takes ~16 times longer)
% sweepRange = 1:100;
% targetScore = 100;
% realizationCount = 100;
% winners = zeros(1,realizationCount);
% winRatios = zeros(sweepRange(end)-sweepRange(1),sweepRange(end)-sweepRange(1));
% for k = sweepRange(1:(end-1))
%     for j = sweepRange(1:(end-1))
%         parfor i = 1:realizationCount
%             [~,winners(1,i)] = Simulate(2,[j,k],targetScore);
%         end
%         winRatios(1+j-sweepRange(1),1+k-sweepRange(1)) = nnz(winners(:) == 1)/nnz(winners(:) == 2);
%         j+"j completed"
%     end
%     k+"k completed"
% end
% winRatios
% [x,y]=find(winRatios==max(winRatios))
% find(x==y)
% z=x+y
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
        end
    else
        points = 0;
    end
end
% test values
t(1) = Points([1,1]); % 25
t(2) = Points([1,5]); % 0
t(3) = Points([3,5]); % 8
t(4) = Points([3,3]); % 12
t(5) = Points([1,1,1,5,5,20,20,20,8]) %393
r = Roll(2,20);
p = Points(r);
function roll = Roll(n,sides)
pd = DiceDist(1,sides);
roll = random(pd,1,n);
end
% Takes input of number of dice and number of sides of those dice
% To add: using different dice, using weighted dice
function pd = DiceDist(numberOfDice,sides)
    probabilities = {}
    for i = 1:numberOfDice
        probabilities{i} = 1/sides * ones(1,sides)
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
    pd = makedist('multinomial', 'probabilities', p_sum)
end

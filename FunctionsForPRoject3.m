function points = Points(i,j)
    if (i == 1) & (j == 1)
        points = 25
    elseif (i == 1) | (j == 1)
        points = 0
    elseif i == j
        points = 2*(i+j)
    else
        points = i+j
    end
end
% % test values
% Points(1,1) % 25
% Points(1,5) % 0
% Points(3,5) % 8
% Points(3,3) % 12
pd = DiceDist(100,20)
function roll = Roll(n,sides)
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



bar(sum_vals, p_sum)
title('Distribution of the Sum of Two Dice')
xlabel('Sum')
ylabel('Probability')

pd = makedist('multinomial', 'probabilities', p_sum)

end

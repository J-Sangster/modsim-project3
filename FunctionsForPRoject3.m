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
% test values
Points(1,1) % 25
Points(1,5) % 0
Points(3,5) % 8
Points(3,3) % 12
function roll = Roll(n,sides)
end
function pd = DiceDist(n,sides)
end
pd = makedist("Uniform","lower",1,"upper",6)
conv(pd,pd)
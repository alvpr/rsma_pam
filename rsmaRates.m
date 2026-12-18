function [rates,tBest] = rsmaRates(g,M,snrDb,tGrid,scheme)
%RSMARATES Jensen approximation and power search, Eqs. (7)-(9).
%   One row per channel. Columns are Rsum, min(R10,R20), R11, R22.
%   Use a scalar tGrid for fixed power. SNR is scalar or one value per row.
arguments
    g (:,4) double {mustBeReal,mustBeFinite,mustBeNonnegative}
    M (1,1) double {mustBeInteger,mustBeGreaterThan(M,1)}
    snrDb (:,1) double {mustBeReal,mustBeFinite}
    tGrid (1,:) double {mustBeNonempty,mustBeInRange(tGrid,0,1)}
    scheme (1,1) string {mustBeMember(scheme,["PAM","QAM"])}
end
g = g.*10.^(snrDb/20);
n = size(g,1);
rates = zeros(n,4);
rates(:,1) = -Inf;
tBest = zeros(n,1);
for t = tGrid
    c = g(:,1:2)*sqrt(t);
    p = g(:,3:4)*sqrt((1-t)/2);
    [rc,rp] = streamRates(c(:),p(:),M,scheme);
    common = min(reshape(rc,n,2),[],2);
    parts = [common reshape(rp,n,2)];
    total = sum(parts,2);
    better = total > rates(:,1);
    rates(better,:) = [total(better) parts(better,:)];
    tBest(better) = t;
end
end

function [rc,rp] = streamRates(c,p,M,scheme)
% Factor the original Ixy_approx distance sums along orthogonal axes.
if scheme == "PAM"
    % Multiplication of the common stream by 1i separates the two axes.
    levels = MPAM(M);
    rc = log2(M)-penalty(c.*levels);
    rp = log2(M)-penalty(p.*levels);
else
    assert(mod(sqrt(M),1)==0,'QAM requires a square alphabet size.')
    levels = MPAM(sqrt(M))/sqrt(2);
    [u,v] = ndgrid(levels,levels);
    joint = penalty(c.*u(:).' + p.*v(:).');
    rc = log2(M)-2*(joint-penalty(p.*levels));
    rp = log2(M)-2*(joint-penalty(c.*levels));
end
end

function loss = penalty(x)
% Mean log2 sum of exp(-distance^2/2), unit complex noise variance.
% Keep repeated points in x because they carry distinct stream labels.
loss = zeros(size(x,1),1);
for j = 1:size(x,2)
    loss = loss + log2(sum(exp(-0.5*(x-x(:,j)).^2),2));
end
loss = loss/size(x,2);
end

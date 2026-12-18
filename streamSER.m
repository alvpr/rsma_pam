function ser = streamSER(g,M,snrDb,t,scheme,trials)
%STREAMSER Monte Carlo joint ML detection (Eq. 6) for a fixed channel.
%   Columns are max(SER10,SER20), SER11, SER22. Each row is one SNR.
arguments
    g (1,4) double {mustBeReal,mustBeFinite,mustBePositive}
    M (1,1) double {mustBeInteger,mustBeGreaterThan(M,1)}
    snrDb (:,1) double {mustBeReal,mustBeFinite}
    t (1,1) double {mustBeGreaterThan(t,0),mustBeLessThan(t,1)}
    scheme (1,1) string {mustBeMember(scheme,["PAM","QAM"])}
    trials (1,1) double {mustBeInteger,mustBePositive,mustBeFinite}
end
if scheme == "PAM"
    common = 1i*MPAM(M);
    user = MPAM(M);
else
    assert(mod(sqrt(M),1)==0,'QAM requires a square alphabet size.')
    axisLevels = MPAM(sqrt(M))/sqrt(2);
    user = reshape(axisLevels.'+1i*axisLevels,1,[]);
    common = user;
end
ser = zeros(numel(snrDb),3);
for u = 1:2
    % Each matrix entry carries a common (row) and private (column) label.
    grid = sqrt(t)*g(u)*common.' + sqrt((1-t)/2)*g(u+2)*user;
    % For the paper's Cartesian grids, Euclidean ML separates by axis.
    re = unique(real(grid));
    im = unique(imag(grid));
    assert(numel(re)*numel(im)==M^2,'Expected a complete grid without collisions.')
    edges = @(x) [-Inf; (x(1:end-1)+x(2:end))/2; Inf];
    er = edges(re);
    ei = edges(im);
    slice = @(z) discretize(real(z),er)+numel(re)*(discretize(imag(z),ei)-1);
    labels = zeros(M^2,1);
    labels(slice(grid(:))) = 1:M^2;
    for k=1:numel(snrDb)
        tx = randi(M^2,trials,1);
        noise = (randn(trials,1)+1i*randn(trials,1))/sqrt(2);
        y = grid(tx) + noise*10^(-snrDb(k)/20);
        rx = labels(slice(y));
        [c,p] = ind2sub([M M],tx);
        [chat,phat] = ind2sub([M M],rx);
        ser(k,1) = max(ser(k,1),mean(c~=chat));
        ser(k,u+1) = mean(p~=phat);
    end
end
end

function d = reproduce(folder,seed,componentVariance)
%REPRODUCE Compute all four figures of doi:10.1109/LWC.2025.3528826.
%   d = reproduce() returns results without writing or plotting.
%   d = reproduce("rerun") also exports MAT, PNG and PDF files.
%   Set componentVariance to 1 for the literal Section IV Rayleigh model.
arguments
    folder (1,1) string = ""
    seed (1,1) double {mustBeInteger,mustBeInRange(seed,0,4294967295)} = 2025
    componentVariance (1,1) double {mustBeReal,mustBePositive,mustBeFinite} = 0.5
end
state = rng;
restore = onCleanup(@() rng(state));
rng(seed,'twister')
d.seed = seed;
d.t = 0:0.1:1;
d.schemes = ["QAM","PAM"];
d.trials = 1e5;
d.channels = 1e4;

% Figure 1. Channel norms are 1 and gamma, with rho from Section II.
d.rho = linspace(0.3,0.7,100);
d.gammaDb = linspace(-10,0,100);
d.mapM = [4 16];
d.mapSNR = [20 30];
[rho,db] = meshgrid(d.rho,d.gammaDb);
g = effectiveGains(rho(:),1,10.^(db(:)/20));
for k=1:2
    for j=1:2
        [r,t] = rsmaRates(g,d.mapM(k),d.mapSNR(k),d.t,d.schemes(j));
        d.mapRate(:,:,j,k) = reshape(r(:,1),size(rho));
        d.mapT(:,:,j,k) = reshape(t,size(rho));
    end
    d.delta(:,:,k) = d.mapRate(:,:,2,k)-d.mapRate(:,:,1,k);
end

% Figures 2 and 3. Optimize once at the design SNR, then freeze t.
d.rateDb = (0:40).';
d.serDb = (0:45).';
g2 = effectiveGains(0.5,1,1);
g3 = effectiveGains(0.7,1,10^(-6/20));
for j=1:2
    scheme = d.schemes(j);
    [~,d.rateT(j)] = rsmaRates(g2,16,30,d.t,scheme);
    d.rates(:,:,j) = rsmaRates(g2,16,d.rateDb,d.rateT(j),scheme);
    [best,d.serT(j)] = rsmaRates(g3,16,35,d.t,scheme);
    d.designRate(j) = best(1);
    d.ser(:,:,j) = streamSER(g3,16,d.serDb,d.serT(j),scheme,d.trials);
end

% Figure 4. Same channel pair for both schemes, independent across rows.
% Rayleight_result.m divides each component variance by Nt = 2.
d.componentVariance = componentVariance;
d.fadingDb = [0 -3 -6 -10];
cn = @() (randn(d.channels,2)+1i*randn(d.channels,2))*sqrt(componentVariance/2);
for k=1:numel(d.fadingDb)
    h1 = cn();
    h2 = 10^(d.fadingDb(k)/20)*cn();
    n1 = vecnorm(h1,2,2);
    n2 = vecnorm(h2,2,2);
    rho = 1-abs(sum(conj(h1).*h2,2)./(n1.*n2)).^2;
    g = effectiveGains(rho,n1,n2);
    for j=1:2
        [r,t] = rsmaRates(g,16,30,d.t,d.schemes(j));
        d.fadingRate(:,k,j) = r(:,1);
        d.fadingT(:,k,j) = t;
    end
end
if folder ~= ""
    if ~isfolder(folder), mkdir(folder); end
    save(fullfile(folder,"results.mat"),'-struct','d')
    drawFigures(d,folder)
end
end

function g = effectiveGains(rho,norm1,norm2)
%EFFECTIVEGAINS Phase-aligned magnitudes before power allocation (Eq. 5).
%   g = effectiveGains(0.7,1,10^(-6/20)) gives the Figure 3 channel.
%   Columns are common at users 1 and 2, then private at users 1 and 2.
%   Scalars expand over rows. rho = 1 - abs(h1'*h2)^2/(norm1*norm2)^2.
arguments
    rho (:,1) double {mustBeReal,mustBePositive,mustBeLessThanOrEqual(rho,1)}
    norm1 (:,1) double {mustBeReal,mustBeFinite,mustBePositive}
    norm2 (:,1) double {mustBeReal,mustBeFinite,mustBePositive}
end
% ZF projection and weighting from heff.m and heff_ray.m.
p1 = sqrt(rho).*norm1;
p2 = sqrt(rho).*norm2;
s1 = sqrt(1+p1.^2);
s2 = sqrt(1+p2.^2);
a = norm1./s1;
b = norm2./s2;
% Both weighted channels see sqrt(lambda) along the common beam.
% Write a^2+b^2-2*a*b*sqrt(1-rho) without cancellation near rho = 0.
den = (a-b).^2 + 2*a.*b.*rho./(1+sqrt(1-rho));
gain = a.*b.*sqrt(rho./den);
g = [gain.*s1 gain.*s2 p1+zeros(size(gain)) p2+zeros(size(gain))];
end

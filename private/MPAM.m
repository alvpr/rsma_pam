function X= MPAM(M)
X = -(M-1):2:(M-1);
average_energy = sum(abs(X).^2) / M;
X = X / sqrt(average_energy);
end
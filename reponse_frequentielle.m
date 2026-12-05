function H = reponse_frequentielle(cellules, f, fs)
% REPONSE_FREQUENTIELLE  Réponse complexe H(f) d'une cascade de biquads.
%   H = reponse_frequentielle(cellules, f, fs)
%   Évalue H(z) sur le cercle unité, z = exp(j*2*pi*f/fs) (équivalent de freqz).

zi = exp(-1j * 2 * pi * f(:) / fs);   % z^-1
H = ones(size(zi));
for k = 1:size(cellules, 1)
    b = cellules{k, 1};
    a = cellules{k, 2};
    H = H .* (b(1) + b(2) * zi + b(3) * zi .^ 2) ./ (a(1) + a(2) * zi + a(3) * zi .^ 2);
end
end

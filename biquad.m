function [b, a] = biquad(type, f0, fs, Q)
% BIQUAD  Coefficients d'un filtre numérique du 2e ordre (cellule biquadratique).
%   [b, a] = biquad(type, f0, fs, Q)
%   type : 'passe-bas', 'passe-haut' ou 'coupe-bande'
%   f0   : fréquence de coupure ou fréquence rejetée (Hz)
%   fs   : fréquence d'échantillonnage (Hz)
%   Q    : facteur de qualité (0.7071 = Butterworth du 2e ordre)
%
%   Formules obtenues par transformation bilinéaire du filtre analogique
%   (Audio EQ Cookbook, R. Bristow-Johnson). Aucune toolbox nécessaire.

w0 = 2 * pi * f0 / fs;
alpha = sin(w0) / (2 * Q);
c = cos(w0);

switch type
    case 'passe-bas'
        b = [(1 - c) / 2, 1 - c, (1 - c) / 2];
    case 'passe-haut'
        b = [(1 + c) / 2, -(1 + c), (1 + c) / 2];
    case 'coupe-bande'
        b = [1, -2 * c, 1];
    otherwise
        error('biquad : type inconnu "%s"', type);
end
a = [1 + alpha, -2 * c, 1 - alpha];

% normalisation pour que a(1) = 1
b = b / a(1);
a = a / a(1);
end

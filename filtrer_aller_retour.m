function y = filtrer_aller_retour(cellules, x, n_bord)
% FILTRER_ALLER_RETOUR  Filtrage sans déphasage (équivalent simple de filtfilt).
%   y = filtrer_aller_retour(cellules, x, n_bord)
%   cellules : tableau {b1, a1; b2, a2; ...} de filtres biquadratiques en cascade
%   x        : signal (vecteur colonne)
%   n_bord   : nombre d'échantillons ajoutés à chaque bout par symétrie
%              (limite les effets de bord au début et à la fin)
%
%   Le signal passe dans la cascade de filtres, puis repasse à l'envers :
%   les retards s'annulent, les pics R restent exactement à leur place.
%   Le gain total est |H(f)|^2.

x = x(:);
n_bord = min(n_bord, numel(x) - 1);

% prolongement symétrique impair aux deux bouts
debut = 2 * x(1) - flipud(x(2:n_bord + 1));
fin = 2 * x(end) - flipud(x(end - n_bord:end - 1));
y = [debut; x; fin];

for passage = 1:2
    for k = 1:size(cellules, 1)
        y = filter(cellules{k, 1}, cellules{k, 2}, y);
    end
    y = flipud(y);
end

y = y(n_bord + 1:end - n_bord);
end

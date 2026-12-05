function r_idx = detecter_pics_r(y, fs)
% DETECTER_PICS_R  Détection des pics R d'un ECG filtré (méthode inspirée de Pan-Tompkins).
%   r_idx = detecter_pics_r(y, fs)
%   1. dérivée      : fait ressortir les fronts raides du complexe QRS
%   2. mise au carré : rend tout positif et accentue les grandes pentes
%   3. moyenne glissante sur 120 ms : une "bosse" par battement
%   4. seuil : chaque bosse au-dessus du seuil = un battement candidat
%   5. le pic R est le maximum du signal filtré autour de la bosse
%   6. période réfractaire de 250 ms : deux battements ne peuvent pas être plus proches

y = y(:);
d = [0; diff(y)] * fs;
e = d .^ 2;
L = round(0.12 * fs);
m = filter(ones(L, 1) / L, 1, e);

% seuil à 35 % d'un niveau haut robuste (99e centile, sans toolbox)
ms = sort(m);
seuil = 0.35 * ms(round(0.99 * numel(ms)));

au_dessus = m > seuil;
debuts = find(diff([0; au_dessus]) == 1);
fins = find(diff([au_dessus; 0]) == -1);

r_idx = [];
refractaire = round(0.25 * fs);
for k = 1:numel(debuts)
    % la moyenne glissante est en retard : on cherche le pic un peu avant la bosse
    i1 = max(1, debuts(k) - L);
    i2 = min(numel(y), fins(k));
    [~, p] = max(y(i1:i2));
    p = i1 + p - 1;
    if isempty(r_idx) || p - r_idx(end) > refractaire
        r_idx(end + 1, 1) = p; %#ok<AGROW>
    elseif y(p) > y(r_idx(end))
        r_idx(end) = p;   % garde le plus grand des deux pics trop proches
    end
end
end

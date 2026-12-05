function [x, t, r_idx] = generer_ecg(fs, duree, fc_moy)
% GENERER_ECG  Signal ECG synthétique (en mV), construit battement par battement.
%   [x, t, r_idx] = generer_ecg(fs, duree, fc_moy)
%   fs      : fréquence d'échantillonnage (Hz)
%   duree   : durée du signal (s)
%   fc_moy  : fréquence cardiaque moyenne (battements par minute)
%   x       : signal ECG propre (vecteur colonne)
%   t       : temps (s)
%   r_idx   : indices des vrais pics R (servent à évaluer la détection)
%
%   Chaque battement est la somme de 5 gaussiennes (ondes P, Q, R, S, T).
%   L'intervalle entre deux battements varie légèrement, comme chez un vrai patient.

t = (0:1/fs:duree - 1/fs)';
x = zeros(size(t));

% Ondes :      amplitude (mV)  décalage / pic R (s)  largeur (s)
ondes = [ 0.15   -0.200   0.025 ;   % P
         -0.12   -0.035   0.010 ;   % Q
          1.20    0.000   0.012 ;   % R
         -0.25    0.035   0.012 ;   % S
          0.30    0.280   0.045 ];  % T

rr_moy = 60 / fc_moy;
t_r = [];
tb = 0.4;
while tb < duree - 0.4
    t_r(end + 1) = tb; %#ok<AGROW>
    % variabilité du rythme : lente oscillation + petite part aléatoire
    tb = tb + rr_moy * (1 + 0.06 * sin(2 * pi * 0.1 * tb) + 0.02 * randn);
end

for k = 1:numel(t_r)
    for o = 1:size(ondes, 1)
        centre = t_r(k) + ondes(o, 2);
        x = x + ondes(o, 1) * exp(-((t - centre) .^ 2) / (2 * ondes(o, 3) ^ 2));
    end
end

r_idx = round(t_r(:) * fs) + 1;
end

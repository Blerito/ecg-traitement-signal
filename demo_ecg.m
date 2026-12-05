%% Débruitage d'un ECG et mesure du rythme cardiaque
% ---------------------------------------------------
% 1. Génère un ECG synthétique de 10 s puis le dégrade comme un vrai enregistrement :
%    dérive de la ligne de base (respiration), parasite du secteur 50 Hz, bruit.
% 2. Analyse le spectre (FFT) pour repérer les perturbations.
% 3. Conçoit trois filtres numériques et les applique sans déphasage.
% 4. Détecte les battements (pics R) et calcule la fréquence cardiaque.
% 5. Mesure les performances et enregistre les figures dans le dossier "figures".
%
% Compatible MATLAB et GNU Octave, sans aucune toolbox.
% Auteur : Blerito

clear; close all; clc;
rng(42);                         % résultats reproductibles

dossier = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(dossier, 'dir'), mkdir(dossier); end

%% 1. Signal
fs = 500;                        % Hz
duree = 10;                      % s
[ecg_propre, t, r_vrais] = generer_ecg(fs, duree, 72);
N = numel(t);

derive  = 0.5 * sin(2 * pi * 0.3 * t) + 0.2 * sin(2 * pi * 0.11 * t + 1);  % respiration, mouvements
secteur = 0.3 * sin(2 * pi * 50 * t);                                       % parasite 50 Hz
bruit   = 0.05 * randn(N, 1);                                               % bruit des électrodes
ecg_brut = ecg_propre + derive + secteur + bruit;

%% 2. Spectre (FFT avec fenêtre de Hann)
fen = 0.5 - 0.5 * cos(2 * pi * (0:N - 1)' / (N - 1));
f = (0:N/2)' * fs / N;
spectre = @(x) 20 * log10(abs(fft((x - mean(x)) .* fen)) / (sum(fen) / 2) + 1e-6);
S_brut = spectre(ecg_brut);   S_brut = S_brut(1:N/2 + 1);

%% 3. Filtres
% passe-haut Butterworth d'ordre 4 à 0,7 Hz : supprime la dérive de la ligne de base
[bh1, ah1] = biquad('passe-haut', 0.7, fs, 0.5412);
[bh2, ah2] = biquad('passe-haut', 0.7, fs, 1.3066);
% coupe-bande très étroit à 50 Hz : supprime le parasite du secteur
[bn, an] = biquad('coupe-bande', 50, fs, 30);
% passe-bas Butterworth d'ordre 4 à 40 Hz : supprime le bruit haute fréquence
[bl1, al1] = biquad('passe-bas', 40, fs, 0.5412);
[bl2, al2] = biquad('passe-bas', 40, fs, 1.3066);

cellules = {bh1, ah1; bh2, ah2; bn, an; bl1, al1; bl2, al2};
ecg_filtre = filtrer_aller_retour(cellules, ecg_brut, 2 * fs);

S_filtre = spectre(ecg_filtre);   S_filtre = S_filtre(1:N/2 + 1);

%% 4. Détection des battements et fréquence cardiaque
r_detectes = detecter_pics_r(ecg_filtre, fs);
t_r = t(r_detectes);
fc_instant = 60 ./ diff(t_r);    % battements par minute, entre deux pics R

%% 5. Performances
tolerance = round(0.05 * fs);    % un pic est juste s'il est à moins de 50 ms du vrai
vrais_positifs = 0;
for k = 1:numel(r_vrais)
    if any(abs(r_detectes - r_vrais(k)) <= tolerance)
        vrais_positifs = vrais_positifs + 1;
    end
end
sensibilite = 100 * vrais_positifs / numel(r_vrais);
precision = 100 * vrais_positifs / max(numel(r_detectes), 1);

rsb = @(x) 10 * log10(sum(ecg_propre .^ 2) / sum((x - ecg_propre) .^ 2));
rsb_avant = rsb(ecg_brut);
rsb_apres = rsb(ecg_filtre);

a50 = @(S) S(round(50 * N / fs) + 1);
fprintf('\n===== Résultats =====\n');
fprintf('Battements réels / détectés  : %d / %d\n', numel(r_vrais), numel(r_detectes));
fprintf('Sensibilité                  : %.1f %%\n', sensibilite);
fprintf('Précision                    : %.1f %%\n', precision);
fprintf('Fréquence cardiaque moyenne  : %.1f bpm (min %.0f, max %.0f)\n', ...
        mean(fc_instant), min(fc_instant), max(fc_instant));
fprintf('Rapport signal/bruit         : %.1f dB -> %.1f dB (gain %.1f dB)\n', ...
        rsb_avant, rsb_apres, rsb_apres - rsb_avant);
fprintf('Raie à 50 Hz                 : %.1f dB -> %.1f dB\n', a50(S_brut), a50(S_filtre));

%% 6. Figures
bleu = [0.00 0.45 0.74];  rouge = [0.85 0.20 0.20];  gris = [0.55 0.55 0.55];  vert = [0.10 0.60 0.30];

% Figure 1 : signal avant / après filtrage
fig = figure('Visible', 'off', 'Position', [100 100 1200 800], 'Color', 'w');
subplot(3, 1, 1);
plot(t, ecg_brut, 'Color', gris); grid on; xlim([0 duree]);
title('ECG enregistré : dérive de la ligne de base, parasite 50 Hz et bruit');
ylabel('Tension (mV)');
subplot(3, 1, 2);
plot(t, ecg_filtre, 'Color', bleu, 'LineWidth', 1); hold on; grid on;
plot(t_r, ecg_filtre(r_detectes), 'v', 'Color', rouge, 'MarkerFaceColor', rouge, 'MarkerSize', 6);
xlim([0 duree]);
title(sprintf('ECG filtré et %d battements détectés (sensibilité %.0f %%)', numel(r_detectes), sensibilite));
ylabel('Tension (mV)');
subplot(3, 1, 3);
zoom_t = t >= 2 & t <= 4;
plot(t(zoom_t), ecg_brut(zoom_t), 'Color', [0.8 0.8 0.8]); hold on; grid on;
plot(t(zoom_t), ecg_propre(zoom_t), '--', 'Color', vert, 'LineWidth', 1.5);
plot(t(zoom_t), ecg_filtre(zoom_t), 'Color', bleu, 'LineWidth', 1.5);
ylim([-1 3.4]);
legend('Enregistré', 'Signal réel (référence)', 'Filtré', 'Location', 'north', 'Orientation', 'horizontal');
title('Zoom de 2 à 4 s : les ondes P, QRS et T sont préservées');
xlabel('Temps (s)'); ylabel('Tension (mV)');
print(fig, fullfile(dossier, '1_signal_avant_apres.png'), '-dpng', '-r110');

% Figure 2 : spectres
fig = figure('Visible', 'off', 'Position', [100 100 1200 500], 'Color', 'w');
plot(f, S_brut, 'Color', gris); hold on; grid on;
plot(f, S_filtre, 'Color', bleu, 'LineWidth', 1.2);
xlim([0 100]); ylim([-100 5]);
text(51.5, a50(S_brut), sprintf('parasite 50 Hz : %.0f dB', a50(S_brut)), 'Color', rouge);
legend('Avant filtrage', 'Après filtrage', 'Location', 'northeast');
title('Spectre (FFT) : le parasite 50 Hz, la dérive et le bruit haute fréquence disparaissent');
xlabel('Fréquence (Hz)'); ylabel('Amplitude (dB)');
print(fig, fullfile(dossier, '2_spectre.png'), '-dpng', '-r110');

% Figure 3 : réponse des filtres
fig = figure('Visible', 'off', 'Position', [100 100 1200 500], 'Color', 'w');
fr = logspace(-2, log10(fs / 2), 2000)';
H = reponse_frequentielle(cellules, fr, fs);
semilogx(fr, 20 * log10(abs(H) .^ 2 + 1e-12), 'Color', bleu, 'LineWidth', 1.5); grid on; hold on;
plot([0.7 0.7], [-120 10], '--', 'Color', gris);
plot([40 40], [-120 10], '--', 'Color', gris);
plot([50 50], [-120 10], '--', 'Color', rouge);
xlim([0.01 fs / 2]); ylim([-120 10]);
text(0.75, -100, '0,7 Hz'); text(27, -100, '40 Hz'); text(52, -110, '50 Hz', 'Color', rouge);
title('Gain de la chaîne de filtrage (aller-retour) : passe-haut + coupe-bande + passe-bas');
xlabel('Fréquence (Hz)'); ylabel('Gain (dB)');
print(fig, fullfile(dossier, '3_reponse_filtres.png'), '-dpng', '-r110');

% Figure 4 : fréquence cardiaque
fig = figure('Visible', 'off', 'Position', [100 100 1200 450], 'Color', 'w');
t_milieu = (t_r(1:end - 1) + t_r(2:end)) / 2;
plot(t_milieu, fc_instant, '-o', 'Color', rouge, 'MarkerFaceColor', rouge, 'LineWidth', 1.5);
hold on; grid on;
plot([0 duree], mean(fc_instant) * [1 1], '--', 'Color', gris);
xlim([0 duree]); ylim([50 100]);
title(sprintf('Fréquence cardiaque battement par battement : moyenne %.0f bpm', mean(fc_instant)));
xlabel('Temps (s)'); ylabel('Battements par minute');
print(fig, fullfile(dossier, '4_frequence_cardiaque.png'), '-dpng', '-r110');

fprintf('Figures enregistrées dans : %s\n', dossier);

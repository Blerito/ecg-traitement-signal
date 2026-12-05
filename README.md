# Débruitage d'un ECG et mesure du rythme cardiaque (MATLAB / Octave)

Projet de démonstration en traitement du signal. Le script part d'un électrocardiogramme (ECG) perturbé comme un vrai enregistrement. Il le nettoie avec des filtres numériques, détecte chaque battement et calcule la fréquence cardiaque.

**Compatible MATLAB et GNU Octave, sans aucune toolbox** : les filtres, le filtrage sans déphasage, la réponse en fréquence et la détection des battements sont codés à la main.

![Signal avant et après filtrage](figures/1_signal_avant_apres.png)

## Résultats

| Mesure | Avant | Après |
|---|---|---|
| Parasite du secteur à 50 Hz | -10,5 dB | -100,5 dB |
| Rapport signal/bruit | -6,2 dB | 8,0 dB |
| Battements détectés | | 12 sur 12 (sensibilité et précision 100 %) |
| Fréquence cardiaque moyenne | | 72 bpm (réglée à 72 bpm dans le signal) |

## Étapes

1. **Signal** : ECG synthétique de 10 s à 500 Hz (ondes P, QRS, T, rythme légèrement variable). Ajout d'une dérive de la ligne de base (respiration), d'un parasite du secteur à 50 Hz et de bruit.
2. **Analyse spectrale** : FFT avec fenêtre de Hann pour repérer les perturbations.
3. **Filtrage** (cascade de cellules biquadratiques, transformation bilinéaire) :
   - passe-haut Butterworth d'ordre 4 à 0,7 Hz : supprime la dérive ;
   - coupe-bande étroit à 50 Hz (Q = 30) : supprime le parasite du secteur ;
   - passe-bas Butterworth d'ordre 4 à 40 Hz : supprime le bruit haute fréquence.

   Le filtrage est fait en aller-retour (comme `filtfilt`), donc sans déphasage : les pics restent à leur place.
4. **Détection des battements** : méthode inspirée de Pan-Tompkins (dérivée, mise au carré, moyenne glissante, seuil, période réfractaire de 250 ms).
5. **Évaluation** : comparaison aux vrais battements (tolérance 50 ms), rapport signal/bruit, niveau de la raie à 50 Hz.

| Spectre avant / après | Gain des filtres |
|---|---|
| ![Spectre](figures/2_spectre.png) | ![Filtres](figures/3_reponse_filtres.png) |

![Fréquence cardiaque](figures/4_frequence_cardiaque.png)

## Lancer le projet

Dans MATLAB ou GNU Octave, placez-vous dans le dossier du projet et lancez :

```matlab
demo_ecg
```

Les résultats s'affichent dans la console et les figures sont enregistrées dans `figures/`.

## Fichiers

| Fichier | Rôle |
|---|---|
| `demo_ecg.m` | Script principal |
| `generer_ecg.m` | ECG synthétique battement par battement |
| `biquad.m` | Coefficients d'un filtre du 2e ordre (passe-bas, passe-haut, coupe-bande) |
| `filtrer_aller_retour.m` | Filtrage sans déphasage avec prolongement des bords |
| `reponse_frequentielle.m` | Réponse en fréquence d'une cascade de filtres |
| `detecter_pics_r.m` | Détection des battements (pics R) |

Le signal est synthétique : ce projet est une démonstration technique, pas un outil médical.

---
Réalisé par [Blerito](https://blerito.github.io/portfolio/).

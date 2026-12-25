# Comptage Coinche

Ce projet est une application permettant de compter les points lots de parties de Jass Coinché (jeu joué dans la section de mathématiques à l'EPFL). Elle a été codée sur Godot pendant le Covid et l'IA m'a aidé à la porter sur Github Pages.

**[Ouvrir la feuille de comptage](https://dylan-sam.github.io/comptage-coinche/)**

Pour jouer à quatre, en ligne, dans le navigateur, j'avais aussi codé une application: [ouvrir la Coinche en ligne](https://dylan-sam.github.io/coinche/) ([Github](https://github.com/dylan-sam/coinche)).

Le barème suit les [règles du tournoi](https://coinche.ch/regles_coinche.pdf) publiées sur [coinche.ch](https://coinche.ch/).

Saisissez les équipes et les deux premiers joueurs dans l’ordre de jeu. Après une donne, choisissez l’équipe déclarante et le contrat, puis saisissez les points **non arrondis** d’une équipe. Les boutons **Match**, **Générale** et **Échec** sont des résultats de la donne. **Quatre passes** inscrit une donne nulle et fait tourner l’entame.

Les flèches gauche/droite permettent d''Annuler'/'Rétablir' pour corriger une saisie ou un résultat. 

## Aperçu

![La feuille de marque avec les boutons d’annulation et de rétablissement](docs/comptage.png)

![Le message de validation au-dessus des boutons Retour et Suivant](docs/entame.png)

## Développement et publication

Ouvrir le projet avec Godot 3.6.2. Installer ses modèles d’exportation puis choisir le préréglage **Web** et exporter vers **build/web/index.html**. Pour tester l’export, servir le dossier depuis **localhost** ou HTTPS. Le workflow Pages vérifie le barème et l’historique, exporte le projet, puis déploie la branche **main** lorsque GitHub Actions est sélectionné dans les paramètres Pages.

    godot --path . --script res://tests/verifier_score.gd

Le préréglage Android reste disponible. Pour produire une version signée, renseigner la clé et le mot de passe en local. Ne pas publier les fichiers de signature, les identifiants ni la copie locale du préréglage.

La police Noto Sans du projet porte la mention Copyright 2012 Google Inc. et est distribuée sous [licence Apache 2.0](Police/NotoSans-LICENSE.txt). L’export comprend la [licence de Godot](licenses/godot-license.txt) et ses [mentions de tiers](licenses/godot-copyright.txt).

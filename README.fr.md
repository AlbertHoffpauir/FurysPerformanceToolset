# Fury's Performance Toolset

**Retiré.** Cet addon fait maintenant partie de [Fury's Quality of Life](https://github.com/AlbertHoffpauir/Fury-s-Quality-of-Life) : son vérificateur d'addons fait la même chose. Ce dépôt reste comme archive et ne recevra plus de mises à jour.

[English](README.md) | [Deutsch](README.de.md) | **Français** | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Mention IA :** le code de cet addon a été écrit avec l'aide d'une IA, à partir de mes plans et de mes directives. Je teste chaque version en jeu sur mes propres personnages avant sa sortie, et je la maintiens.

**Découvre en jeu ce qui ralentit ton jeu.**

Enregistre une minute de jeu, ou ta prochaine connexion, et une fenêtre montre le temps pris par chaque addon, les fonctions les plus lentes et la fluidité de chaque seconde. Tout est compté en jeu. Rien de brut n'est sauvegardé : le fichier de sauvegarde reste petit, sans rechargement pour exporter et sans programme hors du jeu.

## Ce qu'il te faut

Il te faut ces bibliothèques gratuites. Dans Minion, cherche chacune et installe-la.

- [LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu.html) (version 43 ou plus récente). Elle crée la page de paramètres.
- [LibFury](https://www.esoui.com/downloads/info5161-LibFury.html) (2026.12.22.02 ou plus récente). Elle contient l'apparence, les fenêtres contextuelles et les fenêtres de paramètres communes à tous les addons Fury.
- [LibAsync](https://www.esoui.com/downloads/info2125-LibAsync.html) (3.1.6 ou plus récente), de votan, Sharlikran et Dack. LibFury en a besoin.

L'addon est fait pour le clavier et la souris. Il n'est ni conçu ni testé pour le mode manette.

## Comment l'utiliser

1. Tape `/fperf` dans le chat et appuie sur Entrée. La fenêtre s'ouvre.
2. Clique sur **Enregistrer** et joue normalement pendant une minute : ouvre les fenêtres que tu utilises, combats, fabrique. Pendant l'enregistrement, le jeu tourne plus lentement. C'est l'enregistreur du jeu, pas cet addon.
3. Quand il s'arrête, il compte un peu à chaque image, puis montre le résultat.

Pour les ralentissements juste après la connexion, clique sur **Enregistrer un rechargement**. Il demande d'abord et recharge l'interface. Un chronomètre mesure le chargement de chaque addon, et l'enregistrement commence dès ton retour dans le monde et dure une minute. Ou active **Paramètres de Performance Toolset > Enregistrer ma prochaine connexion** : il fait la même chose une fois à ta prochaine connexion ou à ton prochain rechargement, puis se désactive tout seul. L'enregistreur reste éteint pendant le chargement lui-même : avec beaucoup d'addons, il le ralentit tant que le serveur peut te déconnecter.

## La fenêtre

- **Addons** : le temps propre de chaque addon, son temps avec les appels au jeu qu'il a faits, sa seconde la plus chargée et sa part de tout le travail. Clique sur un addon pour voir ses fonctions les plus lentes.
- **Fonctions** : les 200 fonctions les plus lentes de l'enregistrement, avec fichier et ligne. Les fonctions du jeu sont listées sous l'addon qui les a appelées.
- **Secondes** : images par seconde, image la plus longue, travail Lua, l'addon et la fonction les plus chargés de chaque seconde. Le graphique du haut montre la même chose ; survole une barre pour voir les addons les plus chargés. Un enregistrement de connexion marque la seconde de ton arrivée.
- **Chargement** (Enregistrer un rechargement seulement) : le temps de chargement de chaque addon, mesuré au chronomètre, et le reste du chargement passé par le jeu jusqu'à ton arrivée dans le monde.
- **Comparer avec** place un enregistrement plus ancien à côté de celui-ci, pour voir ce qu'un changement a donné.
- **Exporter** copie n'importe quelle liste en texte, avec des tabulations entre les colonnes.

Tes 10 derniers enregistrements sont gardés.

## Commandes

- `/fperf` ouvre la fenêtre
- `/fperf record [secondes]` enregistre maintenant (60 secondes sans nombre, jusqu'à 300)
- `/fperf stop` arrête un enregistrement plus tôt
- `/fperf reload` recharge, chronomètre le chargement de chaque addon, puis enregistre la première minute après
- `/fperf start` ouvre « Commencer ici »
- `/fperf settings` ouvre les paramètres

Il y a aussi des touches pour la fenêtre et pour Enregistrer / arrêter dans Commandes.

## Bon à savoir

- Les temps couvrent tout l'enregistrement, et le jeu tourne plus lentement pendant l'enregistrement. Compare les addons entre eux, pas avec ton nombre d'images habituel.
- Les addons chargés avant celui-ci (surtout des bibliothèques) ne sont pas dans la liste Chargement.

## Langues

Anglais, allemand, français, espagnol, russe, japonais et chinois simplifié. Les traductions sont automatiques. Une meilleure formulation est la bienvenue.

## Remerciements

L'idée d'examiner les performances des addons en jeu doit beaucoup à ESO Profiler de sirinsidiator et votan. Cet addon n'utilise aucun de son code. Il lit le profileur de scripts du jeu à sa propre façon.

## Licence

[PolyForm Noncommercial 1.0.0](LICENSE).

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.

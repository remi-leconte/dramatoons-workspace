# 0000. Tenir des fiches de décision d'architecture

- **État** : acceptée
- **Date** : 2026-12-13
- **Tickets** : [dramatoons-workspace#21](https://github.com/remi-leconte/dramatoons-workspace/issues/21)

## Contexte
Les choix d'architecture du projet (livraison, relecture, sessions, accès à la recette…) ont été faits au fil des tickets. Leurs raisons, quand elles sont écrites, sont mêlées au reste dans les tickets et les guides de travail, qui disent comment faire mais rarement pourquoi. Quelques mois plus tard, on ne sait plus pourquoi un choix a été fait ni ce qui avait été écarté, et on risque de refaire un débat déjà tranché ou de défaire un choix sans en voir les raisons.

## Critères du choix
- Retrouver vite le pourquoi d'un choix et les options écartées.
- Garder l'historique : une décision remplacée reste lisible.
- Format connu, sans outil à installer, relu comme le reste de la documentation.
- Public, sans information sensible.

## Options étudiées
- Ne rien changer : les raisons restent dans les tickets et les guides.
- Une section « pourquoi » dans les guides de travail.
- Seulement le dossier d'architecture d'ensemble (ticket [dramatoons-workspace#22](https://github.com/remi-leconte/dramatoons-workspace/issues/22)).
- Des fiches de décision, au format de Michael Nygard (contexte, décision, état, conséquences).
- Des fiches de décision au format MADR.

## Décision
Des fiches de décision au format MADR, en français, dans `docs/decisions/` du workspace, avec la trame et les règles de [README.md](README.md). MADR ajoute au format de Nygard les critères du choix et les avantages et inconvénients de chaque option, c'est-à-dire ce qu'on perd le plus vite.

Le cycle d'un ticket l'impose : la discussion d'un ticket dit s'il fait un choix d'architecture, sa fiche est relue avec le reste de la documentation à la validation, et la relecture IA signale une fiche manquante.

## Conséquences
- Un ticket qui fait un choix d'architecture touche aussi le workspace, et a donc un sous-ticket et une PR de plus.
- Une fiche acceptée ne se réécrit pas : changer d'avis demande une nouvelle fiche.
- Le dossier d'architecture d'ensemble renverra aux fiches au lieu de répéter leurs raisons.
- Les décisions prises avant ce dossier n'ont pas toutes une fiche : elles en reçoivent une au fil des tickets qui les touchent.

## Avantages et inconvénients des options
### Ne rien changer
- Avantage : aucun travail.
- Inconvénient : les raisons restent dispersées, et se perdent quand un guide est réécrit.

### Section « pourquoi » dans les guides
- Avantage : la raison est à côté de la règle.
- Inconvénient : les guides sont chargés à chaque tâche et ont une taille limitée ; une règle réécrite efface l'ancienne raison.

### Seulement le dossier d'architecture
- Avantage : un seul document.
- Inconvénient : il décrit l'état actuel, pas l'historique ni les options écartées.

### Format de Nygard
- Avantage : le plus court, le plus ancien.
- Inconvénient : pas de place prévue pour les options écartées et leurs inconvénients.

### Format MADR
- Avantage : options, critères et avantages et inconvénients prévus ; format répandu et maintenu.
- Inconvénient : fiches un peu plus longues à écrire.

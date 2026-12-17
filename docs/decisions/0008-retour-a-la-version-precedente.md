# 0008. Pouvoir toujours remettre la version précédente

- **État** : acceptée
- **Date** : 2026-12-17
- **Tickets** : [dramatoons-workspace#74](https://github.com/remi-leconte/dramatoons-workspace/issues/74), [dramatoons-workspace#92](https://github.com/remi-leconte/dramatoons-workspace/issues/92), [dramatoons-api#203](https://github.com/remi-leconte/dramatoons-api/issues/203)

## Contexte
Les migrations de la base sont appliquées au démarrage de l'API, et remettre une version précédente ne les défait pas. Une version pouvait supprimer ou transformer des données au moment même où elle apportait la nouveauté : l'ancienne version ne retrouvait plus ses données. Revenir en arrière en production imposait alors de restaurer la sauvegarde d'avant le déploiement, et faisait perdre tout ce que les lecteurs avaient saisi depuis. En recette, il fallait défaire la migration à la main, ou avoir sauvegardé la base avant la fusion.

## Critères du choix
- Un retour arrière ne fait perdre aucune saisie des lecteurs.
- Revenir en arrière est simple et identique en recette et en production, sans manipulation des données.
- Une règle facile à retenir, tenable par un seul développeur.

## Options étudiées
- Rester compatible avec la version précédente, d'une façon décidée pour chaque ticket.
- Rester compatible avec la version précédente, avec un nombre de versions fixé d'avance selon le changement (ajout, suppression, remplacement).
- Sauvegarder avant, restaurer en cas de problème (fonctionnement précédent).
- Défaire les migrations par leur `down()`.

## Décision
Une seule règle : on doit toujours pouvoir remettre la version précédente, sans perdre ce que les lecteurs ont saisi. Le code de la version précédente doit donc fonctionner sur la base de la nouvelle. En production, la version précédente est celle que la nouvelle remplace ; en recette, c'est l'image de la fusion juste avant. La règle vaut pour les deux. C'est le principe du changement en parallèle ([Parallel Change](https://martinfowler.com/bliki/ParallelChange.html), ou [expand and contract](https://www.prisma.io/dataguide/types/relational/expand-and-contract-pattern)) : ajouter le nouveau, puis retirer l'ancien plus tard.

La façon de respecter la règle se décide dans la discussion de chaque ticket qui change des données. La relecture IA bloque une pull request qui ne la respecte pas.

## Conséquences
- Un retour arrière redéploie l'image précédente, sans toucher à la base.
- La sauvegarde faite avant chaque déploiement de l'API en production reste, pour le cas où des données sont abîmées.
- Certains changements de données demandent plusieurs versions, et la base garde un temps des données qui ne servent plus.
- Le retour arrière n'est garanti que vers la version précédente, pas vers celle d'avant : en recette, vers la fusion juste avant, pas vers une fusion plus ancienne.
- Un ticket dont le but est d'effacer ou de corriger des données reste permis s'il l'annonce et si la version précédente fonctionne toujours ensuite ; un retour arrière ne rend pas ces données.

## Avantages et inconvénients des options
### Compatibilité décidée pour chaque ticket
- Avantage : une seule phrase à retenir, et une solution adaptée à chaque cas.
- Inconvénient : demande de se poser la question à chaque ticket ; rien ne la vérifie à part la discussion et la relecture.

### Compatibilité avec un nombre de versions fixé d'avance
- Avantage : la marche à suivre est déjà écrite.
- Inconvénient : règle plus longue et plus difficile à comprendre, pour des cas rares.

### Sauvegarde puis restauration
- Avantage : aucune contrainte sur le développement.
- Inconvénient : perd les saisies faites depuis le déploiement ; demande des manipulations à la main.

### Défaire les migrations
- Avantage : la base retrouve sa structure d'avant.
- Inconvénient : ne rend pas les données supprimées, et peut supprimer celles saisies depuis ; une manipulation de plus, à faire avant de redéployer.

# 0001. Livraison par version, recettée avant la production

- **État** : acceptée
- **Date** : 2026-08-29, première version livrée depuis une branche de release (`release/v2.0.1`) ; la date du choix lui-même n'est pas documentée. Automatisée en novembre 2026.
- **Tickets** : automatisation de la recette ([dramatoons-front#149](https://github.com/remi-leconte/dramatoons-front/issues/149)), de la livraison ([dramatoons-front#158](https://github.com/remi-leconte/dramatoons-front/issues/158), [dramatoons-api#116](https://github.com/remi-leconte/dramatoons-api/issues/116)), production sans redéployer la recette ([dramatoons-front#161](https://github.com/remi-leconte/dramatoons-front/issues/161), [dramatoons-api#119](https://github.com/remi-leconte/dramatoons-api/issues/119))

## Contexte
Le site et l'API sont développés par un seul développeur, avec Claude Code. Une modification doit pouvoir être essayée dans des conditions proches de la production avant d'atteindre les lecteurs, et la production ne doit recevoir que ce qui a été essayé.

## Critères du choix
- La production ne reçoit que ce qui a été recetté, à l'identique.
- Rien n'atteint la production sans l'accord explicite du développeur.
- Retour arrière possible, en recette comme en production.
- Peu de manipulations à la main sur le serveur.

## Options étudiées
- Livraison par version : les tickets d'une version sont fusionnés dans une branche `release/vX.Y.Z`, déployée en recette à chaque fusion ; la version validée est fusionnée dans `main`, puis livrée en production après approbation.
- Mise à jour à la main sur le serveur, qui reconstruit lui-même les images (fonctionnement avant novembre 2026, front #149).
- Livraison redéployant la version en recette avant la production (première version de la livraison automatique, front #158).
- Autres organisations des branches (livraison de chaque PR, branche unique) : non documentée.

## Décision
Livraison par version, automatisée par GitHub Actions dans l'API et le front :
- chaque fusion dans `release/vX.Y.Z` publie une image et la déploie en recette ;
- la fusion de la release dans `main` étiquette en `vX.Y.Z` l'image recettée, sans la reconstruire, puis la déploie en production après l'approbation du développeur ;
- un correctif urgent passe par une release dédiée (`vX.Y.1`…), livrée de la même façon.

Le fonctionnement détaillé est dans le skill `ci-livraison` et le skill `workflow-github`.

## Conséquences
- L'image livrée en production est celle qui a été recettée, octet pour octet.
- Une version regroupe plusieurs tickets : un ticket terminé attend la recette et la livraison de sa version.
- La recette n'affiche qu'une version à la fois ; un correctif urgent y remplace la release en cours le temps de sa recette.
- Après un correctif, `main` doit être reportée dans les releases en cours.
- La version est commune aux dépôts, mais un dépôt sans ticket dans une version garde la sienne.

## Avantages et inconvénients des options
### Livraison par version
- Avantage : production identique à la recette, approbation explicite, retour arrière par image.
- Inconvénient : une branche de plus à tenir à jour ; délai entre la fin d'un ticket et sa mise en production.

### Mise à jour à la main sur le serveur
- Avantage : aucun outillage.
- Inconvénient : image reconstruite sur le serveur, donc pas forcément identique à celle essayée ; manipulations à la main à chaque mise à jour.

### Redéploiement de la recette avant la production
- Avantage : une dernière vérification de la version étiquetée.
- Inconvénient : inutile, la recette tourne déjà sur la même image ; la vérification n'était pas faite (front #161).

### Autres organisations des branches
- Non documentée.

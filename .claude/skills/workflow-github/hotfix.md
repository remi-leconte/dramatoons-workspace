# Hotfix

Correctif urgent de la production. Un hotfix passe par une release dédiée : seule la fusion d'une `release/vX.Y.Z` dans `main` est livrée automatiquement, avec l'image recettée. Version, nom de branche et préfixe des commits : [SKILL.md](SKILL.md) (« Repères », « Branches, commits et PR »). Comme tout ticket, il a son ticket fonctionnel (modèle `anomalie.md`, [ticket-fonctionnel.md](ticket-fonctionnel.md)).
1. Créer depuis `main` la release de la version corrigée (exemple : `release/v2.4.1`), puis `hotfix/#<id>-<description>` depuis cette release, et corriger.
   - Jusqu'à la livraison de la v2.13.0 seulement : la release du hotfix reprend d'abord, par une PR, les changements de `publish.yml` et `livraison.yml` du déploiement par empreinte ([dramatoons-api#268](https://github.com/remi-leconte/dramatoons-api/issues/268), [dramatoons-front#280](https://github.com/remi-leconte/dramatoons-front/issues/280)) : sans eux, le script de déploiement refuse sa recette et sa mise en production (fiche [0023](../../../docs/decisions/0023-production-par-l-empreinte-recettee.md)).
2. La PR du hotfix vise cette release : sa fusion déploie la recette, comme pour un ticket. La recette affiche alors le hotfix, et non plus la release en cours.
3. Une fois validé :
   - fusionner la release du hotfix dans `main` : la livraison pose le tag (exemple : `v2.4.1`) et déploie, comme pour une release ([recette-production.md](recette-production.md)) ;
   - fusionner ensuite `main` dans toutes les branches `release/*` en cours de développement.

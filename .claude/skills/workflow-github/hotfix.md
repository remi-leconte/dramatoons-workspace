# Hotfix

Correctif urgent de la production. Un hotfix passe par une release dédiée : seule la fusion d'une `release/vX.Y.Z` dans `main` est livrée automatiquement, avec l'image recettée. Version, nom de branche et préfixe des commits : [SKILL.md](SKILL.md) (« Repères », « Branches, commits et PR »). Comme tout ticket, il a son ticket fonctionnel (modèle `anomalie.md`, [ticket-fonctionnel.md](ticket-fonctionnel.md)) et suit les mêmes règles de relecture ([relectures.md](relectures.md)), sauf si l'utilisateur demande de ne pas attendre `relecteur-proposition` ou `relecteur`.
1. Créer depuis `main` la release de la version corrigée (exemple : `release/v2.4.1`), puis `hotfix/#<id>-<description>` depuis cette release, et corriger.
2. La PR du hotfix vise cette release : sa fusion déploie la recette, comme pour un ticket. La recette affiche alors le hotfix, et non plus la release en cours.
3. Une fois validé :
   - fusionner la release du hotfix dans `main` : la livraison pose le tag (exemple : `v2.4.1`) et déploie, comme pour une release ([recette-production.md](recette-production.md)) ;
   - fusionner ensuite `main` dans toutes les branches `release/*` en cours de développement.

# Recette et mise en production d'une release

## Recette
1. Le staging est à jour avec `release/vX.Y.Z` dès que le job « Déploiement recette » de la dernière fusion a réussi (API et front) : le job passe alors les tickets fusionnés en `In QA` (étape 5 du cycle d'un ticket).
2. L'utilisateur recette chaque ticket fonctionnel : `Ready to Deploy` si c'est bon, `Rework` sinon ; Claude reporte sur les tickets techniques ([ticket-fonctionnel.md](ticket-fonctionnel.md), « Statuts »).

## Recette échouée : retour arrière du staging
Un retour arrière (rollback) du staging peut être nécessaire : dans GitHub, relancer **seulement** le job « Déploiement recette » (« Re-run this job ») du run « Publication » d'un commit précédent de la release, jamais « Re-run all jobs », qui reconstruirait l'image. Au-delà de 30 jours, GitHub ne relance plus le job : lancer le script de déploiement à la main sur le serveur. Si les commits annulés contiennent une migration de l'API, la défaire d'abord (skill `ci-livraison`, [retour-arriere.md](../ci-livraison/retour-arriere.md)).

Une PR refusée après fusion (`Rework`) se retravaille sur une branche du même nom, recréée depuis la release à jour : la fusion par commit de fusion a gardé les commits, et la PR fusionnée le lien avec le ticket.

## Mise en production
1. Quand la recette est bonne, l'utilisateur dit « je valide la recette ». C'est sa demande explicite de fusionner la release dans `main`. Claude :
   - vérifie que tous les tickets de la version, fonctionnels compris, sont en `Ready to Deploy` (ceux de l'extension, publiée à part, ne comptent pas, ni un ticket fonctionnel qui n'a qu'un ticket de l'extension) ; sinon, il les signale et ne fusionne rien. Un ticket dont aucun code n'est fusionné dans la release (`Backlog`, mis de côté) ne bloque pas : avec l'accord de l'utilisateur, Claude le passe dans la version suivante ;
   - vérifie que la release contient déjà tout `main` (sinon, le signaler : il faut fusionner `main` dans la release et recetter), car la livraison s'arrête si `main` diffère du dernier commit recetté ;
   - ouvre la PR `release/vX.Y.Z` → `main` dans chaque dépôt qui a une release de cette version (API, front, ou les deux), attend ses checks (`gh pr checks --watch`) et la fusionne (« Create a merge commit »). Ne pas poser de tag : la livraison le pose ;
   - suit les runs « Livraison » jusqu'à ce que le job « Déploiement production » attende l'approbation, puis dit à l'utilisateur que tout est prêt pour la mise en production.
2. La fusion lance le workflow `livraison.yml` (skill `ci-livraison`, « Livraison en production ») : tag `vX.Y.Z`, image recettée réétiquetée `vX.Y.Z` sans reconstruction. La recette n'est pas redéployée : elle tourne déjà sur cette image.
3. L'utilisateur approuve dans GitHub le job « Déploiement production », celui de l'API d'abord, puis celui du front. Claude vérifie ensuite que les deux jobs ont réussi (`gh run view`, en lecture seule) et que les jobs ont passé les tickets techniques de la version en `Done` (sinon, il les y passe à la main ; ceux de l'extension attendent sa publication), puis passe en `Done` les tickets fonctionnels de la version dont tous les tickets techniques le sont ([ticket-fonctionnel.md](ticket-fonctionnel.md), « Statuts ») ; pour un critère qui ne se vérifie qu'en production, il demande à l'utilisateur de le vérifier et attend sa confirmation avant ce `Done`, sans retarder la release GitHub. Claude crée ensuite, dans chaque dépôt livré, la release GitHub du tag `vX.Y.Z` (`gh release create vX.Y.Z --verify-tag --latest --title … --notes-file …`) :
   - titre : `vX.Y.Z : <évolutions majeures>`, seulement les plus grosses ;
   - description : un court résumé, puis les tickets de la version de ce dépôt regroupés par thème (droits et visibilité, nouveautés, corrections, qualité et tests, intégration et livraison continues…), chacun avec son numéro, et un lien vers la release de l'autre dépôt s'il est livré dans la même version (sinon, préciser qu'il n'a pas changé et garde sa version) ;
   - aucune donnée sensible : ni infrastructure (serveurs, ports, chemins, clés, sauvegardes), ni détail d'exploitation d'une faille corrigée ; un ticket d'exercice annulé (revert) n'y figure pas.

   Si la version ne doit finalement pas partir en production : l'utilisateur rejette le job « Déploiement production » (sinon le run en attente bloque la livraison suivante), puis le problème se corrige par un hotfix ([hotfix.md](hotfix.md)).
4. Après une mise en production réussie, Claude prépare la version suivante :
   - dans un dépôt où elle n'est pas commencée : ne rien créer ; sa `release/vX.Y.0` est créée par son premier ticket (étape 2 du cycle d'un ticket) : une release créée sans ticket construirait et déploierait en recette une image du code de `main` sous la nouvelle version, qu'aucune PR ne pourrait ensuite livrer ;
   - dans un dépôt où elle est déjà commencée : fusionner `main` dans sa branche `release/*`, par une PR `main` → `release/vX.Y.0` : sa relecture IA passe sans relire, ce code étant déjà relu et livré.

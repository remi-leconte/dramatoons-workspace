# Recette et mise en production d'une release

## Recette
1. Le staging est à jour avec `release/vX.Y.Z` dès que le job « Déploiement recette » de la dernière fusion a réussi dans l'API et le front (étape 5 du cycle d'un ticket).
2. L'utilisateur recette chaque ticket fonctionnel et pose son statut ([ticket-fonctionnel.md](ticket-fonctionnel.md), « Statuts ») ; Claude le reporte sur les tickets techniques.

## Recette échouée : retour arrière du staging
Le staging ne se remet que sur la fusion juste avant. On ne revient en arrière que si le ticket refusé est la dernière fusion de chaque dépôt qu'il touche (API, front), et on y remet alors tous ces dépôts ; sinon, il est repris en `Rework`, sans retour arrière. Comment faire : skill `ci-livraison`, [retour-arriere.md](../ci-livraison/retour-arriere.md).

Une PR refusée après fusion (`Rework`) se retravaille sur une branche du même nom, recréée depuis la release à jour : la fusion par commit de fusion a gardé les commits, et la PR fusionnée le lien avec le ticket. Limite : une ancienne branche dont le nom est hors règle est refusée par le hook `pre-push` ([SKILL.md](SKILL.md), « Branches, commits et PR ») ; elle se recrée alors sous un nom conforme, avec le même numéro de ticket.

## Mise en production
1. Quand la recette est bonne, l'utilisateur dit « je valide la recette ». C'est sa demande explicite de fusionner la release dans `main`. Claude :
   - vérifie que tous les tickets de la version, fonctionnels compris, sont en `Ready to Deploy` (ceux de l'extension, publiée à part, ne comptent pas, ni un ticket fonctionnel qui n'a qu'un ticket de l'extension) ; sinon, il les signale et ne fusionne rien. Un ticket dont aucun code n'est fusionné dans la release (`Backlog`, mis de côté) ne bloque pas : avec l'accord de l'utilisateur, Claude le passe dans la version suivante ;
   - vérifie que la release contient déjà tout `main` (sinon, le signaler : il faut fusionner `main` dans la release et recetter), car la livraison s'arrête si `main` diffère du dernier commit recetté ;
   - ouvre la PR `release/vX.Y.Z` → `main` dans chaque dépôt qui a une release de cette version (API, front, ou les deux), attend ses checks (`gh pr checks --watch`) et la fusionne (« Create a merge commit »). Le check « Failles des dépendances » de l'API (lancé par le dernier `push` sur la release, pas par la PR) n'empêche pas la fusion : s'il est rouge, Claude donne le décompte des failles à l'utilisateur et fusionne quand même, car une faille ne bloque aucune livraison (skill `ci-livraison`, « Failles des dépendances »). Ne pas poser de tag : la livraison le pose ;
   - suit les runs « Livraison » jusqu'à ce que le job « Déploiement production » attende l'approbation, lit le skill `ci-livraison`, « Livraison en production », puis dit à l'utilisateur que tout est prêt pour la mise en production, en lui rappelant l'ordre d'approbation des dépôts que donne ce skill.
2. La fusion lance le workflow `livraison.yml` (ce qu'il fait : même section du skill `ci-livraison`).
3. L'utilisateur approuve dans GitHub le job « Déploiement production » de chaque dépôt livré. Claude vérifie ensuite que les deux jobs ont réussi (`gh run view`, en lecture seule) et que les jobs ont passé les tickets techniques de la version en `Done` (sinon, il les y passe à la main ; ceux de l'extension attendent sa publication), puis il passe lui-même en `Done` les tickets fonctionnels qui remplissent les conditions de [ticket-fonctionnel.md](ticket-fonctionnel.md), « Statuts ». Il demande à l'utilisateur de vérifier les critères qui ne se vérifient qu'en production ; attendre sa réponse ne retarde que ce `Done`, pas la release GitHub. Claude crée ensuite, dans chaque dépôt livré, la release GitHub du tag `vX.Y.Z` (`gh release create vX.Y.Z --verify-tag --latest --title … --notes-file …`) :
   - titre : `vX.Y.Z : <évolutions majeures>`, seulement les plus grosses ;
   - description : un court résumé, puis les tickets de la version de ce dépôt regroupés par thème (droits et visibilité, nouveautés, corrections, qualité et tests, intégration et livraison continues…), chacun avec son numéro, et un lien vers la release de l'autre dépôt s'il est livré dans la même version (sinon, préciser qu'il n'a pas changé et garde sa version) ;
   - aucune donnée sensible : ni infrastructure (serveurs, ports, chemins, clés, sauvegardes), ni détail d'exploitation d'une faille corrigée ; un ticket d'exercice annulé (revert) n'y figure pas.

   Si la version ne doit finalement pas partir en production : l'utilisateur rejette le déploiement en attente (pourquoi : skill `ci-livraison`, « Livraison en production »), puis hotfix ([hotfix.md](hotfix.md)).
4. Après une mise en production réussie, Claude prépare la version suivante :
   - dans un dépôt où elle n'est pas commencée : ne rien créer ; sa `release/vX.Y.0` est créée par son premier ticket (étape 2 du cycle d'un ticket) : une release créée sans ticket construirait et déploierait en recette une image du code de `main` sous la nouvelle version, qu'aucune PR ne pourrait ensuite livrer ;
   - dans un dépôt où elle est déjà commencée : fusionner `main` dans sa branche `release/*`, par une PR `main` → `release/vX.Y.0` : sa relecture IA passe sans relire, ce code étant déjà relu et livré.

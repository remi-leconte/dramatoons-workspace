# Retour arrière

## Recette
- Dans GitHub, ouvrir le run « Publication » d'un commit précédent de la release et relancer **seulement** son job « Déploiement recette » (« Re-run this job ») : l'image déjà publiée, celle qui a été recettée, est redéployée. « Re-run all jobs » reconstruirait l'image et déplacerait `release-vX.Y.Z` : à éviter.
- Au-delà de 30 jours, GitHub ne relance plus le job : lancer à la main sur le serveur le script de déploiement avec le commit voulu.
- **API, migrations** : l'ancienne image ne défait pas les migrations (son entrypoint ignore celles qu'il ne connaît pas). Si les commits annulés contiennent une migration, la défaire d'abord depuis l'image qui tourne encore, seule à contenir son `down()` : `docker compose --env-file .env.local --env-file .env.image exec -u www-data php php bin/console doctrine:migrations:migrate 'DoctrineMigrations\Version<précédente>' --no-interaction`, puis redéployer. La base de recette n'est pas sauvegardée automatiquement : avant de fusionner dans la release une migration irréversible, la sauvegarder à la main (dépôt privé `exploitation/`, « Sauvegardes et restauration ») ; l'annuler impose de restaurer cette sauvegarde.

## Production
- **Revenir à la version précédente** : dans le run « Livraison » de cette version, relancer **seulement** « Déploiement production » (dans les 30 jours, nouvelle approbation), ou lancer à la main sur le serveur le script de déploiement avec son `vX.Y.Z`. Les migrations de l'API ne sont pas défaites : avant une migration irréversible, ou si des données sont abîmées, restaurer la sauvegarde faite juste avant le déploiement.

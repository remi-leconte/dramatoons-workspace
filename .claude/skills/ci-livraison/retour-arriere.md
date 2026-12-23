# Retour arrière

Revenir en arrière consiste à redéployer l'image précédente, en recette comme en production. Les migrations de l'API ne sont pas défaites (l'entrypoint de l'ancienne image ignore celles qu'il ne connaît pas), et il n'y a pas à le faire : la version précédente doit toujours fonctionner sur la base de la nouvelle (fiche [0008](../../../docs/decisions/0008-retour-a-la-version-precedente.md)). Ce n'est garanti que pour la version juste avant : en production, la dernière version livrée avant celle-ci ; en recette, l'image de la fusion juste avant.

**Emails en attente** : une version ou une fusion d'avant l'envoi des emails en arrière-plan (fiche [0016](../../../docs/decisions/0016-envoi-des-emails-en-arriere-plan.md)) ne lit pas leur file, et n'enverrait jamais ceux qui y attendent. Avant d'y revenir, en recette comme en production, attendre que la file des emails à envoyer soit vide, nouveaux essais compris (mesure : dépôt privé `exploitation/`, « Commandes courantes »). Cela prend au plus la durée des nouveaux essais, même pendant une panne du service d'envoi. Les emails gardés de côté ne comptent pas : aucune des deux versions ne les envoie seule. De même, une version ou une fusion d'avant la file des liens (fiche [0021](../../../docs/decisions/0021-file-des-liens-et-limites-des-autres-emails.md)) ne lit pas cette file : avant d'y revenir, attendre que la file des liens soit vide (même mesure) ; elle passe avant les autres emails.
- Limite acceptée, pour une version d'avant l'envoi en arrière-plan : un email mis en file entre cette vérification et le redéploiement ne part pas ; la personne redemande le lien.
- Pour une version d'avant la file des liens : un lien mis dans cette file entre la vérification et le redéploiement n'est pas perdu ; il part une fois la version suivante remise en place, souvent expiré, et la personne le redemande.
- Si le worker de la version en place ne traite plus la file, elle ne se vide pas : revenir quand même ; les emails encore en attente ne partent pas, et les personnes redemandent le lien.

**Tâches planifiées** : une version d'avant la séparation des workers (api#254) les exécute dans son seul `worker`. Le script de déploiement supprime le service `scheduler`, que son fichier compose ne connaît pas : les tâches ne tournent pas deux fois.

## Recette
- Dans GitHub, ouvrir le run « Publication » de la fusion juste avant (pour la première fusion d'une release : la dernière de la release précédente) et relancer **seulement** son job « Déploiement recette » (« Re-run this job ») : l'image déjà publiée, celle qui a été recettée, est redéployée. « Re-run all jobs » reconstruirait l'image et déplacerait `release-vX.Y.Z` : à éviter.
- Au-delà de 30 jours, GitHub ne relance plus le job : lancer à la main sur le serveur le script de déploiement avec le commit voulu.

## Production
- **Revenir à la version précédente**, dans chaque dépôt livré dans cette version (API et front), tous ensemble : dans le run « Livraison » de cette version, relancer **seulement** « Déploiement production » (dans les 30 jours, nouvelle approbation), ou lancer à la main sur le serveur le script de déploiement avec son `vX.Y.Z`.
- **Données abîmées**, et seulement dans ce cas : restaurer la sauvegarde faite juste avant le déploiement (dépôt privé `exploitation/`, « Sauvegardes et restauration »). Ce que les lecteurs ont saisi depuis est perdu.

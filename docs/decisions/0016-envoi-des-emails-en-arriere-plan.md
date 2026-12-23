# 0016. L'envoi des emails en arrière-plan

- **État** : acceptée
- **Date** : 2026-12-21
- **Tickets** : [dramatoons-workspace#83](https://github.com/remi-leconte/dramatoons-workspace/issues/83), [dramatoons-api#226](https://github.com/remi-leconte/dramatoons-api/issues/226), [dramatoons-workspace#143](https://github.com/remi-leconte/dramatoons-workspace/issues/143)

## Contexte
L'API envoyait chaque email (vérification de l'adresse, mot de passe oublié) pendant la requête qui le demandait. Quand le service d'envoi ne répondait pas, la requête échouait après avoir enregistré le changement du compte : la personne voyait une erreur, l'email était perdu, et ce qui devait suivre l'envoi n'était pas fait. Un changement d'email et de mot de passe faits ensemble laissait ainsi les sessions ouvertes et les liens de mot de passe oublié utilisables.

La documentation de Symfony prévoit l'envoi des emails en arrière-plan, par une file d'attente de son composant Messenger ([envoi des emails en arrière-plan](https://symfony.com/doc/current/mailer.html#sending-messages-async)), avec de nouveaux essais en cas d'échec et un endroit où garder les messages qui échouent toujours ([nouveaux essais et messages en échec](https://symfony.com/doc/current/messenger.html#retries-failures)).

## Critères du choix
- Qu'une panne du service d'envoi ne fasse jamais échouer un changement de compte, ni n'empêche la coupure des sessions.
- Qu'un email qui n'a pas pu partir pendant une courte panne parte ensuite sans que personne n'ait rien à refaire.
- Qu'un email ne parte pas avec un lien déjà expiré.
- Outils standard de Symfony, sans nouveau service à faire tourner.

## Options étudiées
- Envoi pendant la requête (fonctionnement d'avant), en plaçant l'envoi après les étapes de sécurité.
- Envoi en arrière-plan, file gardée dans la base de données.
- Envoi en arrière-plan, file gardée dans Redis.

## Décision
Envoi en arrière-plan, file gardée dans la base de données. L'API met l'email dans la file et répond aussitôt ; le worker, qui exécutait déjà les tâches planifiées, l'envoie. Un envoi qui échoue est réessayé, de plus en plus espacé, pendant un temps court qui se termine bien avant l'expiration des liens ; ensuite, l'email est gardé de côté, et la personne redemande le lien. L'administrateur s'en sert pour constater la panne ; il ne renvoie un email que tant que son lien est valable, sinon il le supprime.

La base de données plutôt que Redis : la file est comprise dans ses sauvegardes, et le transport de Symfony pour Redis demande une extension de PHP que l'image de l'API n'a pas.

## Conséquences
- Une panne du service d'envoi ne se voit plus sur le site ; l'email arrive quelques secondes après la demande, ou après la panne.
- Un email qui n'a pas pu partir pendant les nouveaux essais n'est pas renvoyé tout seul : la personne redemande le lien.
- Le worker devient nécessaire à l'envoi des emails : s'il est arrêté, les emails attendent dans la file.
- Limite acceptée : un email en file contient son lien, alors que la base ne garde d'habitude qu'une empreinte du lien de mot de passe oublié. Pendant une panne de l'envoi, un lien encore valable reste donc lisible dans la base, et dans une sauvegarde faite à ce moment, jusqu'à son expiration. Ne pas garder le lien demanderait du code fait maison (chiffrer la file, ou fabriquer le lien au moment de l'envoi), alors que l'envoi en arrière-plan est la pratique standard.
- Un retour arrière vers une version qui ne lit pas la file laisserait les emails en attente sans les envoyer : la file doit être vide avant d'y revenir. Limite acceptée : si le worker en place ne la vide plus, on revient quand même, et les personnes redemandent le lien.
- Limite acceptée : une sauvegarde faite pendant une panne de l'envoi contient les emails en attente ; après sa restauration, ils partent, le plus souvent avec un lien expiré, parfois en double. La personne redemande le lien.
- Les emails ajoutés ensuite passent aussi par la file, sans rien à prévoir de plus.

## Avantages et inconvénients des options
### Envoi pendant la requête
- Avantage : aucun changement de l'installation ; l'email part ou l'erreur se voit tout de suite.
- Inconvénient : la personne voit une erreur alors que son changement est enregistré, et l'email est perdu ; chaque endroit qui envoie un email doit placer l'envoi en dernier.

### Arrière-plan, file dans la base de données
- Avantage : pratique de référence de Symfony ; file comprise dans les sauvegardes ; aucun service de plus.
- Inconvénient : une table de plus, et le worker doit tourner pour que les emails partent.

### Arrière-plan, file dans Redis
- Avantage : file rapide, dans un service déjà présent.
- Inconvénient : demande une extension de PHP absente de l'image ; Redis vide ses données les moins utilisées quand sa mémoire est pleine, ce qui pourrait perdre un email en attente.

## Notes
- **2026-12-23** ([dramatoons-workspace#191](https://github.com/remi-leconte/dramatoons-workspace/issues/191)) : erreur de fait. L'extension Redis de PHP est installée dans l'image de l'API depuis le 2026-08-22, avant cette décision. Le transport de Symfony pour Redis était donc utilisable, et les deux passages qui disent le contraire (section « Décision », et inconvénient de l'option « file dans Redis ») sont faux. La décision ne change pas : la file reste comprise dans les sauvegardes de la base, et Redis peut vider ses données les moins utilisées quand sa mémoire est pleine, ce qui pourrait perdre un email en attente.

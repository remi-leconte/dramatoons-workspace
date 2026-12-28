# 0035. Suivi des erreurs par GlitchTip, installé par le projet

- **État** : acceptée
- **Date** : 2026-12-28
- **Tickets** : [dramatoons-workspace#277](https://github.com/remi-leconte/dramatoons-workspace/issues/277), [dramatoons-workspace#278](https://github.com/remi-leconte/dramatoons-workspace/issues/278), [dramatoons-api#285](https://github.com/remi-leconte/dramatoons-api/issues/285), [dramatoons-front#289](https://github.com/remi-leconte/dramatoons-front/issues/289), [dramatoons-exploitation#46](https://github.com/remi-leconte/dramatoons-exploitation/issues/46)

## Contexte
Les erreurs du serveur étaient notées dans ses journaux ([0031](0031-journaux-dans-le-journal-du-systeme.md)), sans que personne en soit prévenu ni que les erreurs semblables soient regroupées. Une erreur dans le navigateur d'un lecteur ne laissait aucune trace. La surveillance ([0030](0030-surveillance-depuis-l-exterieur.md)) signale une panne, pas une page qui échoue alors que le site répond.

## Critères du choix
- Être prévenu une fois par problème, pas une fois par erreur.
- Couvrir le serveur et le navigateur, avec la version du site et le lecteur touché.
- Garder les données des lecteurs sur le serveur du projet.
- Utiliser les outils prévus par Symfony et Vue, sans code de collecte à entretenir.
- Tenir sur le serveur existant.

## Options étudiées
- GlitchTip, installé par le projet.
- Sentry, hébergé par son éditeur.
- Sentry, installé par le projet.
- Une collecte écrite par le projet, reçue par l'API.
- Les journaux seuls.

## Décision
GlitchTip, installé sur le serveur du projet. C'est un logiciel libre qui reçoit les erreurs des bibliothèques de Sentry, documentées pour Symfony et pour Vue : le site utilise donc des outils courants, et passer plus tard à un autre outil compatible avec ces bibliothèques ne demanderait pas de changer son code, mais de revoir la politique de confidentialité.

Le site n'envoie que les erreurs imprévues et les copies de session repérées. Les refus normaux et les coupures du réseau sont écartés avant l'envoi. Il y joint le numéro du compte et le nom d'utilisateur, pas l'adresse email, l'adresse internet ni ce que le lecteur a saisi. La réception des erreurs est publique, puisque les navigateurs y écrivent, et limitée ; l'interface est réservée aux appareils autorisés, comme la recette ([0005](0005-recette-reservee-aux-appareils-autorises.md)).

Les alertes partent par le service d'envoi existant, avec un accès qui leur est propre.

## Conséquences
- L'administrateur est prévenu d'une erreur nouvelle en quelques heures, sans lire les journaux, qui ne changent pas.
- Un logiciel et sa base de plus sont à mettre à jour, et prennent de la mémoire sur le serveur.
- L'outil s'arrête avec le serveur : la surveillance extérieure reste nécessaire, et contrôle aussi l'outil.
- Les alertes prennent sur le quota d'emails partagé : la part de la recette, fixée avec les limites des emails ([0020](0020-limites-contre-l-envoi-massif-d-emails.md)), est réduite. La fiche [0029](0029-mises-a-jour-du-serveur.md) comptait sur le petit nombre d'emails du serveur pour tenir ce quota : les alertes s'y ajoutent désormais.
- La fiche [0003](0003-sessions-du-site-et-de-l-extension.md) disait qu'une copie de session était notée dans le journal du serveur : l'administrateur en est maintenant aussi averti.
- La fiche [0005](0005-recette-reservee-aux-appareils-autorises.md) disait que le tunnel ne transporte que la recette : il transporte aussi l'interface du suivi des erreurs.
- La fiche [0025](0025-https-impose-et-politique-de-contenu.md) disait que la politique de contenu ne reçoit au démarrage que l'adresse de l'API : elle reçoit aussi celle de la réception des erreurs, quand elle est réglée.
- Le message technique d'une erreur peut contenir une donnée de lecteur. L'outil ferait de ce message le titre de l'email d'alerte : le site l'envoie donc à part, et l'email ne donne que le type de l'erreur et le lien vers l'outil. La politique de confidentialité du site annonce les données gardées ; revenir à une version qui ne l'annonce pas demande d'arrêter l'envoi des erreurs.
- N'importe qui peut envoyer de fausses erreurs de page : pendant un envoi massif, de vraies erreurs de page peuvent être refusées ou noyées. La place de l'outil est limitée, pour qu'un tel envoi ne remplisse pas le disque du site : une fois pleine, après une alerte à l'administrateur, l'outil refuse toute nouvelle erreur, celles du serveur comprises.
- Un bloqueur de publicités peut empêcher l'envoi d'une erreur de page.

## Avantages et inconvénients des options
### GlitchTip, installé par le projet
- Avantage : données gardées par le projet, sans abonnement, léger ; bibliothèques documentées pour Symfony et Vue.
- Inconvénient : à installer et à entretenir ; le contenu du mail d'alerte ne se règle pas.

### Sentry, hébergé par son éditeur
- Avantage : rien à installer, outil le plus complet.
- Inconvénient : des données de lecteurs chez un tiers de plus.

### Sentry, installé par le projet
- Avantage : outil complet, données gardées par le projet.
- Inconvénient : demande bien plus de mémoire que le serveur n'en a.

### Collecte écrite par le projet
- Avantage : aucun logiciel de plus.
- Inconvénient : regroupement, alertes, interface et protection à écrire et à entretenir.

### Journaux seuls
- Avantage : déjà en place.
- Inconvénient : personne n'est prévenu, et les erreurs du navigateur n'y sont pas.

# 0031. Journaux du site dans le journal du système, limités en taille et en durée

- **État** : acceptée
- **Date** : 2026-12-27
- **Tickets** : [dramatoons-workspace#262](https://github.com/remi-leconte/dramatoons-workspace/issues/262), [dramatoons-workspace#263](https://github.com/remi-leconte/dramatoons-workspace/issues/263), [dramatoons-api#281](https://github.com/remi-leconte/dramatoons-api/issues/281), [dramatoons-front#285](https://github.com/remi-leconte/dramatoons-front/issues/285), [skeleton-reverse-proxy#9](https://github.com/remi-leconte/skeleton-reverse-proxy/issues/9), [dramatoons-exploitation#77](https://github.com/remi-leconte/dramatoons-exploitation/issues/77)

## Contexte
Les journaux des conteneurs n'avaient aucune limite de taille : à la longue, ils pouvaient remplir le disque et arrêter le site. Ceux d'un conteneur disparaissaient quand une livraison le recréait, alors qu'ils servent surtout à comprendre une panne survenue après une livraison.

Ils contiennent l'adresse internet des visiteurs, une donnée personnelle : leur durée de conservation doit être limitée, et annoncée aux lecteurs. La [CNIL](https://www.cnil.fr/fr/securite-tracer-les-operations) recommande de six mois à un an pour des journaux de sécurité.

Une même visite était notée par le proxy, puis par le serveur web de l'application, et une troisième fois par PHP pour un appel à l'API.

## Critères du choix
- Les journaux ne peuvent pas remplir le disque.
- Une durée maximale est tenue sans intervention.
- Les lignes d'avant une livraison restent lisibles.
- Des outils standards, sans programme de plus à entretenir ni à loger en mémoire.

## Options étudiées
- Garder le réglage par défaut de Docker, avec une rotation par taille.
- Le pilote `local` de Docker.
- Le pilote `journald` de Docker, qui confie les journaux au journal du système.
- Un outil de collecte et de recherche (Grafana Loki).

## Décision
Les conteneurs écrivent sur leurs sorties standard et d'erreur, et [Docker transmet ces lignes](https://docs.docker.com/engine/logging/drivers/journald/) au journal du système, qui limite à la fois la taille et la durée. C'est la seule option sans outil supplémentaire qui tienne une durée et garde les lignes d'un conteneur supprimé.

Les accès sont notés par le proxy seul, qui voit la vraie adresse du visiteur et tous les sites. Il ne note ni les paramètres de l'adresse demandée ni la page d'origine, qui peuvent contenir une recherche ou un code secret. L'adresse internet reste entière : raccourcie, elle ne permettrait plus de reconnaître ni de bloquer un attaquant.

La durée annoncée aux lecteurs par la politique de confidentialité est de six mois au plus, le bas de la fourchette de la CNIL : elle suffit pour comprendre une panne ou une attaque sur un site de cette taille. Des lignes peuvent être effacées plus tôt. La politique dit aussi ce que contiennent les journaux et à quoi ils servent.

## Conséquences
- Les journaux du site et ceux du serveur se lisent au même endroit, avec le même outil, et partagent les mêmes limites.
- La limite de taille passe avant la durée : un afflux de visites, même volontaire, peut faire effacer des lignes plus anciennes, traces de sécurité comprises, et empêcher d'en noter certaines.
- Le format des erreurs de nginx ne se règle pas : une erreur recopie l'adresse complète de la page demandée et la page d'origine, paramètres compris. Une erreur de l'API peut aussi contenir l'adresse demandée, le login ou l'adresse email d'un lecteur.
- Le renouvellement des certificats garde le détail de ses passages dans ses propres fichiers, hors du journal du système : ils ne contiennent aucune donnée de visiteur, et leur nombre est limité.
- Allonger la durée demande de changer d'abord la politique de confidentialité.
- En développement, les accès à l'API ne sont plus notés par nginx.

## Avantages et inconvénients des options
### Réglage par défaut, avec rotation
- Avantage : le plus simple à régler.
- Inconvénient : limite la taille, pas la durée ; journaux perdus avec le conteneur.

### Pilote `local`
- Avantage : recommandé par Docker pour ne pas remplir le disque, avec rotation et compression par défaut.
- Inconvénient : limite la taille, pas la durée ; journaux perdus avec le conteneur.

### Pilote `journald`
- Avantage : taille et durée limitées, lignes gardées après une livraison, outil déjà présent sur le serveur.
- Inconvénient : limites communes au site et au serveur ; conteneurs à recréer une fois.

### Outil de collecte et de recherche
- Avantage : recherche et filtres dans tous les journaux.
- Inconvénient : des services de plus à installer, à mettre à jour et à loger en mémoire, pour un besoin qui n'est pas apparu.

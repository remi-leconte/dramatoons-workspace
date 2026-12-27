# 0030. Surveillance du site et du serveur depuis l'extérieur, par deux services

- **État** : acceptée
- **Date** : 2026-12-27
- **Tickets** : [dramatoons-workspace#257](https://github.com/remi-leconte/dramatoons-workspace/issues/257), [dramatoons-workspace#259](https://github.com/remi-leconte/dramatoons-workspace/issues/259), [dramatoons-api#279](https://github.com/remi-leconte/dramatoons-api/issues/279), [dramatoons-exploitation#78](https://github.com/remi-leconte/dramatoons-exploitation/issues/78)

## Contexte
Une panne du site ne se découvrait qu'en l'utilisant, alors que le serveur redémarre seul certaines nuits ([0029](0029-mises-a-jour-du-serveur.md)). D'autres problèmes ne se voient pas en utilisant le site : un disque qui se remplit, des emails qui ne partent plus, un certificat qui n'est pas renouvelé, comme en novembre 2026.

Une alerte ne peut pas venir du serveur seul : arrêté, il n'écrit plus. Deux mécanismes se complètent : un service extérieur qui ouvre le site à intervalle régulier, et un service qui attend un signal du serveur et alerte quand il n'arrive pas.

## Critères du choix
- L'alerte arrive même si le serveur est arrêté, ou si l'envoi des emails du projet est en panne.
- Les problèmes invisibles depuis Internet sont signalés aussi.
- Gratuit, et presque rien à entretenir pour une seule personne.
- Aucune donnée de lecteur ne sort du serveur.

## Options étudiées
- UptimeRobot, qui ouvre le site, et Healthchecks.io, qui attend les signaux du serveur.
- UptimeRobot seul.
- Better Stack seul, qui réunit les deux mécanismes.
- Un outil de surveillance installé sur le serveur.
- Un workflow GitHub Actions programmé.

## Décision
UptimeRobot et Healthchecks.io, dans leur offre gratuite. Chacun fait ce pour quoi il est documenté. Healthchecks.io sait aussi recevoir un email comme signal : un email envoyé chaque jour par le serveur prouve que ses emails arrivent vraiment.

L'API a une adresse de santé publique, qui dit si la base et le cache répondent, sans aucun détail : la page d'accueil peut s'afficher alors que les données sont inaccessibles. Elle utilise un composant Symfony existant, et n'expose que cette réponse.

## Conséquences
- Une panne du site est signalée en une dizaine de minutes, et son retour aussi.
- Une mise en production ou un redémarrage de nuit peut provoquer une alerte, suivie d'un retour.
- Si l'un des deux services s'arrête, rien ne le signale.
- Un petit script du projet envoie les signaux du serveur : il est à entretenir.
- La fiche 0029 disait qu'un site qui ne revient pas après un redémarrage n'est pas signalé : il l'est désormais.
- Elle disait aussi que le serveur n'écrit qu'à l'administrateur : il envoie aussi, désormais, un email par jour au service de surveillance, dans la même part du quota.
- La version précédente de l'API n'a pas l'adresse de santé : le contrôle qui la lit est suspendu avant un retour à cette version.
- La recette n'est pas surveillée, sauf son certificat : une panne s'y voit en recettant.

## Avantages et inconvénients des options
### UptimeRobot et Healthchecks.io
- Avantage : pannes visibles et invisibles couvertes, gratuitement. Les [conditions d'UptimeRobot](https://uptimerobot.com/terms-fair-use/), lues le 2026-12-27, autorisent tout usage, et celles de Healthchecks.io ne limitent pas le leur.
- Inconvénient : deux comptes à tenir.

### UptimeRobot seul
- Avantage : un seul compte.
- Inconvénient : son offre gratuite ne sait pas attendre un signal du serveur, ni prévenir avant l'expiration d'un certificat.

### Better Stack seul
- Avantage : un seul compte, et des visites plus fréquentes.
- Inconvénient : offre gratuite présentée pour un usage personnel, alerte de certificat payante, et arrivée d'un email comme signal non documentée.

### Outil installé sur le serveur
- Avantage : aucun service extérieur.
- Inconvénient : il s'arrête avec le serveur qu'il surveille.

### Workflow GitHub Actions
- Avantage : aucun nouveau compte.
- Inconvénient : exécution programmée qui peut être retardée ou sautée, et aucun accès à ce qui se passe sur le serveur.

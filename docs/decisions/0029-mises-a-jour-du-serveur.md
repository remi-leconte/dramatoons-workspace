# 0029. Mises à jour du système du serveur installées automatiquement, avec redémarrage de nuit

- **État** : acceptée
- **Date** : 2026-12-26
- **Tickets** : [dramatoons-workspace#252](https://github.com/remi-leconte/dramatoons-workspace/issues/252), [dramatoons-workspace#253](https://github.com/remi-leconte/dramatoons-workspace/issues/253), [dramatoons-exploitation#27](https://github.com/remi-leconte/dramatoons-exploitation/issues/27)

## Contexte
Une faille publiée dans le système du serveur peut être exploitée tant que son correctif n'agit pas. Les correctifs s'installaient déjà seuls, mais ceux du noyau n'agissent qu'après un redémarrage, que personne ne déclenchait. L'administrateur n'était averti de rien : ni d'une installation, ni d'un échec, ni d'une mise à jour qui l'attendait.

L'installation automatique des correctifs de sécurité est une pratique que [Debian documente](https://www.debian.org/doc/manuals/debian-handbook/sect.regular-upgrades.en.html) avec ses propres outils. Restait à choisir jusqu'où aller : le redémarrage, et le moteur des conteneurs, qui ne vient pas de Debian.

## Critères du choix
- Un correctif de sécurité agit vite, sans que personne ait à y penser.
- Une mise à jour qui peut changer le comportement du site reste une décision.
- L'administrateur sait ce qui a été fait, ce qui a échoué et ce qui l'attend.
- Les outils standards du système, sans script à entretenir.

## Options étudiées
- Tout installer à la main.
- Installer automatiquement, sans redémarrer.
- Installer automatiquement, et redémarrer la nuit quand une mise à jour le demande.
- La même chose, moteur des conteneurs compris.

## Décision
Les mises à jour de Debian s'installent automatiquement la nuit, et le serveur redémarre aussitôt après quand l'une d'elles le demande. Ce sont les correctifs de sécurité et les versions intermédiaires de la version en place, réservées à des corrections ; le passage à une nouvelle version de Debian reste une décision. Un site tenu par une seule personne supporte mieux une courte coupure de nuit qu'un correctif qui attend.

Le moteur des conteneurs reste mis à jour à la main : sa mise à jour relance tout le site, et son dépôt mélange correctifs et versions majeures. Un paquet dont la mise à jour toucherait une configuration du projet est lui aussi laissé de côté.

Le serveur écrit à l'administrateur : installation faite ou en échec, mise à jour qui attend une action, pare-feu inactif après un démarrage.

## Conséquences
- Le site est coupé quelques minutes certaines nuits.
- Le site doit revenir seul après un redémarrage : une version qui ne le sait pas demande de suspendre l'automatique avant d'y revenir.
- La vérification à la main du pare-feu après un redémarrage, prévue par la fiche [0028](0028-pare-feu-sur-le-serveur.md), est remplacée par cette alerte.
- Le serveur devient un second expéditeur d'emails, hors du plafond des fiches [0020](0020-limites-contre-l-envoi-massif-d-emails.md) et [0021](0021-file-des-liens-et-limites-des-autres-emails.md). Il n'écrit qu'à l'administrateur, d'ordinaire quelques emails par jour, dans la part du quota que les plafonds laissent libre. Ces fiches disaient le plafond juste tant qu'un seul programme envoie les emails : le respect du quota tient maintenant au plafond et au petit nombre d'emails du serveur, que rien ne limite (limite acceptée : skill `regles-metier`, limites des emails).
- Une mise à jour fautive s'installe aussi toute seule : la documentation d'exploitation, privée, dit comment la bloquer et remettre le serveur en marche.
- Un site qui ne revient pas après un redémarrage n'est pas signalé, tant qu'il n'existe pas d'alerte de panne.

## Avantages et inconvénients des options
### Tout à la main
- Avantage : rien ne change sans que l'administrateur le voie.
- Inconvénient : repose sur la mémoire et la disponibilité d'une seule personne.

### Automatique, sans redémarrage
- Avantage : aucune coupure.
- Inconvénient : un correctif du noyau est installé mais n'agit pas, sans limite de durée.

### Automatique, avec redémarrage de nuit
- Avantage : un correctif agit en général dès la nuit qui suit sa publication par le système, sauf pour ce qui est laissé à la main.
- Inconvénient : une coupure sans personne pour la surveiller.

### Moteur des conteneurs compris
- Avantage : plus aucune mise à jour à faire à la main.
- Inconvénient : relance de tout le site à chaque version, et risque d'un changement majeur installé sans décision.

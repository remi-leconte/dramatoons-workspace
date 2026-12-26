# 0028. Pare-feu sur le serveur, fermé par défaut

- **État** : acceptée
- **Date** : 2026-12-26
- **Tickets** : [dramatoons-workspace#248](https://github.com/remi-leconte/dramatoons-workspace/issues/248), [dramatoons-workspace#249](https://github.com/remi-leconte/dramatoons-workspace/issues/249), [dramatoons-exploitation#28](https://github.com/remi-leconte/dramatoons-exploitation/issues/28)

## Contexte
Le proxy est la seule entrée prévue depuis Internet pour les applications, et la recette est réservée aux appareils autorisés ([0005](0005-recette-reservee-aux-appareils-autorises.md)). Cela reposait sur la configuration de chaque application, qui ne s'ouvre que là où il faut : une erreur dans l'une d'elles, ou un outil installé pour un dépannage, n'était rattrapée par rien.

Un pare-feu fermé par défaut est la pratique recommandée pour tout serveur ([CIS Debian Linux Benchmark](https://www.cisecurity.org/benchmark/debian_linux)). Restait à choisir où le placer. Docker complique ce choix : les ports qu'il publie [échappent aux règles habituelles](https://docs.docker.com/engine/network/packet-filtering-firewalls/) d'un pare-feu installé sur le serveur.

## Critères du choix
- Un port ou un service ouvert par erreur reste injoignable, dans Docker comme hors de Docker, en IPv4 comme en IPv6.
- Un accès oublié dans la liste du pare-feu est fermé, pas ouvert.
- Une seule liste d'accès à tenir, versionnée et relue.
- Les déploiements automatiques et la recette fonctionnent comme avant.

## Options étudiées
- La configuration de chaque application seulement (situation d'avant).
- Le pare-feu réseau de l'hébergeur.
- Un pare-feu sur le serveur.
- Les deux pare-feu ensemble.

## Décision
Un pare-feu sur le serveur, avec l'outil standard de son système, fermé par défaut. Il filtre aussi ce qui va vers les conteneurs, à côté des règles de Docker et sans les modifier : une connexion doit être acceptée par les deux.

Le pare-feu de l'hébergeur n'est pas ajouté : d'après sa documentation, il ne filtre pas tout ce qui peut atteindre le serveur, et un pare-feu sur le serveur reste nécessaire avec lui.

## Conséquences
- Un nouvel accès s'ouvre à deux endroits : l'application et le pare-feu. L'oubli du second se voit aussitôt, l'accès ne répond pas.
- Le pare-feu ne remplace pas les contrôles faits derrière un accès ouvert : la recette reste réservée aux appareils autorisés par le proxy ([0005](0005-recette-reservee-aux-appareils-autorises.md)).
- Une erreur dans les règles peut couper un accès utile : leur modification suit la documentation d'exploitation, privée.
- La protection se vérifie à la main après une modification ou un redémarrage, tant qu'aucune alerte ne le fait.

## Avantages et inconvénients des options
### Configuration de chaque application seulement
- Avantage : rien à installer.
- Inconvénient : une seule erreur suffit à ouvrir un accès, et rien ne couvre un service installé hors des applications.

### Pare-feu de l'hébergeur
- Avantage : agit avant le serveur, sans interaction avec Docker, et une erreur se corrige depuis l'espace client.
- Inconvénient : filtrage incomplet (voir « Décision »), sans suivi des connexions, et réglé à la main hors des dépôts.

### Pare-feu sur le serveur
- Avantage : couvre tout ce qui arrive au serveur, et ses règles sont versionnées.
- Inconvénient : doit cohabiter avec les règles de Docker, et une erreur peut couper l'accès au serveur.

### Les deux ensemble
- Avantage : une erreur dans l'un est rattrapée par l'autre, pour ce que filtre celui de l'hébergeur.
- Inconvénient : deux listes à tenir d'accord, pour un gain faible.

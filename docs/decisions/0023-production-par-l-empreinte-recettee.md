# 0023. Images déployées par leur empreinte, la production reprenant celle notée par le serveur en recette

- **État** : acceptée
- **Date** : 2026-12-24
- **Tickets** : [dramatoons-workspace#221](https://github.com/remi-leconte/dramatoons-workspace/issues/221), [dramatoons-api#268](https://github.com/remi-leconte/dramatoons-api/issues/268), [dramatoons-front#280](https://github.com/remi-leconte/dramatoons-front/issues/280), [dramatoons-workspace#222](https://github.com/remi-leconte/dramatoons-workspace/issues/222), [dramatoons-exploitation#64](https://github.com/remi-leconte/dramatoons-exploitation/issues/64)

## Contexte
Le serveur récupérait l'image à déployer par son étiquette : `sha-<commit>` en recette, `vX.Y.Z` en production. Une étiquette n'est qu'un nom, que quiconque peut écrire dans le registre d'images peut déplacer vers une autre image : un jeton de publication compromis suffirait à faire tourner une image piégée en recette ou en production, avec accès à la base et aux comptes des lecteurs. Entre la recette et la production, plusieurs jours passent parfois. L'épinglage des actions ([0022](0022-actions-epinglees-sur-un-commit.md)) réduit ce risque sans le supprimer.

L'empreinte d'une image (`sha256:…`) est calculée à partir de son contenu : elle désigne toujours la même image ([Docker Docs, « Pull an image by digest (immutable identifier) »](https://docs.docker.com/reference/cli/docker/image/pull/#pull-an-image-by-digest-immutable-identifier)).

## Critères du choix
- Que la production fasse tourner exactement l'image recettée, quoi qu'il arrive au registre entre-temps.
- Que le retour à la version précédente reste possible ([0008](0008-retour-a-la-version-precedente.md)), y compris par une relance de job ou à la main.
- Peu d'outils et de secrets de plus à tenir.

## Options étudiées
- Garder l'étiquette.
- Déployer par l'empreinte, relue dans le registre au moment de la livraison.
- Déployer par l'empreinte, transmise de la publication à la livraison par GitHub (fichier joint au run de publication).
- Déployer par l'empreinte, notée par le serveur à chaque déploiement réussi ; la production ne reprend que ce qui a été noté.
- En plus, vérifier sur le serveur une attestation signée de la provenance de l'image.

## Décision
La publication transmet l'empreinte de l'image à la recette, qui la récupère par elle. Après chaque déploiement réussi, le serveur note l'empreinte déployée, par commit en recette, par version en production. La production reçoit la version et le commit recetté, et ne déploie que l'empreinte notée pour ce commit, ou pour cette version si elle a déjà été livrée (retour arrière). Le serveur, qui a fait tourner l'image en recette, garantit seul que la production fait tourner la même : ni le registre, ni un job de livraison en production compromis ne peuvent y faire passer une image qui n'a pas tourné en recette. Cette garantie repose sur un principe : chaque déploiement n'agit que sur son propre environnement, fixé par le serveur et non par le job qui le demande ; le déploiement de production ne peut donc pas faire noter une image en recette.

La vérification de la provenance est renvoyée à un ticket à étudier ([dramatoons-exploitation#63](https://github.com/remi-leconte/dramatoons-exploitation/issues/63)) : elle ajoute un outil sur le serveur, et peut-être un jeton, dont le besoin n'est pas encore vérifié.

## Conséquences
- L'étiquette `vX.Y.Z` reste posée sur l'image, pour la lecture ; elle ne choisit plus l'image déployée.
- Le serveur refuse une image qu'il n'a pas notée : une relance ou un déploiement à la main sans empreinte ne vaut que pour un commit déjà recetté ou une version déjà livrée.
- Ce qui est noté fait partie des données du serveur : sur un serveur reconstruit sans sauvegarde, la version remise en place est reprise d'après son étiquette dans le registre, tant que ces données ne sont pas copiées hors du serveur.
- Un job de livraison en production compromis choisit encore la version et le commit qu'il transmet : il peut faire redéployer une image plus ancienne, déjà recettée (par exemple d'avant un correctif de sécurité). La décision empêche seulement une image jamais recettée.
- Une image piégée publiée avant la recette serait recettée puis livrée : cette décision garantit que la production fait tourner l'image recettée, pas qui l'a fabriquée. De même, une chaîne de recette compromise (publication ou déploiement de recette) peut faire recetter une image de son choix, livrée ensuite si la recette ne la remarque pas : la protection porte sur le registre et sur la livraison en production, pas sur la chaîne de recette.

## Avantages et inconvénients des options
### Garder l'étiquette
- Avantage : rien à changer.
- Inconvénient : l'image déployée dépend de ce que dit le registre au moment du déploiement.

### Empreinte relue dans le registre à la livraison
- Avantage : un seul changement dans le workflow de livraison.
- Inconvénient : l'empreinte est lue à travers l'étiquette, des jours après la recette : la période la plus longue reste exposée.

### Empreinte transmise par GitHub
- Avantage : le serveur ne garde rien de plus.
- Inconvénient : un job de livraison compromis peut transmettre n'importe quelle empreinte ; le fichier joint expire, et la relance d'une ancienne livraison dépend de sa durée de conservation.

### Empreinte notée par le serveur
- Avantage : la production ne peut faire tourner qu'une image déjà passée en recette ; le retour arrière, par relance ou à la main, se fait avec la seule version.
- Inconvénient : des fichiers de plus sur le serveur, à reprendre sur un serveur reconstruit.

### Vérification de la provenance, en plus
- Avantage : refuse aussi une image qui n'a pas été fabriquée par le workflow de publication.
- Inconvénient : un outil sur le serveur et peut-être un jeton GitHub de plus, à étudier.

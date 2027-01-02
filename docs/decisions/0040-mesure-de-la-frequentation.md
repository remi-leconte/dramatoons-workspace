# 0040. Mesure de la fréquentation par GoatCounter, installé par le projet, avec les visites et les contenus séparés

- **État** : acceptée
- **Date** : 2027-01-02
- **Tickets** : [dramatoons-workspace#258](https://github.com/remi-leconte/dramatoons-workspace/issues/258), [dramatoons-workspace#397](https://github.com/remi-leconte/dramatoons-workspace/issues/397), [dramatoons-front#327](https://github.com/remi-leconte/dramatoons-front/issues/327), [dramatoons-exploitation#113](https://github.com/remi-leconte/dramatoons-exploitation/issues/113)

## Contexte
Rien ne disait si le site était visité, d'où venaient les visiteurs, ni quelles pages et quels webtoons les intéressaient. Les journaux du serveur notent les accès, mais la politique de confidentialité promet qu'ils ne servent pas à mesurer la fréquentation.

En France, une mesure d'audience se passe de l'accord du visiteur, donc de bandeau, si elle respecte les conditions de la [CNIL](https://www.cnil.fr/fr/cookies-solutions-pour-les-outils-de-mesure-daudience) : servir au seul site mesuré, ne produire que des statistiques anonymes, ne rien recouper ni transmettre, et ne rien garder plus de 25 mois. Son [guide d'auto-évaluation](https://www.cnil.fr/sites/default/files/2025-07/outil_d_auto-evaluation_mesure_d_audience.pdf) précise ces conditions.

## Critères du choix
- Ni cookie ni bandeau.
- Aucune donnée d'un visiteur chez un tiers.
- Savoir d'où viennent les visiteurs, avec quels appareils, et ce qu'ils ouvrent, sans pouvoir suivre une personne.
- Tenir sur le serveur existant.
- Utiliser un outil entretenu par d'autres, sans code de collecte maison.

## Options étudiées
- GoatCounter, installé par le projet.
- Matomo, installé par le projet.
- Umami, installé par le projet.
- Plausible Community Edition, installé par le projet.
- Les journaux du proxy.

## Décision
GoatCounter, installé sur le serveur du projet. Il ne dépose aucun cookie, garde ses statistiques dans un simple fichier et demande très peu de mémoire.

Ses statistiques sont rangées dans deux ensembles séparés :
- **les visites** : leur nombre, le nom du site d'origine, le navigateur, le système, la taille d'écran, le pays et la langue ;
- **les contenus** : le nombre de visites de chaque page et de chaque webtoon ouvert, sans rien d'autre.

Dans un seul ensemble, l'outil aurait permis de filtrer les appareils et la provenance par webtoon. C'est le proxy qui sépare les deux, et non la page, pour qu'aucun envoi ne puisse les mélanger.

Le proxy est aussi le seul à recevoir les envois du navigateur, sur une adresse du site. Il n'en transmet que les valeurs attendues, et raccourcit l'adresse internet du visiteur avant que l'outil ne la voie.

La personne peut refuser d'être comptée, par un bouton de la politique de confidentialité. Son navigateur retient ce choix, avec ou sans compte.

### Pourquoi ces statistiques sont anonymes
La CNIL demande qu'aucune personne ne puisse être isolée, suivie, ni décrite par déduction. Elle recommande d'arrondir les nombres ; l'outil ne le fait pas, d'où cette analyse.
- **Isoler une personne** : les statistiques n'enregistrent aucune visite une par une, seulement des nombres par jour ou par heure. Ce que l'outil garde à part : « Données techniques », plus bas. Il ne garde ni numéro de visiteur, ni compte, ni adresse internet dans les statistiques. Le navigateur, le pays ou la langue sont comptés chacun de leur côté, sans lien entre eux. Un jour où le site n'a qu'une visite, ces nombres décrivent pourtant ce seul visiteur : son pays, sa langue, son navigateur.
- **Suivre une personne** : l'outil reconnaît les pages d'une même visite par l'adresse raccourcie et le navigateur, seulement le temps de la visite. Il ne relie pas deux visites entre elles, ni une visite à un compte.
- **Déduire** : les visites et les contenus sont séparés. L'outil ne permet ni de filtrer ni de croiser l'un par l'autre. Quand il n'y a presque aucune visite, comparer à la main les jours et les heures des deux peut pourtant laisser deviner la provenance ou l'appareil de celui qui a ouvert un webtoon. Un webtoon dépublié, que seules quelques personnes peuvent voir, n'est pas compté.
- **Données techniques** : l'adresse raccourcie, le navigateur et les pages et webtoons déjà vus ne sont écrits que si l'outil s'arrête pendant une visite, et sont effacés à son redémarrage. Pour un robot, ou un visiteur pris pour tel, le navigateur, la page ou le webtoon ouvert et l'heure sont gardés quelque temps, sans adresse. La politique de confidentialité l'annonce.

Ce qu'on peut deviner un jour presque sans visite reste donc un pays, une langue, un type d'appareil et un site d'origine, communs à beaucoup de gens. Rien dans ces statistiques ne permet d'en tirer une identité, de reconnaître la personne à sa visite suivante, ni de la relier à un compte. Les journaux du serveur, tenus à part, contiennent l'adresse internet des visiteurs : la politique de confidentialité promet qu'ils ne servent pas à mesurer la fréquentation.

## Conséquences
- L'administrateur lit deux pages de statistiques, avec une période à choisir sur chacune. L'outil ne dit pas d'où viennent les lecteurs d'un webtoon donné : c'est voulu.
- Une page ou une valeur de plus à mesurer demande de vérifier que les statistiques restent anonymes, et de compléter la politique de confidentialité.
- Un logiciel de plus est à mettre à jour, et prend de la mémoire et de la place sur le serveur. Sa place est limitée, pour protéger celle du site ; la surveillance ([0030](0030-surveillance-depuis-l-exterieur.md)) contrôle l'outil.
- Un outil arrêté ou bloqué n'empêche pas le site de fonctionner. Les visiteurs qui bloquent les outils de mesure ne sont pas comptés.
- N'importe qui peut envoyer de fausses visites : la réception est publique, et limitée.
- La politique de contenu du site ne change pas ([0025](0025-https-impose-et-politique-de-contenu.md)), car les mesures partent vers le site lui-même.
- La fiche [0005](0005-recette-reservee-aux-appareils-autorises.md) disait que le tunnel ne transporte que la recette : il transporte aussi les pages des statistiques, comme celle du suivi des erreurs ([0035](0035-suivi-des-erreurs-installe-par-le-projet.md)).
- La fiche [0031](0031-journaux-dans-le-journal-du-systeme.md) disait que les conteneurs écrivent dans le journal du système : l'outil de statistiques n'y écrit rien, car une erreur y recopierait l'adresse raccourcie et le navigateur d'une visite. Elle disait aussi qu'une erreur du proxy recopie l'adresse complète de la page demandée : pour l'adresse qui reçoit la mesure, le proxy ne note aucune erreur.

## Avantages et inconvénients des options
### GoatCounter, installé par le projet
- Avantage : ni cookie ni base de données à part, très léger, données gardées par le projet.
- Inconvénient : pas d'arrondi des nombres, et la séparation des visites et des contenus est à faire devant lui.

### Matomo, installé par le projet
- Avantage : outil le plus complet, avec un réglage décrit par la CNIL.
- Inconvénient : demande PHP et une base de données, bien plus de mémoire, et de nombreux réglages pour rester dans les conditions de la CNIL.

### Umami, installé par le projet
- Avantage : interface simple, sans cookie.
- Inconvénient : demande une base de données, et enregistre chaque visite une par une.

### Plausible Community Edition, installé par le projet
- Avantage : sans cookie, interface claire.
- Inconvénient : demande deux bases de données et bien plus de mémoire.

### Journaux du proxy
- Avantage : rien à installer.
- Inconvénient : contraire à ce que promet la politique de confidentialité, et aveugle aux webtoons ouverts et aux onglets, qui ne changent pas d'adresse.

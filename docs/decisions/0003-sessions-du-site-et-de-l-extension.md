# 0003. Session du site par cookie protégé, session de l'extension par jetons renouvelés

- **État** : acceptée
- **Date** : 2026-12-06 ; repérage d'une clé copiée décidé le 2026-12-01
- **Tickets** : site : [dramatoons-workspace#12](https://github.com/remi-leconte/dramatoons-workspace/issues/12), [dramatoons-api#189](https://github.com/remi-leconte/dramatoons-api/issues/189), [dramatoons-front#228](https://github.com/remi-leconte/dramatoons-front/issues/228) ; extension : [dramatoons-workspace#11](https://github.com/remi-leconte/dramatoons-workspace/issues/11), [dramatoons-api#165](https://github.com/remi-leconte/dramatoons-api/issues/165)

## Contexte
Le site et l'extension navigateur se connectent à la même API. À l'origine, les deux utilisaient des jetons : un jeton d'accès (JWT) de courte durée et une clé de renouvellement (refresh token), remplacée à chaque renouvellement. Le site les rangeait dans le stockage du navigateur (`localStorage`), lisible par tout script de la page : une faille dans la page aurait permis de les copier et de s'en servir ailleurs, pendant des semaines. Avec plusieurs onglets ouverts, un onglet pouvait aussi se retrouver déconnecté pendant que les autres restaient connectés.

Dans l'extension, une clé de renouvellement copiée pouvait servir avant l'extension : l'intrus obtenait une session qui se prolongeait sans fin, et l'extension était simplement déconnectée, sans que rien ne signale le vol. La session n'avait pas de durée maximale.

Le site et l'API sont servis par le même site au sens du navigateur (le domaine et un de ses sous-domaines) ; l'extension, elle, tourne dans le navigateur, hors du site.

## Critères du choix
- Aucune clé de session lisible par un script de la page du site.
- Une clé copiée est repérée et la session qu'elle permet est coupée.
- Une session de l'extension volée ne dure pas sans fin.
- Outils standard de Symfony et de ses bundles plutôt que du code maison.

## Options étudiées
Pour le site :
- Jetons dans le stockage du navigateur (fonctionnement d'origine ; la raison de ce choix n'est pas documentée).
- Session de Symfony gardée dans un cookie `httpOnly`, avec la reconnexion « se souvenir de moi » de Symfony toujours active.
- Jetons dans un cookie : non documentée.

Pour protéger la session du site des requêtes venues d'autres sites :
- Le contrôle d'origine fourni par Symfony.
- Cookies `SameSite=Strict` et contrôle de l'origine des requêtes qui modifient, contre la liste des origines autorisées.

Pour l'extension :
- Jetons renouvelés, sans repérage d'une clé copiée (fonctionnement d'origine).
- Jetons renouvelés, avec repérage d'une clé déjà utilisée et durée maximale de la session, outils du bundle de jetons de renouvellement (Gesdinet).
- Session par cookie pour l'extension aussi : non documentée.

## Décision
**Site** : session de Symfony gardée dans un cookie `httpOnly`, `Secure` et `SameSite=Strict`, que le navigateur envoie seul et qu'aucun script de la page ne lit. La session est toujours mémorisée (sans case « Se souvenir de moi ») et se prolonge à chaque visite, sans durée maximale. Tous les onglets partagent le même cookie, donc la même session. C'est la recommandation pour une application web servie sur le même site que son API.

Le contrôle d'origine de Symfony exige que la page ait la même origine que l'API, ce qui n'est pas le cas ici : la protection repose sur `SameSite=Strict` contre les autres sites, et sur un contrôle de l'origine des requêtes qui modifient, car les sous-domaines du domaine, recette comprise, comptent comme le même site pour le navigateur, et un envoi de formulaire avec fichier part sans vérification préalable du navigateur.

**Extension** : elle garde les jetons, rangés dans le stockage propre à l'extension. Une clé de renouvellement déjà utilisée, présentée de nouveau, est le signe d'une copie : elle coupe la session à laquelle elle appartient (pas les autres sessions du compte), et la copie est notée dans le journal du serveur, sans adresse IP. Le jeton d'accès est plus court qu'avant, pour qu'une session coupée cesse vite de servir, et la session a désormais une durée maximale depuis la connexion, que les renouvellements ne repoussent pas.

## Conséquences
- Le site ne garde plus rien dans le stockage du navigateur ; il lit l'utilisateur connecté auprès de l'API à chaque chargement. Chaque lecteur a dû se reconnecter une fois, à la mise en production.
- L'API a deux façons d'authentifier, chacune avec sa connexion : la session pour le site, les jetons pour l'extension ; une requête qui porte un jeton est traitée comme venant de l'extension.
- En développement, le site et l'API doivent partager le même nom d'hôte, sinon le navigateur n'envoie pas le cookie.
- Un cookie « se souvenir de moi » copié (seulement possible par un logiciel installé sur l'ordinateur : la page ne le lit pas) reste utilisable après la déconnexion du lecteur, et sans durée maximale tant que celui qui l'a copié s'en sert, puisque chaque usage le prolonge. Seule une coupure de toutes les sessions du compte y met fin : nouveau mot de passe, désactivation, changement de login ou de rôle, suppression du compte ([0007](0007-coupure-des-sessions-d-un-compte.md)).
- Pendant qu'une faille serait active dans la page, un script pourrait encore agir au nom du lecteur sur cette page, sans pouvoir emporter sa session.
- Une clé de l'extension copiée alors que le lecteur n'utilise plus l'extension n'est jamais repérée : seule la durée maximale de la session, ou une coupure de toutes les sessions du compte ([0007](0007-coupure-des-sessions-d-un-compte.md)), y met fin.
- Une coupure de réseau au moment précis d'un renouvellement de l'extension est vue comme une copie : l'extension est déconnectée et le journal la note.
- Le repérage d'une copie n'est fiable que si l'extension renouvelle en un seul endroit, sans renouvellements simultanés : c'est le cas, et cela doit le rester.

## Avantages et inconvénients des options
### Jetons dans le stockage du navigateur
- Avantage : même fonctionnement pour le site et l'extension.
- Inconvénient : clés lisibles par tout script de la page ; onglets désynchronisés.

### Session dans un cookie `httpOnly`
- Avantage : aucune clé lisible par la page ; onglets toujours d'accord ; outils standard de Symfony (session, « se souvenir de moi », déconnexion côté serveur).
- Inconvénient : protection à prévoir contre les requêtes venues d'autres sites ; même nom d'hôte exigé en développement ; un cookie « se souvenir de moi » ne se révoque pas un par un.

### Jetons dans un cookie
- Non documentée.

### Contrôle d'origine de Symfony
- Avantage : fourni par le framework.
- Inconvénient : exige la même origine que l'API, ce qui n'est pas le cas du site.

### `SameSite=Strict` et contrôle de l'origine
- Avantage : couvre les autres sites comme les sous-domaines du domaine.
- Inconvénient : un écouteur maison et une liste d'origines à tenir à jour.

### Jetons sans repérage de copie
- Avantage : rien à changer.
- Inconvénient : une clé copiée donne une session sans fin, et le vol passe inaperçu.

### Jetons avec repérage de copie et durée maximale
- Avantage : copie repérée, notée et coupée ; session volée limitée dans le temps ; outil standard du bundle.
- Inconvénient : une coupure de réseau pendant un renouvellement passe pour une copie ; le lecteur doit se reconnecter au bout de la durée maximale, même s'il utilise l'extension chaque jour.

### Session par cookie pour l'extension
- Non documentée.

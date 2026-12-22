# 0018. Règles d'un nouveau mot de passe, et changement imposé d'un mot de passe fuité repéré à la connexion

- **État** : acceptée
- **Date** : 2026-12-18 (règles d'un nouveau mot de passe) ; 2026-12-22 (changement imposé d'un mot de passe fuité, repéré à la connexion)
- **Tickets** : [dramatoons-workspace#2](https://github.com/remi-leconte/dramatoons-workspace/issues/2), [dramatoons-api#176](https://github.com/remi-leconte/dramatoons-api/issues/176), [dramatoons-front#219](https://github.com/remi-leconte/dramatoons-front/issues/219), [dramatoons-workspace#94](https://github.com/remi-leconte/dramatoons-workspace/issues/94) ; changement imposé : [dramatoons-workspace#98](https://github.com/remi-leconte/dramatoons-workspace/issues/98), [dramatoons-api#238](https://github.com/remi-leconte/dramatoons-api/issues/238), [dramatoons-front#262](https://github.com/remi-leconte/dramatoons-front/issues/262), [dramatoons-workspace#175](https://github.com/remi-leconte/dramatoons-workspace/issues/175)
- **Remplace** : [0009](0009-regles-d-un-nouveau-mot-de-passe.md)

## Contexte
Une longueur minimale de 6 caractères ne s'appliquait qu'au lien de mot de passe oublié : à l'inscription et dans le profil, un seul caractère suffisait, et un mot de passe très courant ou déjà paru dans une fuite de données était accepté partout. Le mot de passe est la seule protection d'un compte Dramatoons : il n'y a pas de double authentification.

La norme du NIST ([SP 800-63B-4](https://pages.nist.gov/800-63-4/sp800-63b.html#passwordver), § 3.1.1.2) et l'[OWASP](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html) demandent au moins 15 caractères pour un mot de passe qui est la seule protection du compte (8 s'il s'accompagne d'un second facteur), d'accepter au moins 64 caractères, les espaces et tous les caractères, de refuser les mots de passe connus des fuites, et d'interdire toute règle de composition (chiffres, majuscules, symboles imposés).

La fiche 0009 appliquait ces règles au seul choix d'un mot de passe : les comptes existants gardaient le leur, même court ou fuité, et la connexion ne les vérifiait pas. La même norme interdit d'imposer un changement régulier, mais impose un changement quand un mot de passe est compromis : « verifiers SHALL force a change if there is evidence that the authenticator has been compromised ». Elle ne dit pas comment repérer un mot de passe existant compromis. Le site n'en garde que l'empreinte : il ne connaît le mot de passe qu'au moment où le lecteur le tape.

## Critères du choix
- Suivre la norme pour un compte protégé par le seul mot de passe : un mot de passe compromis doit être changé, pas seulement signalé.
- Laisser choisir une phrase de passe, et utiliser un gestionnaire de mots de passe.
- Ne jamais envoyer le mot de passe, ni rien qui permette de le retrouver, à un service extérieur.
- Une panne d'un service extérieur ne bloque ni l'inscription, ni le changement de mot de passe, ni la connexion.
- Aucun lecteur bloqué, même sans adresse email ([0014](0014-email-facultatif.md)), donc sans lien de mot de passe oublié.
- Ne rien enregistrer de plus sur le compte, pour pouvoir revenir à la version précédente sans perte ([0008](0008-retour-a-la-version-precedente.md)).
- Outils standard de Symfony.

## Options étudiées
Longueur minimale :
- 8 caractères.
- 15 caractères.

Mots de passe fuités :
- Aucune vérification.
- Liste téléchargée et tenue à jour sur le serveur.
- Base publique Have I Been Pwned interrogée en ligne, par la contrainte de Symfony.

Quand la base des fuites ne répond pas :
- Refuser le mot de passe.
- L'accepter sans cette vérification.

Mot de passe existant paru dans une fuite :
- Avertir seulement, à chaque connexion, avec un lien vers le profil.
- Refuser la connexion et faire passer le lecteur par le lien de mot de passe oublié.
- Arrêter la connexion et faire choisir un nouveau mot de passe sur l'écran de connexion lui-même.
- Garder sur le compte une marque « mot de passe à changer », qui restreint la session ouverte jusqu'au changement.

## Décision
15 à 1 000 caractères, comptés en caractères et non en octets, sans autre règle de composition, et refus d'un mot de passe connu de Have I Been Pwned, à l'inscription, dans le profil et par le lien de mot de passe oublié. Le site vérifie la longueur avant l'envoi ; l'API applique les deux règles dans tous les cas. Le maximum, bien au-delà des 64 caractères demandés, évite que le calcul de l'empreinte du mot de passe, qui a sa propre limite en octets, ne produise une erreur du site au lieu d'un message.

La base est interrogée par la contrainte standard de Symfony, par k-anonymat : seul le début de l'empreinte du mot de passe part, et le service renvoie toutes les empreintes qui commencent ainsi, avec des lignes de remplissage ; la comparaison se fait sur le serveur de Dramatoons. L'appel a un délai court. S'il échoue ou dépasse ce délai, le mot de passe est accepté sans cette vérification et l'API le note dans son journal de sécurité, pour qu'une panne durable, ou un serveur qui ne joint plus le service, ne passe pas inaperçue.

Les comptes existants gardent leur mot de passe s'il est court : la connexion n'applique pas la règle de longueur, et la norme interdit un changement sans preuve de compromission. Un mot de passe paru dans une fuite, lui, doit être changé à la connexion.

À chaque connexion par mot de passe dont les identifiants sont justes, le site cherche le mot de passe tapé dans la base publique des fuites, avec la même vérification que pour un mot de passe choisi. S'il y figure, la connexion n'aboutit pas, sans session ni jeton. Le site fait alors choisir un nouveau mot de passe sur l'écran de connexion, en renvoyant le login et le mot de passe actuel avec le nouveau ; le changement accepté a les effets d'un changement depuis le profil, puis le site connecte le lecteur avec le nouveau mot de passe. L'extension refuse la connexion et envoie sur le site.

La vérification est un écouteur des événements de connexion de Symfony, son point d'extension documenté : il relève le mot de passe tapé avant que Symfony ne l'efface en vérifiant les identifiants, puis le cherche après cette vérification, donc seulement pour un bon mot de passe. Le refus a sa propre réponse, que le site distingue d'un mauvais mot de passe.

Un mot de passe fuité tapé avec le bon login compte comme une connexion réussie pour la limite des tentatives ([0017](0017-limite-des-tentatives-de-connexion-par-compte.md)), et le changement compte chacun de ses essais dans cette même limite : il redemande le mot de passe actuel sans session ouverte.

## Conséquences
- L'API dépend d'un service extérieur pour cette vérification, et doit pouvoir le joindre depuis le serveur.
- Pendant une panne du service, un mot de passe fuité peut être accepté.
- Une connexion par mot de passe attend la réponse du service des fuites, avec le même délai court qu'au choix d'un mot de passe ; s'il ne répond pas, la connexion se fait sans vérification, et le journal de sécurité le note : un mot de passe fuité se connecte pendant la panne.
- Le service des fuites reçoit le début de l'empreinte de chaque mot de passe tapé avec le bon login, plus seulement des mots de passe choisis.
- La base des fuites recense des mots de passe, pas des comptes : un mot de passe utilisé par une autre personne et paru dans une fuite impose aussi le changement. Il est exposé de la même façon.
- Seuls les lecteurs qui tapent leur mot de passe sont vérifiés : une session qui se prolonge seule, sur le site ou dans l'extension, ne l'est pas.
- Une nouvelle action sans session, qui vérifie elle-même le login et le mot de passe actuel, avec le limiteur de la connexion.
- Inscription un peu plus exigeante : le site propose d'afficher le mot de passe tapé, et laisse les gestionnaires de mots de passe en générer un.

## Avantages et inconvénients des options
### 8 caractères
- Avantage : plus facile à retenir.
- Inconvénient : en dessous de la norme pour un compte protégé par le seul mot de passe.

### 15 caractères
- Avantage : suit la norme ; une phrase courte les atteint vite.
- Inconvénient : un peu plus exigeant à l'inscription.

### Aucune vérification des fuites
- Avantage : rien à faire, aucun service extérieur.
- Inconvénient : les mots de passe les plus essayés par les robots restent acceptés.

### Liste téléchargée sur le serveur
- Avantage : aucun appel extérieur à chaque choix de mot de passe.
- Inconvénient : un fichier de plusieurs gigaoctets à télécharger et à tenir à jour, une tâche de plus à surveiller.

### Have I Been Pwned en ligne
- Avantage : liste toujours à jour, contrainte standard de Symfony, rien n'est révélé du mot de passe.
- Inconvénient : dépend d'un service extérieur et de sa disponibilité.

### Refuser le mot de passe pendant une panne
- Avantage : aucun mot de passe fuité ne passe.
- Inconvénient : une panne du service bloque l'inscription et le changement de mot de passe.

### Accepter sans vérification pendant une panne
- Avantage : le site reste utilisable.
- Inconvénient : un mot de passe fuité peut passer pendant la panne ; atténué par la trace dans le journal.

### Avertir seulement
- Avantage : le plus simple ; le lecteur garde la main.
- Inconvénient : le lecteur peut ignorer l'avertissement indéfiniment, contrairement à ce qu'impose la norme.

### Refuser et passer par le mot de passe oublié
- Avantage : aucune nouvelle action : le lien existant suffit.
- Inconvénient : un compte sans adresse email n'a pas ce lien et serait bloqué ; un aller-retour par email pour un lecteur qui vient de prouver qu'il connaît son mot de passe.

### Choisir le nouveau mot de passe sur l'écran de connexion
- Avantage : suit la norme ; aucun lecteur bloqué ; rien à enregistrer sur le compte ; aucune session ouverte avec un mot de passe compromis.
- Inconvénient : une nouvelle action sans session, qui doit compter ses essais comme la connexion ; l'extension renvoie au site.

### Marque « mot de passe à changer » sur le compte
- Avantage : la règle pourrait s'appliquer aussi aux sessions déjà ouvertes.
- Inconvénient : une nouvelle donnée sur le compte, à garder lisible par la version précédente ; toutes les pages et l'extension devraient respecter la restriction ; une session serait ouverte avec un mot de passe compromis.

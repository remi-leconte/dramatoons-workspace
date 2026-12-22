# 0018. Changement imposé d'un mot de passe fuité, repéré à la connexion

- **État** : acceptée
- **Date** : 2026-12-22
- **Tickets** : [dramatoons-workspace#98](https://github.com/remi-leconte/dramatoons-workspace/issues/98), [dramatoons-api#238](https://github.com/remi-leconte/dramatoons-api/issues/238), [dramatoons-front#262](https://github.com/remi-leconte/dramatoons-front/issues/262), [dramatoons-workspace#175](https://github.com/remi-leconte/dramatoons-workspace/issues/175)

## Contexte
Les règles d'un nouveau mot de passe ([0009](0009-regles-d-un-nouveau-mot-de-passe.md)) refusent les mots de passe connus des fuites, mais seulement au moment où on en choisit un. Les comptes créés avant gardaient leur mot de passe, même paru dans une fuite ; la fiche 0009 avait laissé ce sujet de côté.

La norme du NIST ([SP 800-63B-4](https://pages.nist.gov/800-63-4/sp800-63b.html#passwordver), § 3.1.1.2) interdit d'imposer un changement régulier, mais impose un changement quand un mot de passe est compromis : « verifiers SHALL force a change if there is evidence that the authenticator has been compromised ». Elle ne dit pas comment repérer un mot de passe existant compromis. Le site n'en garde que l'empreinte : il ne connaît le mot de passe qu'au moment où le lecteur le tape.

## Critères du choix
- Suivre la norme : un mot de passe compromis doit être changé, pas seulement signalé.
- Aucun lecteur bloqué, même sans adresse email ([0014](0014-email-facultatif.md)), donc sans lien de mot de passe oublié.
- Ne rien enregistrer de plus sur le compte, pour pouvoir revenir à la version précédente sans perte ([0008](0008-retour-a-la-version-precedente.md)).
- Ne jamais empêcher une connexion parce que le service des fuites ne répond pas.
- Outils standard de Symfony.

## Options étudiées
- Avertir seulement, à chaque connexion, avec un lien vers le profil.
- Refuser la connexion et faire passer le lecteur par le lien de mot de passe oublié.
- Arrêter la connexion et faire choisir un nouveau mot de passe sur l'écran de connexion lui-même.
- Garder sur le compte une marque « mot de passe à changer », qui restreint la session ouverte jusqu'au changement.

## Décision
À chaque connexion par mot de passe dont les identifiants sont justes, le site cherche le mot de passe tapé dans la base publique des fuites, avec la même vérification que pour un mot de passe choisi (seul le début de son empreinte part). S'il y figure, la connexion n'aboutit pas, sans session ni jeton. Le site fait alors choisir un nouveau mot de passe sur l'écran de connexion, en renvoyant le login et le mot de passe actuel avec le nouveau ; le changement accepté a les effets d'un changement depuis le profil, puis le site connecte le lecteur avec le nouveau mot de passe. L'extension refuse la connexion et envoie sur le site.

La vérification est un écouteur des événements de connexion de Symfony, son point d'extension documenté : il relève le mot de passe tapé avant que Symfony ne l'efface en vérifiant les identifiants, puis le cherche après cette vérification, donc seulement pour un bon mot de passe. Le refus a sa propre réponse, que le site distingue d'un mauvais mot de passe.

Un mot de passe fuité tapé avec le bon login compte comme une connexion réussie pour la limite des tentatives ([0017](0017-limite-des-tentatives-de-connexion-par-compte.md)), et le changement compte chacun de ses essais dans cette même limite : il redemande le mot de passe actuel sans session ouverte.

Un mot de passe court qui n'a pas fuité n'impose rien : la norme interdit un changement sans preuve de compromission.

## Conséquences
- Une connexion par mot de passe attend la réponse du service des fuites, avec le même délai court qu'au choix d'un mot de passe ; s'il ne répond pas, la connexion se fait sans vérification, et le journal de sécurité le note.
- Le service des fuites reçoit le début de l'empreinte de chaque mot de passe tapé avec le bon login, plus seulement des mots de passe choisis.
- La base des fuites recense des mots de passe, pas des comptes : un mot de passe utilisé par une autre personne et paru dans une fuite impose aussi le changement. Il est exposé de la même façon.
- Seuls les lecteurs qui tapent leur mot de passe sont vérifiés : une session qui se prolonge seule, sur le site ou dans l'extension, ne l'est pas.
- Une nouvelle action sans session, qui vérifie elle-même le login et le mot de passe actuel, avec le limiteur de la connexion.

## Avantages et inconvénients des options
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

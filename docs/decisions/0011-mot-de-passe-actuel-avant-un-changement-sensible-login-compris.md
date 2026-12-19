# 0011. Redemander le mot de passe actuel avant un changement sensible du compte, login compris

- **État** : acceptée
- **Date** : 2026-12-19
- **Tickets** : [dramatoons-workspace#103](https://github.com/remi-leconte/dramatoons-workspace/issues/103), [dramatoons-api#208](https://github.com/remi-leconte/dramatoons-api/issues/208), [dramatoons-front#240](https://github.com/remi-leconte/dramatoons-front/issues/240), [dramatoons-workspace#105](https://github.com/remi-leconte/dramatoons-workspace/issues/105)
- **Remplace** : [0010](0010-mot-de-passe-actuel-avant-un-changement-sensible.md)

## Contexte
[0010](0010-mot-de-passe-actuel-avant-un-changement-sensible.md) demande le mot de passe actuel pour choisir un nouveau mot de passe, changer d'email ou supprimer son compte, mais pas pour changer de login, jugé sans risque pour l'accès au compte. Or le login sert à se connecter : une personne devant une session restée ouverte qui le change connaît le nouveau, le titulaire non. Comme le changement coupe toutes les sessions du compte, le titulaire se retrouve sans moyen de se connecter, tant qu'il ne retrouve pas son nouveau login.

Le guide de l'authentification de l'OWASP ([Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html#require-re-authentication-for-sensitive-features), « Require Re-authentication for Sensitive Features » et « Change Password Feature ») demande de vérifier à nouveau l'identité avant toute modification d'une information sensible du compte ; l'[ASVS 5.0](https://github.com/OWASP/ASVS/blob/master/5.0/en/0x15-V6-Authentication.md) (V6.2.3, et V7.5.1 du chapitre des sessions) nomme le mot de passe et l'email. Le login, identifiant de connexion, en fait partie au même titre. Ces sources ne nomment pas la suppression du compte, que des services comme GitHub protègent de la même façon ([sudo mode](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/sudo-mode)).

## Critères du choix
- Une session ouverte ne suffit pas à prendre le compte, à le supprimer, ni à empêcher son titulaire de se connecter.
- Le profil ne permet pas d'essayer des mots de passe sans limite.
- Outils standard de Symfony et d'API Platform.

## Options étudiées
Pour vérifier que c'est bien le titulaire :
- Le mot de passe actuel, par la contrainte standard de Symfony.
- Une confirmation par email.
- Une reconnexion complète avant le changement.
- Aucune vérification.

Pour les mots de passe actuels faux :
- Le même compteur que la connexion ([0004](0004-limite-des-tentatives-de-connexion.md)).
- Un compteur à part.
- Aucune limite.

Pour transmettre le mot de passe actuel à la suppression du compte :
- Une action de suppression à part, qui le reçoit.
- Le joindre à la demande de suppression habituelle.

Pour le changement de login :
- Le même mot de passe actuel que pour l'email et le mot de passe.
- Aucune vérification, comme dans [0010](0010-mot-de-passe-actuel-avant-un-changement-sensible.md).

## Décision
Le mot de passe actuel est demandé pour choisir un nouveau mot de passe, changer d'email, changer de login ou supprimer son compte, et vérifié par la contrainte standard de Symfony. Le lien de mot de passe oublié ne le demande pas ; un administrateur qui modifie le compte d'un autre non plus. Son propre login, comme son propre email, un administrateur le change depuis son profil.

Chaque mot de passe actuel essayé compte dans le compteur de la connexion, sous le login enregistré du compte, même quand la demande le change (un champ vide ne compte pas, rien n'étant essayé) : un robot qui a la session ne peut pas contourner la limite de la connexion par le profil, et un mot de passe juste remet le compteur à zéro comme une connexion réussie.

La suppression de son compte passe par une action à part, qui reçoit le mot de passe : la norme HTTP ([RFC 9110, § 9.3.5](https://www.rfc-editor.org/rfc/rfc9110.html#section-9.3.5)) ne donne aucun sens à des données jointes à une demande de suppression, et certains intermédiaires la refusent. La demande de suppression habituelle reste à l'administrateur, pour le compte d'un autre.

## Conséquences
- Le lecteur tape son mot de passe actuel pour ces quatre changements ; les gestionnaires de mots de passe le remplissent.
- Après trop de mots de passe actuels faux, les nouvelles connexions à ce compte depuis la même adresse sont bloquées aussi, le temps de la limite ; la session ouverte continue.
- Un administrateur change son propre login et son propre email, et supprime son propre compte, depuis son profil, comme tout le monde.

## Avantages et inconvénients des options
### Mot de passe actuel
- Avantage : demandé par l'OWASP, outil standard, rien à attendre.
- Inconvénient : ne protège pas d'une personne qui connaît déjà le mot de passe.

### Confirmation par email
- Avantage : prouve aussi l'accès à la boîte mail.
- Inconvénient : plus lente, et inutile pour changer d'email si la boîte est celle qu'on quitte.

### Reconnexion complète
- Avantage : même effet que le mot de passe actuel.
- Inconvénient : fait quitter la page en cours, sans protection de plus.

### Aucune vérification
- Avantage : rien à faire.
- Inconvénient : une session ouverte suffit à prendre ou supprimer le compte.

### Compteur commun avec la connexion
- Avantage : une seule limite pour un même compte, quelle que soit la porte.
- Inconvénient : des erreurs dans le profil bloquent un moment les nouvelles connexions du compte depuis cette adresse.

### Compteur à part
- Avantage : le profil ne bloque jamais la connexion.
- Inconvénient : deux portes, donc deux fois plus d'essais pour un robot.

### Aucune limite
- Avantage : rien à faire.
- Inconvénient : le profil devient un moyen d'essayer des mots de passe sans fin.

### Action de suppression à part
- Avantage : suit la norme HTTP ; la suppression d'un autre compte par un administrateur ne change pas.
- Inconvénient : une action de plus.

### Mot de passe joint à la demande de suppression
- Avantage : pas d'action de plus.
- Inconvénient : contraire à la norme HTTP, et refusé par certains intermédiaires.

### Mot de passe actuel pour le login
- Avantage : le titulaire ne peut plus être privé de connexion depuis une session restée ouverte ; une seule règle pour toutes les informations de connexion.
- Inconvénient : un champ de plus à remplir pour changer de login.

### Aucune vérification pour le login
- Avantage : changer de login reste immédiat.
- Inconvénient : une session ouverte suffit à empêcher le titulaire de se connecter.

# 0010. Redemander le mot de passe actuel avant un changement sensible du compte

- **État** : remplacée par [0011](0011-mot-de-passe-actuel-avant-un-changement-sensible-login-compris.md)
- **Date** : 2026-12-19
- **Tickets** : [dramatoons-workspace#9](https://github.com/remi-leconte/dramatoons-workspace/issues/9), [dramatoons-api#186](https://github.com/remi-leconte/dramatoons-api/issues/186), [dramatoons-front#225](https://github.com/remi-leconte/dramatoons-front/issues/225), [dramatoons-workspace#102](https://github.com/remi-leconte/dramatoons-workspace/issues/102)

## Contexte
Depuis le profil, une session ouverte suffisait pour choisir un nouveau mot de passe, changer d'email ou supprimer le compte. Une personne devant une session restée ouverte (un ordinateur partagé, par exemple) pouvait donc prendre le compte : en changeant le mot de passe, ou en mettant son email puis en demandant le lien de mot de passe oublié. Elle pouvait aussi supprimer le compte, ce qui ne s'annule pas.

Le guide de l'authentification de l'OWASP ([Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html#require-re-authentication-for-sensitive-features), « Require Re-authentication for Sensitive Features » et « Change Password Feature ») et l'[ASVS 5.0](https://github.com/OWASP/ASVS/blob/master/5.0/en/0x15-V6-Authentication.md) (V6.2.3, et V7.5.1 du chapitre des sessions) demandent le mot de passe actuel avant de changer le mot de passe ou l'email. Ils ne nomment pas la suppression du compte, que des services comme GitHub protègent de la même façon ([sudo mode](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/sudo-mode)).

## Critères du choix
- Une session ouverte ne suffit pas à prendre le compte ni à le supprimer.
- Le changement de login, sans risque pour l'accès au compte, reste simple.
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

## Décision
Le mot de passe actuel est demandé pour choisir un nouveau mot de passe, changer d'email ou supprimer son compte, et vérifié par la contrainte standard de Symfony. Le changement de login et le lien de mot de passe oublié ne le demandent pas ; un administrateur qui modifie le compte d'un autre non plus.

Chaque mot de passe actuel essayé compte dans le compteur de la connexion, sous le login du compte (un champ vide ne compte pas, rien n'étant essayé) : un robot qui a la session ne peut pas contourner la limite de la connexion par le profil, et un mot de passe juste remet le compteur à zéro comme une connexion réussie.

La suppression de son compte passe par une action à part, qui reçoit le mot de passe : la norme HTTP ([RFC 9110, § 9.3.5](https://www.rfc-editor.org/rfc/rfc9110.html#section-9.3.5)) ne donne aucun sens à des données jointes à une demande de suppression, et certains intermédiaires la refusent. La demande de suppression habituelle reste à l'administrateur, pour le compte d'un autre.

## Conséquences
- Le lecteur tape son mot de passe actuel pour ces trois changements ; les gestionnaires de mots de passe le remplissent.
- Après trop de mots de passe actuels faux, les nouvelles connexions à ce compte depuis la même adresse sont bloquées aussi, le temps de la limite ; la session ouverte continue.
- Un administrateur supprime son propre compte depuis son profil, comme tout le monde.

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

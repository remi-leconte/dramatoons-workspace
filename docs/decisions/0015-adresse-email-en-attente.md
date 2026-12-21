# 0015. L'adresse email en attente jusqu'à sa validation

- **État** : acceptée
- **Date** : 2026-12-21
- **Tickets** : préparation, [dramatoons-workspace#134](https://github.com/remi-leconte/dramatoons-workspace/issues/134), [dramatoons-api#221](https://github.com/remi-leconte/dramatoons-api/issues/221), [dramatoons-front#251](https://github.com/remi-leconte/dramatoons-front/issues/251), [dramatoons-workspace#139](https://github.com/remi-leconte/dramatoons-workspace/issues/139) ; adresse en attente, [dramatoons-workspace#135](https://github.com/remi-leconte/dramatoons-workspace/issues/135), [dramatoons-api#222](https://github.com/remi-leconte/dramatoons-api/issues/222), [dramatoons-front#252](https://github.com/remi-leconte/dramatoons-front/issues/252), [dramatoons-workspace#136](https://github.com/remi-leconte/dramatoons-workspace/issues/136) ; même réponse pour une adresse déjà utilisée, [dramatoons-workspace#118](https://github.com/remi-leconte/dramatoons-workspace/issues/118)

## Contexte
Une adresse saisie à l'inscription ou dans le profil devient aussitôt celle du compte, même jamais validée : elle reçoit le lien de mot de passe oublié. Changer d'adresse remplace aussitôt l'ancienne, sans la prévenir, et le compte perd sa validation.

Le site refuse aussi une adresse déjà utilisée par un autre compte, ce qui permet à n'importe qui de savoir qu'une adresse a un compte. La pratique de référence demande la même réponse dans les deux cas ([OWASP, messages d'erreur de l'authentification](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html#authentication-and-error-messages)). Or répondre « compte créé » sans en créer ne suffit pas : la personne qui teste une adresse peut ensuite essayer de s'y connecter, et l'échec trahirait l'adresse.

Pour un changement d'adresse, la même source recommande de garder la nouvelle adresse comme un changement en attente, de ne l'appliquer qu'après confirmation par un lien envoyé à cette adresse, et de prévenir l'ancienne ([OWASP, changer l'adresse email d'un compte](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html#changing-a-users-registered-email-address)).

## Critères du choix
- Qu'une adresse ne reçoive rien d'un compte tant que son titulaire n'a pas prouvé qu'elle est à lui.
- Qu'un changement d'adresse ne fasse perdre ni l'ancienne adresse, ni la validation du compte, avant que la nouvelle soit validée.
- Pouvoir répondre de la même façon qu'une adresse ait un compte ou non, connexion comprise.
- Garder l'email facultatif ([0014](0014-email-facultatif.md)).

## Options étudiées
- Enregistrement immédiat de l'adresse saisie (fonctionnement d'avant).
- Adresse en attente jusqu'à sa validation.
- Connexion autorisée seulement après la validation de l'adresse.

## Décision
Adresse en attente jusqu'à sa validation, à l'inscription comme dans le profil : l'adresse du compte n'est jamais qu'une adresse validée. Une adresse saisie est gardée à part, reçoit le lien de validation, et ne devient l'adresse du compte qu'à l'ouverture de ce lien ; jusque-là, l'ancienne adresse reste celle du compte. À l'inscription, le compte est donc vraiment créé, avec l'adresse en attente : sa connexion réussit, que l'adresse ait déjà un compte ou non, et ne révèle rien.

La connexion après validation est écartée : un compte sans email ne pourrait jamais se connecter, ce qui contredit [0014](0014-email-facultatif.md).

## Conséquences
- Une adresse jamais validée ne sert plus à récupérer un mot de passe oublié ; les comptes dont l'adresse n'est pas validée au moment du passage la voient mise en attente.
- L'adresse du compte reste unique ([0014](0014-email-facultatif.md)) ; une adresse en attente ne l'est pas, puisque plusieurs comptes peuvent l'attendre. La première validée l'emporte, les suivantes sont refusées.
- Une adresse déjà utilisée par un autre compte peut être mise en attente comme une autre : c'est ce qui permet de répondre de la même façon, sans jamais lui envoyer de lien.
- Livraison en deux versions ([0008](0008-retour-a-la-version-precedente.md)) : la première sait afficher, revalider et valider une adresse en attente sans en créer ; la seconde commence à en créer. Revenir de la seconde à la première ne fait perdre aucune adresse saisie.

## Avantages et inconvénients des options
### Enregistrement immédiat
- Avantage : simple ; l'adresse saisie sert tout de suite, même non validée.
- Inconvénient : une adresse mal tapée ou tapée par quelqu'un d'autre reçoit les emails du compte ; un changement d'adresse fait perdre l'ancienne et la validation ; refuser une adresse déjà utilisée révèle qu'elle a un compte.

### Adresse en attente
- Avantage : pratique de référence ; rien ne part vers une adresse non prouvée ; permet la même réponse pour une adresse déjà utilisée.
- Inconvénient : un lecteur qui ne valide pas son adresse ne peut pas récupérer son mot de passe ; une donnée de plus par compte, et deux versions pour la livrer.

### Connexion après validation
- Avantage : l'adresse saisie reste la seule, sans donnée en plus ; aucun compte non validé ne se connecte, donc la connexion ne révèle rien.
- Inconvénient : incompatible avec l'email facultatif, et oblige chaque nouveau lecteur à ouvrir un email avant sa première connexion.

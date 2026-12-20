# 0013. L'email validé, un droit à part et non un rôle

- **État** : acceptée
- **Date** : 2026-12-20
- **Tickets** : [dramatoons-workspace#120](https://github.com/remi-leconte/dramatoons-workspace/issues/120), [dramatoons-api#214](https://github.com/remi-leconte/dramatoons-api/issues/214), [dramatoons-front#244](https://github.com/remi-leconte/dramatoons-front/issues/244), [dramatoons-workspace#124](https://github.com/remi-leconte/dramatoons-workspace/issues/124)

## Contexte
Un lien de validation était envoyé à l'inscription et à chaque changement d'email, mais une adresse non validée n'empêchait rien : n'importe qui pouvait créer des webtoons avec l'adresse d'un tiers, et un modérateur ou un administrateur gardait toute l'administration. Créer, modifier ou supprimer un webtoon, et accéder à l'administration, demandent désormais un email validé (règles métier, « vérification de l'email » 3), pour que chaque contributeur ait une adresse réelle où récupérer son mot de passe.

Le site ferme les sessions d'un compte dont le rôle change ([0012](0012-coupure-des-sessions-et-mise-a-jour-de-la-protection.md)). Symfony relit le compte à chaque requête du site ([documentation de la sécurité](https://symfony.com/doc/current/security.html#understanding-how-users-are-refreshed-from-the-session)) : une information qui n'entre pas dans cette comparaison change donc les droits aussitôt, sans fermer la session.

## Critères du choix
- Une adresse validée compte aussitôt, sans reconnexion.
- Le rôle reste affiché tel quel : un modérateur sans email validé est toujours modérateur.
- La connexion, la lecture et les suivis restent ouverts sans email validé.
- Un seul droit à utiliser pour tout contrôle d'administration, qui comprend l'email validé.
- Outils standard de Symfony.

## Options étudiées
- Un droit à part, vérifié à chaque requête par un voter, à côté du rôle.
- Le rôle de modérateur ou d'administrateur retiré tant que l'email n'est pas validé.
- La connexion refusée à un compte dont l'email n'est pas validé.

## Décision
Un droit à part, donné par un voter, la façon que Symfony recommande pour une règle d'accès réutilisée à plusieurs endroits ([Voters](https://symfony.com/doc/current/security/voters.html)) : « email validé » pour créer un webtoon, et « rôle et email validé » pour chaque contrôle d'administration, qui ne vérifie jamais le rôle seul. Le droit de modifier un webtoon demande aussi l'email validé, au créateur comme au modérateur.

Le rôle ne change pas : le retirer tant que l'email n'est pas validé changerait le rôle au moment de la validation, et fermerait donc la session du lecteur, alors que la validation doit compter sans reconnexion. Refuser la connexion bloquerait aussi la lecture et les suivis, que la règle laisse ouverts.

## Conséquences
- Une validation compte dès la requête suivante, pour le site comme pour l'extension.
- Le site affiche toujours les commandes que le lecteur aurait avec un email validé, et le mène au profil ; il apprend l'état de l'email avec la session, et le relit après une validation et à l'ouverture du profil.
- Tout nouveau contrôle d'administration passe par le droit « rôle et email validé » : rien ne l'impose automatiquement, la règle est écrite dans la documentation de l'API pour les développeurs.
- Les comptes qui n'ont jamais validé leur email, le premier administrateur compris, sont limités jusqu'à la validation.

## Avantages et inconvénients des options
### Droit à part
- Avantage : validation prise en compte aussitôt, rôle inchangé, lecture et suivis ouverts.
- Inconvénient : chaque contrôle d'administration doit utiliser ce droit plutôt que le rôle.

### Rôle retiré
- Avantage : les contrôles existants, par rôle, n'auraient pas changé.
- Inconvénient : la validation fermerait la session, et le rôle affiché ne serait plus le vrai.

### Connexion refusée
- Avantage : un seul contrôle, à la connexion.
- Inconvénient : bloque aussi la lecture et les suivis, et empêche de redemander le lien depuis le profil.

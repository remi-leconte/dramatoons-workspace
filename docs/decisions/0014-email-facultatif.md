# 0014. L'email facultatif, unique quand il est donné

- **État** : acceptée
- **Date** : 2026-12-20
- **Tickets** : préparation, [dramatoons-workspace#131](https://github.com/remi-leconte/dramatoons-workspace/issues/131), [dramatoons-api#216](https://github.com/remi-leconte/dramatoons-api/issues/216), [dramatoons-front#246](https://github.com/remi-leconte/dramatoons-front/issues/246), [dramatoons-workspace#132](https://github.com/remi-leconte/dramatoons-workspace/issues/132) ; email facultatif, [dramatoons-workspace#6](https://github.com/remi-leconte/dramatoons-workspace/issues/6), [dramatoons-api#218](https://github.com/remi-leconte/dramatoons-api/issues/218), [dramatoons-front#248](https://github.com/remi-leconte/dramatoons-front/issues/248), [dramatoons-workspace#129](https://github.com/remi-leconte/dramatoons-workspace/issues/129)

## Contexte
L'email était obligatoire à l'inscription et ne pouvait pas être retiré. Or le RGPD demande de ne collecter que les données nécessaires ([article 5, « minimisation des données »](https://eur-lex.europa.eu/legal-content/FR/TXT/?uri=CELEX:32016R0679)), et un compte qui ne fait que lire et suivre des webtoons n'a pas besoin d'adresse.

La norme d'identité numérique du NIST attend au contraire qu'un compte ait au moins une adresse validée, par laquelle joindre son titulaire au sujet de son compte ([NIST SP 800-63A-4, § 2.1](https://pages.nist.gov/800-63-4/sp800-63a.html)). Sur Dramatoons, cette adresse sert à récupérer un mot de passe oublié. Depuis [0013](0013-email-valide-droit-a-part.md), elle est aussi exigée, validée, pour créer, modifier ou supprimer un webtoon et pour accéder à l'administration.

L'unicité de l'email n'était vérifiée que par l'application, au moment de l'enregistrement : Symfony précise que cette vérification ne protège pas de deux enregistrements simultanés, et son exemple déclare aussi la colonne unique en base ([UniqueEntity](https://symfony.com/doc/current/reference/constraints/UniqueEntity.html)).

## Critères du choix
- Ne demander que ce qui est nécessaire pour lire et suivre des webtoons.
- Garder une adresse validée pour tout compte qui contribue (webtoons, administration).
- Prévenir le lecteur de ce qu'il perd sans adresse, avant qu'il la retire ou s'en passe.
- Aucune adresse partagée par deux comptes, même en cas d'inscriptions simultanées.

## Options étudiées
- Email obligatoire, comme le demande la norme.
- Email facultatif, avec un avertissement à l'inscription et dans le profil.
- Email facultatif, avec un autre moyen de récupérer le compte (codes de secours à garder).

## Décision
Email facultatif, avec un avertissement à l'inscription et dès que le champ change dans le profil : c'est un écart assumé avec la norme, limité aux comptes qui ne font que lire et suivre, puisque contribuer demande toujours une adresse validée ([0013](0013-email-valide-droit-a-part.md)). Retirer son adresse remet le compte à « non validé », comme un changement d'adresse.

L'email reste unique quand il est donné, et la base l'impose désormais par un index unique, qui laisse plusieurs comptes sans adresse.

Un autre moyen de récupération n'est pas mis en place pour l'instant : il ajouterait un mécanisme à garder sûr, pour un besoin qui n'est pas encore apparu.

## Conséquences
- Un compte sans adresse, ou avec une adresse erronée, ne peut pas récupérer son mot de passe oublié, ni ne pourra recevoir les futurs emails d'alerte sur son compte ; le site l'en avertit.
- Une inscription sans email n'envoie aucun lien de validation.
- De deux enregistrements simultanés avec la même adresse, la base refuse le second, qui reçoit une réponse « conflit ».
- Le changement est livré en deux versions ([0008](0008-retour-a-la-version-precedente.md)) : la première sait déjà afficher et modifier un compte sans email, et impose l'unicité en base ; la seconde rend l'email facultatif. Revenir de la seconde à la première ne gêne donc aucun compte.

## Avantages et inconvénients des options
### Email obligatoire
- Avantage : suit la norme ; tout compte peut récupérer son mot de passe.
- Inconvénient : demande une donnée inutile à qui ne fait que lire.

### Email facultatif avec avertissement
- Avantage : ne demande que le nécessaire ; contribuer exige toujours une adresse validée.
- Inconvénient : un compte sans adresse, ou avec une adresse erronée, qui oublie son mot de passe est perdu.

### Email facultatif avec codes de secours
- Avantage : un compte sans adresse peut être récupéré.
- Inconvénient : un mécanisme de plus à protéger, et des codes que le lecteur doit garder.

---
name: regles-metier
description: Règles métier de Dramatoons (droits, visibilité, publication des webtoons, suivis, rôles utilisateur/modo/admin, extension navigateur, mesure de la fréquentation). À charger avant de concevoir, modifier, tester ou relire du code qui touche à un comportement décrit par une règle métier (par exemple un droit d'accès, la visibilité, ce que la mesure de la fréquentation compte), ou pour répondre à une question sur un tel comportement (par exemple ce que tel rôle peut voir ou faire).
---

# Règles métier de Dramatoons

Ne lire que le fichier correspondant au sujet de la tâche. Quand une règle renvoie à un autre fichier, le lire aussi avant de l'appliquer.

| Sujet | Fichier |
| --- | --- |
| Webtoons : création, visibilité (bibliothèque, catalogue, recherche, administration), publication, modification/suppression, couverture (envoi, retrait et blocage à la demande d'un ayant droit), suivis | [webtoons.md](webtoons.md) |
| Utilisateurs : comptes, rôles, données visibles | [utilisateurs.md](utilisateurs.md) |
| Connexion : tentatives (limites, blocage, messages), refus d'un compte désactivé, changement imposé d'un mot de passe fuité, sessions fermées quand la protection des mots de passe est renforcée | [connexion.md](connexion.md) |
| Nom d'utilisateur : longueur et caractères permis, login libéré, compte « Utilisateur supprimé » | [nom-utilisateur.md](nom-utilisateur.md) |
| Adresse email : adresses acceptées, refus d'une adresse mal écrite | [adresse-email.md](adresse-email.md) |
| Alertes par email après un nouveau mot de passe ou un nouveau login | [alertes.md](alertes.md) |
| Limites des emails : liens de validation, mot de passe oublié, email de tentative, changements du compte, inscriptions par adresse internet, plafond et ordre d'envoi, emails du serveur | [limites-emails.md](limites-emails.md) |
| Administration des utilisateurs | [administration-utilisateurs.md](administration-utilisateurs.md) |
| Extension navigateur | [extension.md](extension.md) |
| Mesure de la fréquentation : ce qui est compté, ce qui ne l'est pas, refus | [frequentation.md](frequentation.md) |

Ces règles décrivent le comportement attendu, pas forcément celui du code actuel. En cas d'écart entre une règle et le code, le signaler à l'utilisateur plutôt que de supposer que l'un ou l'autre a raison.

# Fiches de décision d'architecture

Chaque fiche garde la trace d'un choix d'architecture du projet : pourquoi il a été fait, quelles options ont été écartées, et ce qu'il entraîne. Le format suit [MADR](https://adr.github.io/madr/) (Markdown Architecture Decision Records), en français.

## Quand écrire une fiche
Un choix d'architecture est un choix entre plusieurs options raisonnables qui touche plusieurs parties du projet, la sécurité, les données ou la livraison, ou qui serait coûteux à défaire. Le ticket qui fait un tel choix ajoute sa fiche ; un ticket qui n'en fait pas n'en ajoute pas.

## Règles
- Une fiche par décision, dans ce dossier, nommée `NNNN-titre-court.md` : numéro à quatre chiffres, jamais réutilisé, puis le titre en minuscules, séparé par des tirets.
- **État** : `proposée` (encore en discussion), `acceptée`, ou `remplacée par NNNN`. Une fiche écrite dans un ticket validé est `acceptée`.
- Une fiche acceptée ne se réécrit pas. Quand une décision change, une nouvelle fiche la remplace et renvoie à l'ancienne ; l'ancienne ne change que d'état, avec le lien vers la nouvelle. Seule une fiche `proposée` se modifie, à la note datée près (ci-dessous).
- Une erreur de fait dans une fiche acceptée, qui ne change pas la décision, se corrige par une note datée dans sa section « Notes », en fin de fiche, avec le lien vers le ticket ; le texte d'origine ne change pas. Une note ne change jamais la décision : c'est le rôle d'une nouvelle fiche.
- **Date** : celle de la décision. Pour une décision prise avant ce dossier, la date d'origine, et le renvoi au ticket qui l'a introduite quand il existe.
- **Options** : une option écartée dont on ne retrouve pas la trace est notée « non documentée », jamais reconstituée après coup.
- Ce dossier est public : aucune information sur le serveur réel (adresse, port, nom de dossier ou de compte), aucun réglage de sécurité précis (durée, seuil, restriction), aucun secret. Une fiche dit le principe d'un choix, pas son dispositif.

## Trame
```markdown
# NNNN. Titre de la décision

- **État** : acceptée (ou `proposée`, ou `remplacée par [NNNN](NNNN-titre-court.md)`)
- **Date** : AAAA-MM-JJ
- **Tickets** : liens vers les tickets qui ont introduit la décision
- **Remplace** : [NNNN](NNNN-titre-court.md) (ligne retirée si la fiche ne remplace rien)

## Contexte
Le problème à résoudre et la situation au moment du choix.

## Critères du choix
- Ce qui comptait pour décider.

## Options étudiées
- Option A
- Option B (ou « non documentée »)

## Décision
L'option retenue, et pourquoi au regard des critères.

## Conséquences
- Ce que le choix entraîne, en bien comme en contraintes.

## Avantages et inconvénients des options
### Option A
- Avantage : …
- Inconvénient : …

## Notes
- **AAAA-MM-JJ** (lien vers le ticket) : erreur de fait corrigée (section ajoutée seulement quand il y en a une).
```

## Fiches
| N° | Décision | État |
| --- | --- | --- |
| [0000](0000-fiches-de-decision.md) | Tenir des fiches de décision d'architecture | acceptée |
| [0001](0001-livraison-par-version.md) | Livraison par version, recettée avant la production | acceptée |
| [0002](0002-relecture-ia-des-pr.md) | Relecture IA de chaque pull request dans GitHub Actions | acceptée |
| [0003](0003-sessions-du-site-et-de-l-extension.md) | Session du site par cookie protégé, session de l'extension par jetons renouvelés | acceptée |
| [0004](0004-limite-des-tentatives-de-connexion.md) | Limite des tentatives de connexion, commune au site et à l'extension | remplacée par [0017](0017-limite-des-tentatives-de-connexion-par-compte.md) |
| [0005](0005-recette-reservee-aux-appareils-autorises.md) | Recette réservée aux appareils autorisés par VPN, plutôt que protégée par mot de passe | acceptée |
| [0006](0006-depots-et-workspace-commun.md) | Un dépôt par partie, et un workspace commun | acceptée |
| [0007](0007-coupure-des-sessions-d-un-compte.md) | Couper toutes les sessions d'un compte | remplacée par [0012](0012-coupure-des-sessions-et-mise-a-jour-de-la-protection.md) |
| [0008](0008-retour-a-la-version-precedente.md) | Pouvoir toujours remettre la version précédente | acceptée |
| [0009](0009-regles-d-un-nouveau-mot-de-passe.md) | Règles d'un nouveau mot de passe : longueur, et refus des mots de passe fuités | remplacée par [0018](0018-regles-des-mots-de-passe-et-changement-impose.md) |
| [0010](0010-mot-de-passe-actuel-avant-un-changement-sensible.md) | Redemander le mot de passe actuel avant un changement sensible du compte | remplacée par [0011](0011-mot-de-passe-actuel-avant-un-changement-sensible-login-compris.md) |
| [0011](0011-mot-de-passe-actuel-avant-un-changement-sensible-login-compris.md) | Redemander le mot de passe actuel avant un changement sensible du compte, login compris | acceptée |
| [0012](0012-coupure-des-sessions-et-mise-a-jour-de-la-protection.md) | Couper toutes les sessions d'un compte, et mettre à jour la protection des mots de passe à la connexion | acceptée |
| [0013](0013-email-valide-droit-a-part.md) | L'email validé, un droit à part et non un rôle | acceptée |
| [0014](0014-email-facultatif.md) | L'email facultatif, unique quand il est donné | acceptée |
| [0015](0015-adresse-email-en-attente.md) | L'adresse email en attente jusqu'à sa validation | acceptée |
| [0016](0016-envoi-des-emails-en-arriere-plan.md) | L'envoi des emails en arrière-plan | acceptée |
| [0017](0017-limite-des-tentatives-de-connexion-par-compte.md) | Limite des tentatives de connexion, par adresse et par compte | acceptée |
| [0018](0018-regles-des-mots-de-passe-et-changement-impose.md) | Règles d'un nouveau mot de passe, et changement imposé d'un mot de passe fuité repéré à la connexion | acceptée |
| [0019](0019-surveillance-des-failles-hors-des-pr.md) | Surveillance des failles des composants, hors des contrôles des tickets et sans rien bloquer | acceptée |
| [0020](0020-limites-contre-l-envoi-massif-d-emails.md) | Limites contre l'envoi massif d'emails : par adresse email, par adresse internet, pour tout le site, et plafond de l'envoi | acceptée |
| [0021](0021-file-des-liens-et-limites-des-autres-emails.md) | File des liens lue en premier, limites pour tout le site du mot de passe oublié et de l'email de tentative, limite des changements par compte | remplacée par [0036](0036-changement-impose-dans-la-limite-des-changements.md) |
| [0022](0022-actions-epinglees-sur-un-commit.md) | Actions des workflows épinglées sur un commit, avec le réglage qui l'exige | acceptée |
| [0023](0023-production-par-l-empreinte-recettee.md) | Images déployées par leur empreinte, la production reprenant celle notée par le serveur en recette | acceptée |
| [0024](0024-relecture-locale-avant-l-envoi.md) | Relecture locale par des agents indépendants, et contrôles automatiques, avant l'envoi en relecture IA | remplacée par [0034](0034-regle-unique-des-relectures-independantes.md) |
| [0025](0025-https-impose-et-politique-de-contenu.md) | HTTPS imposé au navigateur par le proxy, sans préchargement, et politique de contenu envoyée par le site | acceptée |
| [0026](0026-deconnexion-de-l-extension.md) | Déconnexion de l'extension : clé renouvelée, puis révoquée sur l'API | acceptée |
| [0027](0027-relecture-de-la-proposition.md) | Relecture de la proposition d'un ticket à risque par un agent indépendant, avant le développement | remplacée par [0034](0034-regle-unique-des-relectures-independantes.md) |
| [0028](0028-pare-feu-sur-le-serveur.md) | Pare-feu sur le serveur, fermé par défaut | acceptée |
| [0029](0029-mises-a-jour-du-serveur.md) | Mises à jour du système du serveur installées automatiquement, avec redémarrage de nuit | acceptée |
| [0030](0030-surveillance-depuis-l-exterieur.md) | Surveillance du site et du serveur depuis l'extérieur, par deux services | acceptée |
| [0031](0031-journaux-dans-le-journal-du-systeme.md) | Journaux du site dans le journal du système, limités en taille et en durée | acceptée |
| [0032](0032-code-des-liens-apres-le-diese.md) | Code des liens reçus par email après un « # », jamais envoyé avec l'adresse de la page | acceptée |
| [0033](0033-un-deploiement-a-la-fois.md) | Un seul déploiement à la fois sur le serveur, quels que soient la partie et l'environnement | acceptée |
| [0034](0034-regle-unique-des-relectures-independantes.md) | Une règle unique pour les relectures indépendantes d'un ticket : proposition, travail et corrections | remplacée par [0037](0037-relectures-sans-la-suite-d-une-erreur-geree.md) |
| [0035](0035-suivi-des-erreurs-installe-par-le-projet.md) | Suivi des erreurs par GlitchTip, installé par le projet | acceptée |
| [0036](0036-changement-impose-dans-la-limite-des-changements.md) | File des liens lue en premier, limites pour tout le site du mot de passe oublié et de l'email de tentative, limite des changements par compte, changement imposé d'un mot de passe fuité compris | acceptée |
| [0037](0037-relectures-sans-la-suite-d-une-erreur-geree.md) | Une règle unique pour les relectures indépendantes d'un ticket, sans la suite d'une erreur gérée | remplacée par [0038](0038-limites-de-reflexion-et-definition-d-une-remarque.md) |
| [0038](0038-limites-de-reflexion-et-definition-d-une-remarque.md) | Une règle unique pour les relectures indépendantes d'un ticket, avec les limites de réflexion et la définition d'une remarque | acceptée |
| [0039](0039-couverture-bloquee-sur-le-webtoon.md) | Couverture retirée à la demande d'un ayant droit : bloquée sur le webtoon, plutôt qu'une image interdite | acceptée |
| [0040](0040-mesure-de-la-frequentation.md) | Mesure de la fréquentation par GoatCounter, installé par le projet, avec les visites et les contenus séparés | acceptée |

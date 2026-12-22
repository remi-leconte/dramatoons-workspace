# 0009. Règles d'un nouveau mot de passe : longueur, et refus des mots de passe fuités

- **État** : remplacée par [0018](0018-regles-des-mots-de-passe-et-changement-impose.md)
- **Date** : 2026-12-18
- **Tickets** : [dramatoons-workspace#2](https://github.com/remi-leconte/dramatoons-workspace/issues/2), [dramatoons-api#176](https://github.com/remi-leconte/dramatoons-api/issues/176), [dramatoons-front#219](https://github.com/remi-leconte/dramatoons-front/issues/219), [dramatoons-workspace#94](https://github.com/remi-leconte/dramatoons-workspace/issues/94)

## Contexte
Une longueur minimale de 6 caractères ne s'appliquait qu'au lien de mot de passe oublié : à l'inscription et dans le profil, un seul caractère suffisait, et un mot de passe très courant ou déjà paru dans une fuite de données était accepté partout. Le mot de passe est la seule protection d'un compte Dramatoons : il n'y a pas de double authentification.

La norme du NIST ([SP 800-63B-4](https://pages.nist.gov/800-63-4/sp800-63b.html#passwordver), § 3.1.1.2) et l'[OWASP](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html) demandent au moins 15 caractères pour un mot de passe qui est la seule protection du compte (8 s'il s'accompagne d'un second facteur), d'accepter au moins 64 caractères, les espaces et tous les caractères, de refuser les mots de passe connus des fuites, et d'interdire toute règle de composition (chiffres, majuscules, symboles imposés).

## Critères du choix
- Suivre la norme pour un compte protégé par le seul mot de passe.
- Laisser choisir une phrase de passe, et utiliser un gestionnaire de mots de passe.
- Ne jamais envoyer le mot de passe, ni rien qui permette de le retrouver, à un service extérieur.
- Une panne d'un service extérieur ne bloque ni l'inscription ni le changement de mot de passe.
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

## Décision
15 à 1 000 caractères, comptés en caractères et non en octets, sans autre règle de composition, et refus d'un mot de passe connu de Have I Been Pwned, à l'inscription, dans le profil et par le lien de mot de passe oublié. Le site vérifie la longueur avant l'envoi ; l'API applique les deux règles dans tous les cas. Le maximum, bien au-delà des 64 caractères demandés, évite que le calcul de l'empreinte du mot de passe, qui a sa propre limite en octets, ne produise une erreur du site au lieu d'un message.

La base est interrogée par la contrainte standard de Symfony, par k-anonymat : seul le début de l'empreinte du mot de passe part, et le service renvoie toutes les empreintes qui commencent ainsi, avec des lignes de remplissage ; la comparaison se fait sur le serveur de Dramatoons. L'appel a un délai court. S'il échoue ou dépasse ce délai, le mot de passe est accepté sans cette vérification et l'API le note dans son journal de sécurité, pour qu'une panne durable, ou un serveur qui ne joint plus le service, ne passe pas inaperçue.

Les comptes existants gardent leur mot de passe, même court ou fuité : la connexion n'applique pas ces règles.

## Conséquences
- L'API dépend d'un service extérieur pour cette vérification, et doit pouvoir le joindre depuis le serveur.
- Pendant une panne du service, un mot de passe fuité peut être accepté.
- Les mots de passe existants, choisis sous les anciennes règles, restent valables : les avertir de leur fuite est un sujet à part.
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

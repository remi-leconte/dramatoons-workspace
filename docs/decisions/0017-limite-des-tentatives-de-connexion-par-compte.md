# 0017. Limite des tentatives de connexion, par adresse et par compte

- **État** : acceptée
- **Date** : 2026-12-21
- **Tickets** : [dramatoons-workspace#109](https://github.com/remi-leconte/dramatoons-workspace/issues/109), [dramatoons-api#228](https://github.com/remi-leconte/dramatoons-api/issues/228), [dramatoons-front#256](https://github.com/remi-leconte/dramatoons-front/issues/256), [dramatoons-browser-extension#30](https://github.com/remi-leconte/dramatoons-browser-extension/issues/30), [dramatoons-workspace#147](https://github.com/remi-leconte/dramatoons-workspace/issues/147)
- **Remplace** : [0004](0004-limite-des-tentatives-de-connexion.md)

## Contexte
La limite des tentatives de connexion ([0004](0004-limite-des-tentatives-de-connexion.md)) comptait les échecs par adresse : sur un même login depuis une même adresse, et depuis une même adresse tous logins confondus. Un robot qui dispose de nombreuses adresses retrouvait donc des essais sur un même compte à chaque nouvelle adresse, sans jamais être bloqué.

Les références sur l'authentification demandent de limiter les échecs par compte, quelle que soit l'adresse : le guide de l'[OWASP](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html#account-lockout) et la norme du [NIST](https://pages.nist.gov/800-63-4/sp800-63b.html#throttle) (§ 3.2.2). Les deux préviennent du risque inverse : un compteur par compte permet à n'importe qui de bloquer le compte d'un autre en tapant exprès de faux mots de passe. L'OWASP donne comme parade de garder le mot de passe oublié utilisable pendant un blocage ; le NIST conseille une attente qui s'allonge plutôt qu'un verrouillage définitif.

Les nouveaux mots de passe suivent les règles de [0009](0009-regles-d-un-nouveau-mot-de-passe.md) et ne se devinent pas, même par beaucoup d'adresses ; les comptes plus anciens ont pu garder un mot de passe court.

## Critères du choix
- Empêcher un robot d'essayer des milliers de mots de passe sur un compte, même depuis de nombreuses adresses, sans gêner un lecteur qui se trompe quelques fois.
- Limiter ce qu'un tiers peut faire en bloquant exprès un compte.
- Un robot ne gagne pas d'essais en passant d'une porte de connexion à l'autre.
- Une session déjà ouverte n'est jamais touchée par la limite.
- Outil standard de Symfony.

## Options étudiées
- Compter seulement par adresse (situation d'avant, [0004](0004-limite-des-tentatives-de-connexion.md)).
- Retirer l'adresse du compteur par login : le même seuil, court, mais toutes adresses confondues.
- Ajouter aux deux compteurs par adresse un compteur par compte, à seuil large et sur une période longue.
- Verrouillage définitif du compte, CAPTCHA : non retenus pour ce ticket.

Pour lire l'adresse réelle du lecteur derrière le proxy du serveur (inchangé depuis [0004](0004-limite-des-tentatives-de-connexion.md)) :
- Lecture par le serveur web de l'API, à l'entrée, dans l'en-tête ajouté par le proxy.
- Autres façons : non documentée.

## Décision
La limite de Symfony, avec un seul limiteur partagé par la connexion du site et celle de l'extension, qui compte trois choses : les échecs sur un même login depuis une même adresse, les échecs depuis une même adresse tous logins confondus, et les échecs sur un même login toutes adresses confondues. Les deux premiers compteurs arrêtent vite un robot isolé ; le troisième, à seuil large et sur une période longue, arrête celui qui change d'adresse. Au-delà d'un seuil, les essais suivants sont refusés, même avec le bon mot de passe, et le blocage se lève seul ; aucun compte n'est verrouillé définitivement. Une connexion réussie remet à zéro les compteurs de son login. Un login inconnu est compté et bloqué comme un autre, pour que le blocage ne dise pas si un compte existe.

Un nouveau mot de passe choisi par le lien de mot de passe oublié remet à zéro le compteur de son compte : c'est la parade de l'OWASP contre un blocage posé par un tiers.

Le refus a sa propre réponse (trop de requêtes, avec le temps d'attente), que le site et l'extension traduisent par un message qui donne ce temps.

Le troisième compteur passe par le point d'extension documenté de Symfony (un limiteur de connexion personnalisé) : le limiteur standard associe toujours le login et l'adresse, et aucun réglage ne permet de retirer l'adresse.

Symfony applique cette limite à toute authentification de son pare-feu, pas seulement à la connexion par mot de passe : chaque requête de l'extension et la reconnexion du site par « se souvenir de moi » auraient été comptées, et bloquées pendant un blocage. Les deux connexions par mot de passe ont donc chacune leur pare-feu, comme le montre la documentation du bundle de jetons (Lexik), et seules elles sont limitées.

L'adresse du lecteur est lue à l'entrée de l'API, par son serveur web, dans l'en-tête ajouté par le proxy du serveur, seul proxy de confiance ; une adresse fournie par le client lui-même est ignorée. La limite générale du nombre de requêtes compte ainsi chaque lecteur à part, et Symfony reçoit directement la bonne adresse.

## Conséquences
- Quelqu'un qui connaît le login d'un lecteur peut, en tapant exprès de faux mots de passe, l'empêcher de se connecter sur un nouvel appareil et de vérifier son mot de passe dans le profil, le temps du blocage, et recommencer ensuite. Ses sessions déjà ouvertes continuent, et il se débloque par le lien de mot de passe oublié ; un compte sans adresse email ([0014](0014-email-facultatif.md)) n'a pas ce lien et attend la fin du blocage.
- Un robot qui dispose de nombreuses adresses garde quelques essais par période sur un compte, au lieu d'essais sans limite.
- Un robot qui essaie un seul mot de passe déjà fuité sur un grand nombre de comptes n'est arrêté par aucun compteur : seuls le refus des mots de passe fuités et une double authentification s'y opposent.
- Comme le fait Symfony, un essai refusé pendant un blocage compte aussi : un lecteur qui insiste allonge un peu son attente.
- Le limiteur de Symfony est complété par une petite classe du projet, qui reprend sa façon de regrouper les écritures d'un login.
- Les compteurs sont rangés dans le cache partagé, et un verrou empêche des essais simultanés de lire le même compteur. Sous forte pression mémoire, le cache peut oublier un compteur : un robot regagne alors quelques essais avant la fin du délai.
- Des lecteurs qui partagent une même connexion internet (box, réseau d'entreprise, accès mobile) partagent aussi la limite par adresse.
- La lecture de l'adresse dépend du proxy du serveur : il doit ajouter l'adresse du client dans l'en-tête attendu, et l'API doit rester derrière lui.
- Deux pare-feux de plus dans la configuration de l'API, à garder alignés sur la session du site ([0003](0003-sessions-du-site-et-de-l-extension.md)).

## Avantages et inconvénients des options
### Compter seulement par adresse
- Avantage : un tiers ne peut pas bloquer le compte d'un autre ; configuration par défaut de Symfony, avec un compteur partagé.
- Inconvénient : un robot aux nombreuses adresses n'est jamais bloqué sur un compte.

### Retirer l'adresse du compteur par login
- Avantage : un seul compteur à régler.
- Inconvénient : avec un seuil court, n'importe qui bloque un compte sans effort, en continu, depuis un seul ordinateur ; et comme le compteur repart vite de zéro, le robot garde beaucoup d'essais par jour. Aucun réglage de Symfony ne retire l'adresse : il faut de toute façon un limiteur personnalisé.

### Ajouter un compteur par compte, à seuil large et sur une période longue
- Avantage : suit l'OWASP et le NIST ; un lecteur qui se trompe quelques fois ne le déclenche jamais ; les compteurs par adresse arrêtent toujours vite un robot isolé ; méthode documentée par Symfony.
- Inconvénient : un tiers peut bloquer un compte le temps du blocage ; une petite classe à maintenir.

### Verrouillage définitif, CAPTCHA
- Verrouillage définitif : un tiers bloquerait un compte jusqu'à l'intervention d'un administrateur.
- CAPTCHA : un service extérieur, ou un développement, pour un petit site ; l'OWASP le présente comme une défense en plus, pas comme une parade au blocage.

### Lecture de l'adresse par le serveur web de l'API
- Avantage : corrige à la fois la limite générale du nombre de requêtes et celle des connexions ; Symfony reçoit directement la bonne adresse, sans réglage de plus.
- Inconvénient : dépend du proxy du serveur, qui doit ajouter l'en-tête attendu ; ne se vérifie pas par les tests automatiques de l'API, seulement en recette.

### Autres façons de lire l'adresse
- Non documentée.

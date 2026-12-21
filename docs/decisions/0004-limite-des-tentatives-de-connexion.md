# 0004. Limite des tentatives de connexion, commune au site et à l'extension

- **État** : remplacée par [0017](0017-limite-des-tentatives-de-connexion-par-compte.md)
- **Date** : 2026-12-06
- **Tickets** : [dramatoons-workspace#7](https://github.com/remi-leconte/dramatoons-workspace/issues/7), [dramatoons-api#185](https://github.com/remi-leconte/dramatoons-api/issues/185), [dramatoons-front#223](https://github.com/remi-leconte/dramatoons-front/issues/223), [dramatoons-browser-extension#25](https://github.com/remi-leconte/dramatoons-browser-extension/issues/25)

## Contexte
Le nombre d'essais de connexion par mot de passe n'était pas limité : un robot pouvait essayer des milliers de mots de passe sur un compte, sur le site comme dans l'extension. Le site et l'extension se connectent par deux routes différentes de l'API.

L'API est derrière deux serveurs intermédiaires (le proxy du serveur, puis le serveur web de l'API) : elle voyait l'adresse du proxy pour tous les lecteurs. La limite générale du nombre de requêtes, qui protège de la surcharge, comptait donc aussi tous les lecteurs ensemble.

## Critères du choix
- Empêcher un robot d'essayer des milliers de mots de passe, sans gêner un lecteur qui se trompe quelques fois.
- Un robot ne gagne pas d'essais en passant d'une porte de connexion à l'autre.
- Une session déjà ouverte n'est jamais touchée par la limite.
- Outil standard de Symfony.

## Options étudiées
- Aucune limite (situation d'avant).
- Limite de Symfony (`login_throttling`) avec ses réglages par défaut : un compteur par pare-feu, donc un pour le site et un pour l'extension.
- Limite de Symfony avec un compteur partagé par les deux connexions, selon la méthode documentée par Symfony (limiteur personnalisé).
- Autres protections (verrouillage du compte, CAPTCHA) : non documentée.

Pour lire l'adresse réelle du lecteur derrière le proxy du serveur :
- Lecture par le serveur web de l'API, à l'entrée, dans l'en-tête ajouté par le proxy.
- Autres façons : non documentée.

## Décision
La limite de Symfony, avec un seul compteur partagé par la connexion du site et celle de l'extension. Elle compte les échecs sur un même login depuis une même adresse, et les échecs depuis une même adresse tous logins confondus. Au-delà de l'un ou l'autre seuil, les essais suivants sont refusés, même avec le bon mot de passe, et le blocage se lève seul au bout d'un court délai ; aucun compte n'est verrouillé. Le refus a sa propre réponse (trop de requêtes, avec le délai d'attente), que le site et l'extension traduisent par le même message.

Symfony applique cette limite à toute authentification de son pare-feu, pas seulement à la connexion par mot de passe : chaque requête de l'extension et la reconnexion du site par « se souvenir de moi » auraient été comptées, et bloquées pendant un blocage. Les deux connexions par mot de passe ont donc chacune leur pare-feu, comme le montre la documentation du bundle de jetons (Lexik), et seules elles sont limitées.

L'adresse du lecteur est lue à l'entrée de l'API, par son serveur web, dans l'en-tête ajouté par le proxy du serveur, seul proxy de confiance ; une adresse fournie par le client lui-même est ignorée. La limite générale du nombre de requêtes compte ainsi chaque lecteur à part, et Symfony reçoit directement la bonne adresse.

## Conséquences
- Le compteur est rangé dans le cache partagé, et un verrou empêche des essais simultanés de lire le même compteur.
- Des lecteurs qui partagent une même connexion internet (box, réseau d'entreprise, accès mobile) partagent aussi la limite par adresse.
- Sous forte pression mémoire, le cache peut oublier un compteur : un robot regagne alors quelques essais avant la fin du délai.
- La lecture de l'adresse dépend du proxy du serveur : il doit ajouter l'adresse du client dans l'en-tête attendu, et l'API doit rester derrière lui.
- Deux pare-feux de plus dans la configuration de l'API, à garder alignés sur la session du site ([0003](0003-sessions-du-site-et-de-l-extension.md)).

## Avantages et inconvénients des options
### Aucune limite
- Avantage : rien à faire.
- Inconvénient : mots de passe devinables à grande vitesse.

### Un compteur par pare-feu
- Avantage : configuration par défaut de Symfony.
- Inconvénient : un robot a autant d'essais sur chaque porte de connexion.

### Un compteur partagé
- Avantage : une seule limite, quelle que soit la porte ; méthode documentée par Symfony.
- Inconvénient : un limiteur à déclarer soi-même, et deux pare-feux dédiés pour ne pas limiter les sessions ouvertes.

### Autres protections
- Non documentée.

### Lecture de l'adresse par le serveur web de l'API
- Avantage : corrige à la fois la limite générale du nombre de requêtes et celle des connexions ; Symfony reçoit directement la bonne adresse, sans réglage de plus.
- Inconvénient : dépend du proxy du serveur, qui doit ajouter l'en-tête attendu ; ne se vérifie pas par les tests automatiques de l'API, seulement en recette.

### Autres façons de lire l'adresse
- Non documentée.

# 0012. Couper toutes les sessions d'un compte, et mettre à jour la protection des mots de passe à la connexion

- **État** : acceptée
- **Date** : 2026-12-01 (nouveau mot de passe, désactivation) ; 2026-12-06 (changement de login, suppression du compte, changement de rôle sur le site) ; 2026-12-19 (mise à jour de la protection des mots de passe à la connexion)
- **Tickets** : [dramatoons-workspace#8](https://github.com/remi-leconte/dramatoons-workspace/issues/8), [dramatoons-api#164](https://github.com/remi-leconte/dramatoons-api/issues/164) ; changement de login et suppression : [dramatoons-workspace#10](https://github.com/remi-leconte/dramatoons-workspace/issues/10), [dramatoons-api#187](https://github.com/remi-leconte/dramatoons-api/issues/187) ; changement de rôle : [dramatoons-workspace#12](https://github.com/remi-leconte/dramatoons-workspace/issues/12), [dramatoons-api#189](https://github.com/remi-leconte/dramatoons-api/issues/189) ; mise à jour de la protection à la connexion : [dramatoons-workspace#95](https://github.com/remi-leconte/dramatoons-workspace/issues/95), [dramatoons-api#210](https://github.com/remi-leconte/dramatoons-api/issues/210), [dramatoons-workspace#113](https://github.com/remi-leconte/dramatoons-workspace/issues/113)
- **Remplace** : [0007](0007-coupure-des-sessions-d-un-compte.md)

## Contexte
Un lecteur a des sessions sur le site et dans l'extension ([0003](0003-sessions-du-site-et-de-l-extension.md)), sur plusieurs appareils. Après un changement de mot de passe, les autres appareils restaient connectés : une personne qui avait eu accès au compte le gardait. Un compte désactivé était déjà refusé à sa requête suivante, mais retrouvait ses anciennes sessions s'il était réactivé.

Les sessions de l'extension sont rattachées au login. Après un changement de login ou la suppression du compte, celles de l'ancien login restaient valables, et un nouveau compte qui reprenait ce login en héritait : le détenteur de l'ancienne session voyait et modifiait la bibliothèque d'une autre personne.

Les mots de passe sont enregistrés sous une forme protégée, dont le réglage se renforce avec le temps. Symfony prévoit de réenregistrer un mot de passe avec le réglage actuel au moment de la connexion, seul moment où il est connu. Le mot de passe protégé change alors, et le site s'en sert pour reconnaître un nouveau mot de passe.

## Critères du choix
- Après un nouveau mot de passe, plus aucun appareil ne garde l'accès, celui qui l'a choisi compris.
- Un compte désactivé puis réactivé ne retrouve pas ses anciennes sessions.
- Un login libéré, puis repris, n'apporte aucune session de l'ancien compte.
- La coupure ne peut pas être perdue en silence.
- Un renforcement de la protection des mots de passe s'applique aussi aux comptes existants, sans affaiblir la coupure après un nouveau mot de passe.
- Outils standard de Symfony et de ses bundles.

## Options étudiées
Pour couper les sessions de l'extension :
- La révocation du bundle de jetons de renouvellement (Gesdinet) : suppression des clés de renouvellement du compte, et marque de coupure qui fait refuser les jetons d'accès émis avant elle.
- Autres mécanismes : non documentée.

Pour couper les sessions du site :
- Cookie « se souvenir de moi » de Symfony, signé avec des propriétés du compte (mot de passe, rôle, valeur propre au compte changée à chaque coupure), et contrôle du compte à chaque requête d'une session ouverte.
- Autres mécanismes : non documentée.

Pour ranger les marques de coupure :
- Dans le cache Redis.
- En base de données.

Pour la mise à jour d'un mot de passe protégé avec un ancien réglage, à la connexion :
- Garder le contrôle du compte et la signature du cookie sur le mot de passe protégé : la mise à jour ferme une fois les sessions du site des autres appareils.
- Ne plus s'appuyer sur le mot de passe protégé, seulement sur la valeur propre au compte, changée à chaque coupure : les sessions du site restent ouvertes.

Pour les sessions de l'extension laissées par des logins changés ou supprimés avant le correctif :
- Supprimer seulement celles des logins sans compte, en acceptant le cas d'un login déjà repris comme limite.
- Supprimer toutes les sessions de l'extension au déploiement.

## Décision
**Extension** : la révocation du bundle, déclenchée par un nouveau mot de passe (profil ou lien de mot de passe oublié), une désactivation, un changement de login (révoqué sous l'ancien login) et la suppression du compte. Les marques de coupure sont rangées en base de données : le cache Redis peut évincer une entrée sous pression mémoire, et une marque perdue rendrait de nouveau valables les jetons d'accès d'un intrus. Au déploiement du correctif du changement de login, toutes les sessions de l'extension ont été supprimées, au choix du développeur : un login déjà repris ne se distinguait plus de son ancien propriétaire.

**Site** : le cookie « se souvenir de moi » est signé avec le mot de passe, le rôle et une valeur propre au compte, changée à chaque coupure ; une session ouverte vérifie à chaque requête que le compte n'a pas changé. Les mêmes événements coupent donc la session du site sur tous les navigateurs ; un changement de rôle la coupe aussi, pour que l'utilisateur se reconnecte avec son nouveau rôle.

Un changement d'email, ou l'envoi du lien de mot de passe oublié (demandé par le lecteur ou par un administrateur), ne coupe rien : parmi les événements liés au mot de passe, seuls le choix d'un nouveau mot de passe et sa mise à jour à la connexion, ci-dessous, ferment des sessions.

**Mise à jour à la connexion** : le mot de passe protégé avec un ancien réglage est réenregistré avec le réglage actuel à la connexion par mot de passe (site ou extension), par le mécanisme prévu par Symfony. Le contrôle du compte et la signature du cookie gardent le mot de passe protégé : toutes les sessions du site du compte se ferment une fois, sauf celle qui vient de se connecter sur le site ; l'extension reste connectée, puisque ses sessions ne dépendent pas du mot de passe. Ne plus s'appuyer sur le mot de passe protégé aurait fait dépendre la coupure de la seule valeur propre au compte : un mot de passe changé par un chemin qui oublierait de la changer ne fermerait plus les sessions. Cette mise à jour n'arrive qu'après un renforcement du réglage, donc rarement.

## Conséquences
- Chaque utilisateur de l'extension a dû se reconnecter une fois, au déploiement du correctif du changement de login.
- Une table de plus en base pour les marques de coupure, une par compte, réécrite à chaque coupure.
- Un changement de rôle ne coupe pas l'extension : l'API relit le rôle à chaque requête, il s'applique donc aussitôt.
- Un jeton d'accès émis dans la même seconde que la coupure est refusé aussi.
- La coupure d'une seule session de l'extension, quand une clé copiée est repérée ([0003](0003-sessions-du-site-et-de-l-extension.md)), ne pose pas de marque : les jetons d'accès déjà émis restent valables jusqu'à leur expiration.
- Après un renforcement de la protection des mots de passe, la connexion suivante de chaque compte ferme une fois ses sessions du site sur les autres appareils, et celle du même navigateur si la connexion se fait depuis l'extension.
- Juste après un renforcement, deux connexions presque simultanées du même compte peuvent fermer une fois la session du site de l'une d'elles, juste après sa connexion.

## Avantages et inconvénients des options
### Révocation du bundle
- Avantage : outil standard, qui coupe à la fois les clés de renouvellement et les jetons d'accès déjà émis.
- Inconvénient : rattachée au login, elle doit viser l'ancien login lors d'un changement.

### Autres mécanismes pour l'extension
- Non documentée.

### Cookie signé et contrôle du compte à chaque requête
- Avantage : outils standard de Symfony, sans stockage de plus ; une coupure vaut pour tous les navigateurs à la fois.
- Inconvénient : un cookie ne se révoque pas un par un ; une copie ([0003](0003-sessions-du-site-et-de-l-extension.md)) reste utilisable après la déconnexion, sans durée maximale tant qu'elle sert, jusqu'à l'une des coupures décrites ici.

### Autres mécanismes pour le site
- Non documentée.

### Marques dans Redis
- Avantage : cache déjà en place, sans table de plus.
- Inconvénient : une marque évincée rend valables les jetons d'un intrus, sans que rien ne le signale.

### Marques en base
- Avantage : une marque n'est jamais perdue.
- Inconvénient : une table et une migration de plus.

### Contrôle et signature gardés sur le mot de passe protégé
- Avantage : la coupure après un nouveau mot de passe ne dépend pas d'une seule valeur ; aucun code de plus.
- Inconvénient : après un renforcement de la protection, chaque lecteur se reconnecte une fois au site sur ses autres appareils.

### Seule la valeur propre au compte
- Avantage : les sessions du site restent ouvertes après la mise à jour.
- Inconvénient : un mot de passe changé sans changer cette valeur ne fermerait plus aucune session du site.

### Suppression des seules sessions des logins sans compte
- Avantage : la plupart des lecteurs restent connectés dans l'extension.
- Inconvénient : un login déjà repris garde les sessions de son ancien propriétaire.

### Suppression de toutes les sessions de l'extension
- Avantage : aucun cas oublié.
- Inconvénient : chaque utilisateur de l'extension se reconnecte une fois.

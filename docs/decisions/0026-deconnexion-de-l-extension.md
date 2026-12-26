# 0026. Déconnexion de l'extension : clé renouvelée, puis révoquée sur l'API

- **État** : acceptée
- **Date** : 2026-12-26
- **Tickets** : [dramatoons-workspace#244](https://github.com/remi-leconte/dramatoons-workspace/issues/244), [dramatoons-api#274](https://github.com/remi-leconte/dramatoons-api/issues/274), [dramatoons-browser-extension#38](https://github.com/remi-leconte/dramatoons-browser-extension/issues/38), [dramatoons-workspace#245](https://github.com/remi-leconte/dramatoons-workspace/issues/245)

## Contexte
L'extension garde une clé de renouvellement à usage unique, et une clé présentée deux fois coupe la session ([0003](0003-sessions-du-site-et-de-l-extension.md)). Sa déconnexion n'effaçait cette clé que du navigateur : une copie restait utilisable, et n'était plus jamais repérée, puisque l'extension ne renouvelait plus rien.

Le bundle qui gère ces clés (Gesdinet) sait en révoquer une à la déconnexion. Mais si une copie a déjà servi, la clé que garde l'extension est consommée : la révoquer ne fait rien, et la session de la copie continue. L'extension ne le découvre qu'à son prochain renouvellement, qui n'a plus lieu après la déconnexion.

## Critères du choix
- Après la déconnexion, une copie de la clé ne sert plus, qu'elle ait déjà servi ou non.
- Outils standard du bundle plutôt que du code maison dans l'API.
- La déconnexion reste immédiate pour le lecteur, même quand l'API ne répond pas.
- Les autres sessions du compte ne sont pas touchées.

## Options étudiées
- Révoquer seulement la clé gardée par l'extension.
- Renouveler la clé, puis révoquer la nouvelle.
- Renouveler la clé et jeter la nouvelle, sans rien révoquer.
- Couper toutes les sessions du compte à chaque déconnexion.

## Décision
L'extension efface d'abord la session du navigateur, puis, sans faire attendre le lecteur, renouvelle sa clé et révoque la nouvelle par la déconnexion standard du bundle. Le renouvellement consomme la clé dont il pouvait exister une copie et, si cette copie avait déjà servi, déclenche le repérage décrit par [0003](0003-sessions-du-site-et-de-l-extension.md), qui coupe la session. La révocation ferme ensuite la session.

La condition posée par [0003](0003-sessions-du-site-et-de-l-extension.md), pas de renouvellements simultanés, reste tenue : si un renouvellement est en cours, la déconnexion attend son résultat au lieu d'en lancer un autre. Elle n'en lance un second, avec la même clé, que si le premier échoue sans réponse claire de l'API (réseau, délai dépassé, erreur du serveur). Si l'API avait en fait traité le premier, le second passe pour une copie : la session est coupée, ce que voulait la déconnexion, mais le journal de sécurité peut noter une copie qui n'existe pas.

## Conséquences
- La conséquence de [0003](0003-sessions-du-site-et-de-l-extension.md) sur une clé copiée « alors que le lecteur n'utilise plus l'extension » ne vaut plus que pour un lecteur qui ne s'est pas déconnecté, ou dont la déconnexion n'a pas atteint l'API.
- Si l'API ne répond pas au moment de la déconnexion, la session reste ouverte de son côté, sans que le lecteur en soit prévenu.
- Un jeton d'accès déjà émis sert jusqu'à sa fin, qui est courte.
- Le repérage d'une copie dépend d'un cache qui peut, rarement, avoir oublié une clé consommée.
- Si une copie et la déconnexion présentent la même clé au même instant, une seule est acceptée et l'autre est refusée sans être prise pour une copie : si c'est la copie qui passe, sa session reste ouverte.
- L'extension se publie après la mise en production de l'API qui sait révoquer.

## Avantages et inconvénients des options
### Révoquer seulement la clé gardée
- Avantage : un seul appel, usage habituel du bundle.
- Inconvénient : une copie qui a déjà servi reste connectée.

### Renouveler, puis révoquer
- Avantage : ferme la session, que la copie ait déjà servi ou non (limites dans les conséquences), avec les seuls outils du bundle.
- Inconvénient : deux appels, et un ordre à expliquer.

### Renouveler et jeter la nouvelle clé
- Avantage : rien à changer dans l'API.
- Inconvénient : une session que plus personne ne peut utiliser reste enregistrée jusqu'à son expiration, et l'API n'a toujours pas de déconnexion.

### Couper toutes les sessions du compte
- Avantage : coupe aussi les jetons d'accès déjà émis.
- Inconvénient : déconnecte les autres navigateurs du lecteur.

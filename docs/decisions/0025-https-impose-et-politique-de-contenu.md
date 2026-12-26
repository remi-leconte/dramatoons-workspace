# 0025. HTTPS imposé au navigateur par le proxy, sans préchargement, et politique de contenu envoyée par le site

- **État** : acceptée
- **Date** : 2026-12-26
- **Tickets** : [dramatoons-workspace#238](https://github.com/remi-leconte/dramatoons-workspace/issues/238), [dramatoons-front#282](https://github.com/remi-leconte/dramatoons-front/issues/282), [dramatoons-api#272](https://github.com/remi-leconte/dramatoons-api/issues/272), [skeleton-reverse-proxy#7](https://github.com/remi-leconte/skeleton-reverse-proxy/issues/7), [dramatoons-workspace#239](https://github.com/remi-leconte/dramatoons-workspace/issues/239), [dramatoons-exploitation#66](https://github.com/remi-leconte/dramatoons-exploitation/issues/66)

## Contexte
Un serveur peut joindre à ses réponses des consignes de sécurité que le navigateur applique (en-têtes HTTP). L'API en envoyait une partie, le site aucune : une adresse tapée sans `https://` partait en clair à chaque visite, où quelqu'un sur le même réseau peut l'intercepter et servir une fausse page de connexion ; un autre site pouvait afficher Dramatoons dans un cadre ; rien ne limitait ce qu'un code glissé dans une page aurait pu charger.

L'OWASP recommande ces en-têtes à tout site ([HTTP Headers Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/HTTP_Headers_Cheat_Sheet.html)). Restait à choisir qui les envoie, et jusqu'où aller.

## Critères du choix
- Protéger la connexion des lecteurs sur un réseau non sûr.
- Pouvoir revenir en arrière en un temps raisonnable.
- Écrire chaque consigne là où se trouve ce qu'elle décrit, une seule fois.

## Options étudiées
Pour imposer HTTPS (`Strict-Transport-Security`, HSTS) :
- chaque application envoie l'en-tête ;
- le proxy l'envoie pour tous les noms ;
- en plus, inscrire le domaine dans la liste intégrée aux navigateurs (préchargement).

Pour limiter ce que les pages chargent (`Content-Security-Policy`) :
- interdire seulement l'affichage dans un cadre ;
- envoyer une politique complète, depuis le proxy ;
- envoyer une politique complète, depuis le nginx du site.

## Décision
Le proxy, qui porte le HTTPS et les certificats, impose HTTPS pour tous les noms ; l'API ne l'envoie plus. Le domaine n'est pas inscrit dans la liste intégrée aux navigateurs.

Le nginx du site envoie une politique complète : ses propres fichiers, l'API et les couvertures, et aucun affichage dans un cadre. Le site ne charge rien d'autre, la politique complète ne coûte donc guère plus que la seule interdiction des cadres. Elle est livrée dans l'image, avec le code qu'elle décrit ; seule l'adresse de l'API y est écrite au démarrage.

## Conséquences
- La première visite d'un navigateur peut encore partir en clair, comme une visite faite après la fin de la durée annoncée. Une visite de l'adresse en `www.` ne protège pas l'adresse sans `www.`.
- Un certificat expiré ferme le site aux lecteurs déjà venus : ils ne peuvent plus passer outre l'avertissement du navigateur.
- HSTS ne se retire pas d'un coup : chaque navigateur garde la consigne pendant la durée annoncée. Elle est donc allongée par étapes.
- Tout sous-domaine web du domaine doit répondre en HTTPS.
- Une nouvelle source chargée par le site (service, police, image d'un autre site) doit être ajoutée à la politique, sinon le navigateur la bloque. Le serveur de développement n'envoie pas la politique : un oubli se voit avec l'image de production ou en recette.

## Avantages et inconvénients des options
### HSTS envoyé par chaque application
- Avantage : l'application est protégée quel que soit le proxy.
- Inconvénient : l'application ne sait pas si elle est servie en HTTPS, et la durée s'écrit à plusieurs endroits.

### HSTS envoyé par le proxy
- Avantage : une règle commune à tous les noms, au même endroit que les certificats, y compris sur les erreurs du proxy.
- Inconvénient : la configuration du proxy se modifie à la main sur le serveur.

### Préchargement
- Avantage : protège aussi la première visite.
- Inconvénient : en sortir prend des mois, et [l'organisme qui tient la liste](https://hstspreload.org/) le déconseille.

### Interdire seulement les cadres
- Avantage : aucun risque de bloquer un élément du site.
- Inconvénient : ne limite pas un code glissé dans une page.

### Politique complète depuis le proxy
- Avantage : tous les en-têtes au même endroit.
- Inconvénient : la politique décrit le contenu du site, mais changerait à la main sur le serveur, hors de la version livrée et de sa recette.

### Politique complète depuis le site
- Avantage : relue, recettée et livrée avec le code ; un retour arrière remet aussi la politique d'avant.
- Inconvénient : à tenir à jour quand le site charge une nouvelle source.

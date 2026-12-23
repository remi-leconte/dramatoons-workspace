# 0020. Limites contre l'envoi massif d'emails

- **État** : acceptée
- **Date** : 2026-12-23
- **Tickets** : [dramatoons-workspace#200](https://github.com/remi-leconte/dramatoons-workspace/issues/200), [dramatoons-api#253](https://github.com/remi-leconte/dramatoons-api/issues/253), [dramatoons-front#271](https://github.com/remi-leconte/dramatoons-front/issues/271), [dramatoons-workspace#201](https://github.com/remi-leconte/dramatoons-workspace/issues/201)

## Contexte
N'importe qui pouvait faire envoyer par Dramatoons autant d'emails qu'il voulait, à l'adresse de son choix : en créant des comptes avec cette adresse, ou en redemandant sans limite le lien de validation, sans même être connecté. Le site pouvait ainsi servir à inonder une boîte de réception, et épuiser le quota quotidien du service d'envoi, partagé par le site et le staging. Une fois ce quota atteint, plus aucun email ne part, y compris ceux des lecteurs, et le service d'envoi ne prévient pas.

L'[OWASP API Security Top 10](https://api-security.owasp.org/editions/2023/en/0xa4-unrestricted-resource-consumption) range parmi les failles d'une API l'usage sans limite d'une fonction qui coûte à chaque appel, comme l'envoi d'emails, et recommande de plafonner ces appels. Symfony fournit ces limites par son composant [Rate Limiter](https://symfony.com/doc/current/rate_limiter.html), que le projet utilise déjà pour les tentatives de connexion ([0017](0017-limite-des-tentatives-de-connexion-par-compte.md)), et Messenger sait appliquer une telle limite à un transport.

## Critères du choix
- Une adresse email ne reçoit qu'un petit nombre de liens, quel que soit le nombre de comptes ou de demandes.
- Le quota du service d'envoi n'est jamais dépassé, même par une attaque venue de nombreuses adresses internet.
- Les liens de validation, que n'importe qui peut faire partir vers n'importe quelle adresse, ne remplissent pas la file des emails pendant une telle attaque.
- Ne pas gêner un lecteur ordinaire à l'inscription.
- Outils standard de Symfony, sans service extérieur de plus.

## Options étudiées
- Ne rien limiter (situation d'avant).
- Épreuve anti-robot à l'inscription.
- Limite par adresse email, limite des inscriptions par adresse internet, et plafond de l'envoi : les emails au-delà attendent leur tour.
- La même chose, avec un plafond des liens de validation pour tout le site.
- Refuser les emails au-delà du plafond de l'envoi, au lieu de les faire attendre.
- Limiter les inscriptions par réseau plus large que celui d'un abonnement.

## Décision
Limite par adresse email, limite des inscriptions par adresse internet, plafond des liens de validation pour tout le site, et plafond de l'envoi où les emails au-delà attendent leur tour.

- La limite par adresse email protège la boîte de réception visée, quelle que soit l'origine du lien.
- La limite par adresse internet freine la création de comptes par un même robot. En IPv6, elle porte sur le réseau que reçoit un abonnement, pas sur une seule adresse : un abonné en a des milliers.
- Le plafond des liens de validation pour tout le site est la seule limite que des adresses internet nombreuses ne contournent pas. Les liens de validation sont les seuls emails qu'un inconnu peut faire partir vers n'importe quelle adresse ; les autres ne vont qu'à des adresses déjà validées. Ce plafond, nettement sous celui de l'envoi, empêche donc les liens de validation de faire grossir la file des emails pendant une attaque. Les autres emails que l'on peut faire partir en grand nombre (mot de passe oublié, email de tentative, alertes et avis d'un compte) ne sont pas encore limités pour tout le site : ce sera l'objet d'un autre ticket ([dramatoons-workspace#205](https://github.com/remi-leconte/dramatoons-workspace/issues/205)).
- Le plafond de l'envoi, réglé sous le quota du service, garantit qu'il n'est pas dépassé, quel que soit l'enchaînement des demandes, sauf la limite acceptée de l'éviction par Redis (plus bas). Les emails au-delà attendent plutôt que d'être refusés : aucun email d'un lecteur n'est perdu lors d'un pic.

L'épreuve anti-robot est écartée pour ce ticket : elle demande un service extérieur ou un composant de plus, change le front et l'API, et gêne chaque lecteur ; les limites retenues suffisent à protéger le quota. Une limite par réseau plus large toucherait des lecteurs sans rapport, chez un même fournisseur, sans arrêter un attaquant qui dispose d'adresses chez plusieurs fournisseurs.

## Conséquences
- Une boîte de réception ne peut plus être inondée par le site, et le quota d'envoi n'est plus dépassé, sauf la limite acceptée de l'éviction par Redis.
- Une adresse déjà l'email d'un autre compte, qui ne reçoit jamais de lien, passe par les mêmes limites qu'une adresse libre : un refus ne révèle pas si une adresse a un compte.
- Le renvoi du lien de validation n'est plus possible qu'en étant connecté, et seulement vers l'adresse en attente de son propre compte.
- Au-delà d'une limite, l'inscription, le profil et l'administration répondent comme d'habitude, sans email ; le renvoi du lien depuis le profil dit pourquoi aucun lien ne part et combien de temps attendre.
- Pendant une attaque, un nouvel inscrit peut ne pas recevoir son lien de validation tant qu'elle dure : il le redemande plus tard depuis son profil.
- Ce choix modifie deux points de [0016](0016-envoi-des-emails-en-arriere-plan.md), dont la décision ne change pas. Son critère « qu'un email ne parte pas avec un lien déjà expiré » et sa conséquence « l'email arrive quelques secondes après la demande » ne valent plus qu'en temps normal : lors d'un pic, un email attend son tour sous le plafond de l'envoi, et un lien peut arriver en retard, voire expiré ; la personne redemande alors le lien.
- Le plafond de l'envoi n'est juste que si un seul programme envoie les emails.
- Limite acceptée : une attaque qui fait partir en grand nombre des emails de mot de passe oublié, des emails de tentative, des alertes ou des avis peut encore faire grossir la file sans fin. Les emails des lecteurs, liens de validation et de mot de passe oublié compris, arrivent alors en retard et expirés tant qu'elle dure, et les redemander n'y change rien. Ces emails seront limités par [dramatoons-workspace#205](https://github.com/remi-leconte/dramatoons-workspace/issues/205).
- Limite acceptée : des lecteurs qui partagent une même adresse internet (box, réseau d'entreprise, accès mobile) partagent la limite des inscriptions.
- Limite acceptée : une limite gardée dans Redis peut être oubliée avant la fin de son attente quand sa mémoire est pleine, et laisser partir quelques emails de plus. C'est vrai aussi du plafond de l'envoi, dont la marge sous le quota du service est faible.

## Avantages et inconvénients des options
### Ne rien limiter
- Avantage : aucun changement.
- Inconvénient : le site sert d'outil pour inonder une boîte de réception, et une attaque coupe tous les emails des lecteurs jusqu'au lendemain.

### Épreuve anti-robot à l'inscription
- Avantage : parade classique contre les inscriptions automatiques.
- Inconvénient : service extérieur ou composant de plus, changements du front et de l'API, gêne pour chaque lecteur ; elle ne protège pas, seule, le quota contre les autres demandes.

### Limites par adresse email et par adresse internet, plafond de l'envoi
- Avantage : outils standard de Symfony, aucune gêne pour un lecteur ordinaire, quota non dépassé.
- Inconvénient : une attaque venue de nombreuses adresses internet peut remplir la file sans fin ; les emails des lecteurs, mot de passe oublié compris, arrivent alors expirés tant qu'elle dure, et les redemander n'y change rien.

### Avec un plafond des liens de validation pour tout le site
- Avantage : les liens de validation ne font plus grossir la file pendant une attaque.
- Inconvénient : pendant une attaque, les nouveaux inscrits attendent leur lien ; les autres emails qu'on peut faire partir en grand nombre peuvent encore remplir la file.

### Refuser les emails au-delà du plafond de l'envoi
- Avantage : un email ne part jamais en retard.
- Inconvénient : lors d'un pic, des emails de lecteurs seraient perdus, sans que la personne le sache.

### Limite par réseau plus large
- Avantage : un abonné qui change d'adresse dans son réseau gagne moins d'inscriptions.
- Inconvénient : touche des lecteurs sans rapport chez un même fournisseur, sans arrêter un attaquant qui dispose d'adresses chez plusieurs fournisseurs.

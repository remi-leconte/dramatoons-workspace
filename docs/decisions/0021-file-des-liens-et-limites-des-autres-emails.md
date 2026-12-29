# 0021. File des liens, et limites des autres emails qu'on peut faire partir en grand nombre

- **État** : remplacée par [0036](0036-changement-impose-dans-la-limite-des-changements.md)
- **Date** : 2026-12-23
- **Tickets** : [dramatoons-workspace#205](https://github.com/remi-leconte/dramatoons-workspace/issues/205), [dramatoons-api#258](https://github.com/remi-leconte/dramatoons-api/issues/258), [dramatoons-front#273](https://github.com/remi-leconte/dramatoons-front/issues/273), [dramatoons-workspace#212](https://github.com/remi-leconte/dramatoons-workspace/issues/212)

## Contexte
La fiche [0020](0020-limites-contre-l-envoi-massif-d-emails.md) a limité les liens de validation et plafonné l'envoi des emails, ceux au-delà du plafond attendant leur tour dans une seule file, dans l'ordre d'arrivée. Elle a laissé une limite acceptée : d'autres emails peuvent encore partir en grand nombre. Le lien de mot de passe oublié se demande sans être connecté, et n'était limité que par compte : quelques adresses de comptes connues suffisaient à dépasser le plafond. L'email qui prévient le titulaire d'une adresse déjà utilisée n'était limité que par titulaire. Un compte à l'adresse validée pouvait changer son mot de passe, son login ou son adresse sans limite, chaque changement envoyant une alerte ou un avis. Pendant une telle attaque, la file grossissait sans fin, et les liens des lecteurs, valables peu de temps, arrivaient expirés.

L'[OWASP API Security Top 10](https://api-security.owasp.org/editions/2023/en/0xa4-unrestricted-resource-consumption) demande de limiter chaque action qui coûte à chaque usage, par compte et pour tout le service. La fiche de l'OWASP sur le [mot de passe oublié](https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html) demande de limiter les demandes et de répondre de la même façon, que l'adresse ait un compte ou non. Symfony Messenger sait faire lire au même programme plusieurs files dans un ordre de priorité ([Prioritized Transports](https://symfony.com/doc/current/messenger.html#prioritized-transports)), et Mailer sait diriger un email vers une file précise.

## Critères du choix
- Les liens de validation et de mot de passe oublié arrivent à temps, même pendant une attaque.
- Une alerte de sécurité n'est jamais retenue : un lecteur dont le compte a été pris doit toujours être prévenu du changement.
- Un refus ne révèle pas si une adresse a un compte.
- Ne pas gêner un lecteur ordinaire.
- Outils standard de Symfony, sans service extérieur de plus.

## Options étudiées
- Une seule file, et une limite pour tout le site de chaque email qu'on peut faire partir en grand nombre, alertes et avis compris.
- Une seule file, des limites pour tout le site du mot de passe oublié et de l'email de tentative, et une limite pour tout le site des changements du compte.
- Une file des liens lue en premier, des limites pour tout le site du mot de passe oublié et de l'email de tentative, et une limite des changements par compte.
- Épreuve anti-robot.

## Décision
Une file des liens lue en premier, des limites pour tout le site du mot de passe oublié et de l'email de tentative, et une limite des changements par compte.

- Les liens de validation et de mot de passe oublié passent par une file que le programme d'envoi vide toujours avant l'autre, sous le même plafond. Avec leurs limites pour tout le site, réglées pour que leurs rafales comme leur débit restent ensemble sous ce plafond, même quand d'autres emails en ont vidé la réserve, ils partent avant d'expirer quel que soit le nombre d'autres emails en attente.
- Le mot de passe oublié a une limite pour tout le site, qui compte chaque demande, que l'adresse ait un compte ou non : le refus, affiché au lecteur avec l'attente, ne révèle donc rien. La limite par compte reste, silencieuse.
- L'email de tentative a une limite pour tout le site, après celle de chaque titulaire. Au-delà, la réponse ne change pas : cet email ne sert qu'à informer, et celui qui le déclenche ne doit rien voir de différent.
- Les changements de mot de passe, de login et d'adresse qu'un compte fait sur lui-même sont limités par compte. C'est le changement qui est refusé, jamais son alerte ou son avis, qui part toujours. Les changements d'un administrateur sur le compte d'un autre, et les nouveaux mots de passe choisis hors du profil (lien de mot de passe oublié, changement imposé d'un mot de passe fuité), déjà encadrés autrement, ne sont pas limités.

Sans file des liens, protéger les liens aurait demandé une limite des changements du compte pour tout le site : pendant une attaque, les lecteurs honnêtes n'auraient plus pu changer leur mot de passe. Limiter les alertes elles-mêmes aurait pu cacher un changement fait par quelqu'un qui a pris un compte. L'épreuve anti-robot reste écartée, pour les raisons de la fiche 0020.

## Conséquences
- Pendant une attaque, les liens arrivent à temps ; les alertes et les avis peuvent arriver en retard, mais aucun n'est perdu, et ils donnent la date et l'heure du changement.
- Pendant une attaque, les lecteurs ne peuvent pas obtenir de lien de mot de passe oublié tant qu'elle dure ; ils voient pourquoi et combien de temps attendre. Un lecteur dont le login est bloqué exprès par la même personne ne peut donc pas se débloquer par ce lien (fiche 0017) : il attend la fin du blocage.
- Même sans attaque, un lecteur peut voir sa demande de mot de passe oublié refusée si un autre en a fait une juste avant ; il voit combien de temps attendre.
- Pendant une attaque, un titulaire dont l'adresse est saisie par un autre compte peut ne pas être prévenu.
- Elle modifie une conséquence de la fiche 0016, dont la décision ne change pas : un nouvel email n'est plus mis en file sans rien à prévoir ; s'il contient un lien, il doit être envoyé dans la file des liens, sinon des alertes et des avis en attente le retardent.
- La limite acceptée de la fiche 0020 sur les autres emails qui font grossir la file est levée pour les liens ; elle reste pour les alertes et les avis, qui partent en retard.
- La version d'avant ce choix ne lit pas la file des liens : avant d'y revenir, il faut attendre que cette file soit vide. Un lien demandé au moment même du retour ne part qu'une fois la version suivante remise en place.
- Le plafond d'envoi reste juste tant qu'un seul programme envoie les emails, des deux files.

## Avantages et inconvénients des options
### Une seule file, et une limite pour tout le site de chaque email
- Avantage : aucun changement de l'envoi.
- Inconvénient : des alertes ou des avis retenus par une limite pourraient cacher à un lecteur un changement fait par quelqu'un qui a pris son compte.

### Une seule file, et une limite des changements du compte pour tout le site
- Avantage : aucun changement de l'envoi, et aucune alerte retenue.
- Inconvénient : pendant une attaque, les lecteurs honnêtes ne peuvent plus changer leur mot de passe, leur login ou leur adresse.

### File des liens lue en premier, et une limite des changements par compte
- Avantage : outil standard de Symfony, liens toujours à temps, aucune alerte retenue, aucun lecteur honnête bloqué dans son profil.
- Inconvénient : une file de plus à surveiller, et à vider avant un retour à la version précédente ; pendant une attaque, les alertes et les avis partent en retard.

### Épreuve anti-robot
- Avantage : parade classique contre les demandes automatiques.
- Inconvénient : service extérieur ou composant de plus, gêne pour chaque lecteur ; elle n'empêche pas, seule, un compte à l'adresse validée de multiplier ses changements.

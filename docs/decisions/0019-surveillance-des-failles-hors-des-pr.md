# 0019. Surveillance des failles des composants, hors des contrôles des tickets et sans rien bloquer

- **État** : acceptée
- **Date** : 2026-12-23
- **Tickets** : [dramatoons-workspace#180](https://github.com/remi-leconte/dramatoons-workspace/issues/180), [dramatoons-api#242](https://github.com/remi-leconte/dramatoons-api/issues/242), [dramatoons-workspace#181](https://github.com/remi-leconte/dramatoons-workspace/issues/181)

## Contexte
La référence de sécurité de l'[OWASP](https://owasp.org/Top10/A06_2021-Vulnerable_and_Outdated_Components/) demande de surveiller en continu les failles des composants utilisés. Le projet comptait sur les alertes de GitHub. Elles signalent bien les failles des composants du site, mais elles n'ont jamais rien signalé pour l'API, alors que l'outil de vérification des composants de l'API (`composer audit`), lancé à la main, y trouvait 61 failles.

La raison : les alertes de GitHub ne partent que pour les failles que GitHub a lui-même revues ([documentation de GitHub](https://docs.github.com/en/code-security/dependabot/dependabot-alerts/about-dependabot-alerts) : « Only advisories reviewed by GitHub trigger alerts »). Les failles de l'API étaient publiées par les auteurs des composants, mais pas encore revues par GitHub. `composer audit` lit aussi ces failles publiées par les auteurs.

Les contrôles des tickets ne lançaient déjà pas cet outil : une faille publiée un jour quelconque aurait rendu rouges tous les tickets en cours, même sans rapport.

## Critères du choix
- Repérer les failles de l'API sans attendre que GitHub les revoie.
- Ne bloquer ni un ticket ni une livraison à cause d'une faille sans rapport avec eux : la correction se fait par un ticket dédié.
- Pas de procédure avec des exceptions à retenir.
- Outils standard : rien à entretenir au-delà d'une courte mise en forme du résultat dans le workflow.

## Options étudiées
- Alertes de GitHub seules.
- Outil de vérification dans les contrôles de chaque ticket.
- Contrôle obligatoire avant la mise en production.
- Vérification planifiée hors des contrôles des tickets, en échec tant qu'il reste une faille.
- Vérification planifiée hors des contrôles des tickets, toujours réussie, avec un avertissement qui donne le décompte.
- Résultat converti au format des alertes de code de GitHub, pour l'afficher à côté des alertes des composants.

## Décision
La vérification planifiée, toujours réussie : `composer audit` passe chaque jour sur la version en production, à chaque modification d'une version, et à la main. Il donne le décompte des failles par gravité dans un avertissement, fait pour être lu par la ligne des failles des tickets, qu'apporte un ticket à part. Les alertes de GitHub restent activées.

C'est la seule option qui repère les failles non revues sans rien bloquer et sans autre programme qu'une courte mise en forme du résultat (tableau et décompte). Une vérification en échec bloquerait : GitHub attache le résultat d'une vérification au dernier état du code sur lequel elle a tourné, et une vérification en échec apparaîtrait donc en rouge dans chaque demande de fusion qui part de cet état (mise en production, report de la production dans la version suivante, correction urgente), où la règle du projet arrête la fusion. Il faudrait alors une exception à chacun de ces endroits.

## Conséquences
- Une faille ne se voit pas d'un coup d'œil dans GitHub par une croix rouge, seulement dans l'avertissement de la vérification ; c'est la ligne des failles des tickets qui doit prévenir. Jusqu'à l'arrivée de cette ligne, une faille ne se voit qu'en ouvrant la vérification dans GitHub.
- Une vérification qui n'a pas pu se faire donne aussi un avertissement, et non un échec. Seule une panne pendant la préparation de la machine (installation des outils) peut encore la mettre en échec ; elle se relance alors.
- GitHub arrête les vérifications planifiées d'un dépôt public sans activité depuis 60 jours ; elles se réactivent à la main.
- Le site garde les alertes de GitHub, qui signalent déjà ses failles.

## Avantages et inconvénients des options
### Alertes de GitHub seules
- Avantage : rien à ajouter.
- Inconvénient : les failles que GitHub n'a pas encore revues ne sont jamais signalées, sans délai connu.

### Outil de vérification dans les contrôles de chaque ticket
- Avantage : la faille se voit à chaque ticket.
- Inconvénient : une faille publiée un jour quelconque bloque tous les tickets en cours, même sans rapport.

### Contrôle obligatoire avant la mise en production
- Avantage : aucune version ne part avec une faille connue.
- Inconvénient : une faille sans rapport bloque la livraison, y compris une correction urgente.

### Vérification planifiée, en échec tant qu'il reste une faille
- Avantage : la faille se voit en rouge dans GitHub.
- Inconvénient : ce rouge réapparaît dans les demandes de fusion qui partent du code vérifié, et demande une exception à chaque étape de la livraison.

### Résultat converti au format des alertes de code de GitHub
- Avantage : toutes les failles au même endroit dans GitHub.
- Inconvénient : l'outil ne produit pas ce format, bien plus riche qu'un tableau et un décompte (description de chaque règle, emplacement de chaque faille dans le code) ; il faudrait écrire et entretenir un programme de conversion, et envoyer ses résultats à GitHub par une étape de plus.

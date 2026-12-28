# 0027. Relecture de la proposition d'un ticket à risque par un agent indépendant, avant le développement

- **État** : remplacée par [0034](0034-regle-unique-des-relectures-independantes.md)
- **Date** : 2026-12-26
- **Tickets** : [dramatoons-workspace#242](https://github.com/remi-leconte/dramatoons-workspace/issues/242), [dramatoons-workspace#243](https://github.com/remi-leconte/dramatoons-workspace/issues/243)

## Contexte
La proposition d'un ticket (ce qui sera fait, et comment) n'était relue que par la session qui l'avait écrite, avant d'être présentée au développeur. Les relectures indépendantes ([0002](0002-relecture-ia-des-pr.md), [0024](0024-relecture-locale-avant-l-envoi.md)) n'interviennent qu'une fois le travail fait : un défaut de conception s'y voit quand il coûte le plus cher à corriger. Sur les dix derniers tickets, environ quarante remarques de la relecture IA sur 138, dont 21 des 44 bloquantes, auraient pu être évitées par un meilleur cadrage (classement fait au jugement). À l'inverse, rediscuter une proposition fait toujours naître de nouvelles idées, et rien ne disait quand s'arrêter.

## Critères du choix
- Trouver les défauts de conception avant le développement, mesuré sur d'anciens tickets.
- Un relecteur qui ne part pas du contexte de la session qui a écrit la proposition.
- Peu de remarques sans fondement : chacune coûte du temps au développeur.
- Un nombre de passages limité, et une règle qui dit quand la discussion est close.
- Durée et quota raisonnables pour un projet tenu par une seule personne.

## Options étudiées
- Aucune relecture de la proposition.
- Relecture du ticket dès sa création.
- Plusieurs relecteurs en même temps.
- Relecture de la proposition de tous les tickets.
- Un relecteur, deux passages au plus, pour les seuls tickets à risque.

## Décision
Un agent `relecteur-proposition`, en lecture seule par sa consigne, relit la proposition d'un ticket à risque avant sa présentation au développeur : il la joue dans le rôle de chaque personne concernée, puis en vérifie les faits, les garanties et les documents oubliés. Un second passage n'a lieu que si le premier a trouvé un défaut qui change la proposition, ou si le développeur choisit une autre solution pendant la discussion. Une proposition validée n'est rouverte par la session que pour un défaut qui oblige à changer ce qui a été validé, ou si le projet a changé depuis sur ce qu'elle touche.

La consigne a été essayée avant d'être adoptée, trois fois sur chacun de trois anciens tickets, avec un résultat attendu fixé avant l'essai : au moins la moitié des problèmes connus retrouvés en moyenne, au plus une remarque sans fondement sur quatre.
- **Problèmes retrouvés** : l'objectif n'est pas atteint. Sur les deux tickets neufs, l'agent en voit 31 % en entier, 40 % en comptant pour un demi ceux qu'il voit à moitié ; avec le troisième, qui avait servi à mettre au point la méthode voisine de `relecteur` et l'avantageait sans doute, 46 % et 52 %.
- **Remarques sans fondement** : une sur 63, l'objectif est largement tenu.

Le développeur l'a adoptée en connaissant ces chiffres : presque toutes ses remarques sont justes, il a trouvé des défauts que personne n'avait vus, et il coûte peu. Quelques précisions ajoutées à la consigne après l'essai (tickets ouverts, pas d'accès aux sites, branche où lire le code et les règles, fichiers à exclure des recherches, comparaison de sa consigne à celle de `main`, définition d'une remarque et de sa gravité) n'ont pas été essayées.

Les cas concernés et la marche à suivre sont dans le skill `workflow-github` (`ticket-fonctionnel.md`, « Relecture de la proposition »).

## Conséquences
- Cette relecture s'ajoute aux autres sans en remplacer aucune : elle manque plus de la moitié des problèmes de cadrage d'un ticket neuf, ne trouve pas les mêmes choses à chaque passage, et certains défauts ne se voient qu'une fois le travail fait.
- Une ou deux relectures de plus par ticket à risque, d'environ deux minutes chacune à l'essai, sur le quota de l'abonnement ; la discussion d'un tel ticket commence un peu plus tard.
- Un détail découvert après la validation se règle pendant le développement, sans rouvrir la proposition ; les questions que le développement pose déjà au développeur demeurent.
- Une proposition rouverte, ou une autre solution choisie après la validation, est une nouvelle proposition : elle a ses propres passages.
- Quand la relecture est impossible (quota, panne), le développement d'un ticket à risque attend, sauf correctif urgent si le développeur le décide.
- L'agent est en lecture seule par sa consigne, pas par un réglage, comme `relecteur` ([0024](0024-relecture-locale-avant-l-envoi.md)). Pour qu'un texte écrit par un inconnu ne puisse pas lui donner d'instructions, sa consigne lui fait lire seulement les tickets du responsable du projet, sans leurs commentaires, et aucun site : il liste ce qui est à vérifier dans la documentation d'un outil, que la session principale vérifie. L'outil de lecture de pages lui est retiré, mais Bash peut encore joindre un site : là aussi, seule sa consigne l'interdit, écart accepté.
- L'essai porte sur peu de tickets, et ses remarques ont été jugées par la session qui a écrit la consigne : ses chiffres sont un ordre de grandeur.

## Avantages et inconvénients des options
### Aucune relecture de la proposition
- Avantage : aucun coût, discussion immédiate.
- Inconvénient : un défaut de conception n'apparaît qu'une fois le travail fait.

### Relecture du ticket dès sa création
- Avantage : un ticket en attente est déjà relu.
- Inconvénient : il peut attendre longtemps, et tout serait à revérifier au moment de le traiter.

### Plusieurs relecteurs en même temps
- Avantage : à l'essai, trois méthodes réunies retrouvaient un peu plus de problèmes que la meilleure seule.
- Inconvénient : deux ou trois fois le coût pour un petit gain ; une seule consigne réunit les deux meilleures méthodes.

### Relecture de la proposition de tous les tickets
- Avantage : aucun tri à faire.
- Inconvénient : presque aucun gain sur les petits tickets, dont la solution est évidente.

### Un relecteur, deux passages au plus, pour les seuls tickets à risque
- Avantage : le coût va aux tickets où le cadrage compte, et la discussion a une fin.
- Inconvénient : le tri est un jugement, fait par la session qui a écrit la proposition.

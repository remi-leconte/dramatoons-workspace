# 0038. Une règle unique pour les relectures indépendantes d'un ticket, avec les limites de réflexion et la définition d'une remarque

- **État** : acceptée
- **Date** : 2026-12-31
- **Tickets** : [dramatoons-workspace#316](https://github.com/remi-leconte/dramatoons-workspace/issues/316), [dramatoons-workspace#320](https://github.com/remi-leconte/dramatoons-workspace/issues/320)
- **Remplace** : [0037](0037-relectures-sans-la-suite-d-une-erreur-geree.md)

## Contexte
La fiche [0037](0037-relectures-sans-la-suite-d-une-erreur-geree.md) écarte trois sujets des relectures : les cas improbables, la suite d'une erreur gérée, et les cas rares dans un texte sur la façon de travailler sur un ticket. Les consignes de relecture nommaient les deux premiers et contenaient le texte du troisième : chaque nouveau sujet à écarter demandait de les modifier, et une nouvelle fiche. Elles demandaient aussi de signaler toute remarque, quelle qu'en soit la nature : une simple préférence pouvait donc être renvoyée, et devait être traitée.

Enfin, les relectures revenaient sur une question déjà tranchée par une règle métier : et si la personne connectée n'était pas le propriétaire du compte ?

Cette fiche reprend la décision de la 0037 et ne change que ces trois points.

## Critères du choix
- Ceux de la 0037, sauf un : elle ne relâchait rien sur la sécurité ni sur les données enregistrées. Une limite peut maintenant écarter un sujet de sécurité, de fuite ou de perte de données, à condition de le dire clairement.
- Une limite s'ajoute à un seul endroit, et vaut aussitôt pour toutes les relectures.
- Une remarque s'appuie sur une règle ou sur un problème réel.

## Options étudiées
Pour ce que les relectures écartent :
- Nommer chaque limite dans les consignes de relecture.
- Tenir toutes les limites dans une seule partie du `CLAUDE.md` du workspace, à laquelle les consignes renvoient.

Pour la relecture IA des pull requests :
- La garder plus sévère que les agents.
- Lui donner les mêmes limites et la même définition d'une remarque.

## Décision
Les limites de réflexion sont tenues dans une seule partie du `CLAUDE.md` du workspace, et toutes les relectures les suivent, relecture IA comprise. Une limite n'écarte un sujet de sécurité, de fuite ou de perte de données que si elle le dit clairement. En ajouter une ne demande pas de nouvelle fiche.

Une limite le fait dès maintenant : la question sur le propriétaire du compte ne se pose plus. En échange, une règle générale demande le mot de passe actuel avant toute action grave sur un compte faite depuis une session ouverte, et une action qui ne la respecte pas reste signalée.

Pour la relecture d'un travail, une remarque cite une règle écrite non respectée ou signale un problème réel (définition : `relecture/consignes.md`, « Décision ») ; une préférence n'est pas renvoyée. C'est la pratique du [guide de relecture de Google](https://google.github.io/eng-practices/review/reviewer/standard.html), où les faits passent avant les préférences. La relecture d'une proposition garde sa propre liste, car elle juge une idée et non un travail fini.

Le reste de la décision de la 0037 est repris :
- un agent indépendant relit la proposition de chaque ticket, son travail et chaque lot de corrections qui change le sens d'un texte ou du code, chaque fois sur le ticket entier ;
- une remarque bloquante fondée relance un passage ; s'il en reste une au troisième, le développeur choisit la suite ;
- le premier passage sur le travail est fait par deux relecteurs en même temps ; le deuxième a lieu aussi sans remarque bloquante quand les corrections du premier changent le sens ;
- une correction simplifie avant d'ajouter, et une remarque bloquante ne s'écarte qu'avec une preuve ;
- pour les cas qu'aucune limite n'écarte, la recherche reste entière pour le code, les données, la sécurité, les procédures du serveur et la mise en production ;
- ce que la 0037 garde des fiches [0024](0024-relecture-locale-avant-l-envoi.md) et [0027](0027-relecture-de-la-proposition.md) reste vrai.

Le fonctionnement détaillé est dans le skill `workflow-github` (`relectures.md` et `regles-et-limites.md`).

## Conséquences
- Moins de remarques sans utilité, et moins de désaccords entre les agents et la relecture IA sur ce qui en est une.
- Une limite mal écrite ferait taire toutes les relectures à la fois : chacune demande un accord séparé du développeur.
- Ce que peut faire une personne devant une session restée ouverte n'est plus étudié, sauf pour une action grave sur le compte ou une protection existante retirée ou affaiblie.
- Une bonne idée qui ne s'appuie sur aucune règle n'est plus renvoyée.
- Les autres conséquences de la 0037 restent vraies.

## Avantages et inconvénients des options
### Nommer chaque limite dans les consignes
- Avantage : les consignes se lisent seules.
- Inconvénient : une limite oubliée dans les consignes n'est pas suivie.

### Une seule partie dans le `CLAUDE.md`
- Avantage : une limite vaut pour toutes les étapes d'un ticket dès qu'elle est écrite.
- Inconvénient : les consignes dépendent d'un second fichier, que le relecteur lit déjà.

### Une relecture IA plus sévère
- Avantage : un dernier filtre plus large.
- Inconvénient : elle bloque sur des points que les agents ont écartés juste avant.

### Les mêmes limites et la même définition
- Avantage : un travail relu par les agents n'est pas bloqué pour une préférence.
- Inconvénient : ce qu'une limite écarte n'est plus rattrapé par la dernière relecture.

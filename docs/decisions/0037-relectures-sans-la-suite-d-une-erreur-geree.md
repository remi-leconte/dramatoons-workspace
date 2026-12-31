# 0037. Une règle unique pour les relectures indépendantes d'un ticket, sans la suite d'une erreur gérée

- **État** : remplacée par [0038](0038-limites-de-reflexion-et-definition-d-une-remarque.md)
- **Date** : 2026-12-30
- **Tickets** : [dramatoons-workspace#299](https://github.com/remi-leconte/dramatoons-workspace/issues/299), [dramatoons-workspace#301](https://github.com/remi-leconte/dramatoons-workspace/issues/301)
- **Remplace** : [0034](0034-regle-unique-des-relectures-independantes.md)

## Contexte
La fiche [0034](0034-regle-unique-des-relectures-independantes.md) a donné une règle unique aux relectures indépendantes, et a écarté les cas improbables. Elle gardait entière la recherche des autres cas dans le code. Les relectures demandaient donc encore ce que pourrait faire la personne après chaque erreur, même gérée : recommencer, changer de page, ouvrir un autre onglet. Ces suites sont souvent réalistes, et il y en a toujours une de plus : elles prenaient du temps, à la conception comme aux relectures, pour des corrections peu utiles.

Cette fiche reprend la décision de la 0034 et ne change que ce point.

## Critères du choix
- Ceux de la 0034 : tout ce que crée une session est relu par un agent qui ne part pas de son contexte ; une seule règle, qui dit quand s'arrêter ; moins de tours de relecture IA ; durée et quota raisonnables pour une seule personne.
- Une limite claire à la recherche des cas, sans rien relâcher sur la sécurité ni sur les données enregistrées.

## Options étudiées
- Continuer à chercher ce que la personne peut faire après une erreur gérée.
- Ne plus le chercher, sauf pour la sécurité, une fuite de données ou la perte de ce qui était déjà enregistré.

Les options sur l'organisation des relectures sont dans la 0034.

## Décision
Ne plus chercher ce que la personne fait sur le site ou dans l'extension après une erreur gérée, à toutes les étapes d'un ticket, sauf pour la sécurité, une fuite de données ou la perte de ce qui était déjà enregistré. Le texte de la règle est dans le `CLAUDE.md` du workspace. Ce que l'erreur elle-même laisse en mauvais état dans le site reste cherché, comme tout bug.

Le reste de la décision de la 0034 est repris :
- un agent indépendant relit la proposition de chaque ticket, son travail et chaque lot de corrections qui change le sens d'un texte ou du code, chaque fois sur le ticket entier ;
- une remarque bloquante fondée relance un passage ; s'il en reste une au troisième, le développeur choisit la suite ;
- le premier passage sur le travail est fait par deux relecteurs en même temps ; le deuxième a lieu aussi sans remarque bloquante quand les corrections du premier changent le sens ;
- une correction simplifie avant d'ajouter, et une remarque bloquante ne s'écarte qu'avec une preuve ;
- un cas improbable, sans enjeu de sécurité, de fuite ni de perte de données, n'est ni une remarque, ni une limite à écrire, et un texte sur la façon de travailler sur un ticket ne se relit pas à la recherche de cas rares ;
- pour les autres cas, la recherche reste entière pour le code, les données, la sécurité, les procédures du serveur et la mise en production ;
- ce que la 0034 garde des fiches [0024](0024-relecture-locale-avant-l-envoi.md) et [0027](0027-relecture-de-la-proposition.md) (fin de sa section « Décision ») reste vrai.

Le fonctionnement détaillé est dans le skill `workflow-github` (`relectures.md`).

## Conséquences
- Moins de cas à étudier à chaque étape d'un ticket.
- Ce que la personne fait après une erreur gérée peut lui poser un problème qui n'aura été ni traité ni annoncé : il se règle s'il se produit.
- Les autres conséquences de la 0034 restent vraies.

## Avantages et inconvénients des options
### Continuer à chercher
- Avantage : quelques suites gênantes sont trouvées avant la mise en production.
- Inconvénient : une recherche sans fin, et des corrections qui créent à leur tour des remarques.

### Ne plus chercher, avec ces exceptions
- Avantage : une limite simple, la même pour toutes les étapes.
- Inconvénient : une suite gênante peut n'être découverte qu'à l'usage.

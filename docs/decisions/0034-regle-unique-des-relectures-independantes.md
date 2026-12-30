# 0034. Une règle unique pour les relectures indépendantes d'un ticket : proposition, travail et corrections

- **État** : remplacée par [0037](0037-relectures-sans-la-suite-d-une-erreur-geree.md)
- **Date** : 2026-12-28
- **Tickets** : [dramatoons-workspace#272](https://github.com/remi-leconte/dramatoons-workspace/issues/272), [dramatoons-workspace#274](https://github.com/remi-leconte/dramatoons-workspace/issues/274)
- **Remplace** : [0024](0024-relecture-locale-avant-l-envoi.md) et [0027](0027-relecture-de-la-proposition.md)

## Contexte
Des agents indépendants relisaient déjà la proposition des tickets à risque ([0027](0027-relecture-de-la-proposition.md)) et le travail à la fin du développement ([0024](0024-relecture-locale-avant-l-envoi.md)), chacun avec sa propre règle d'arrêt. Les corrections faites ensuite dans la documentation, et les petites corrections de code, n'étaient relues que par la session qui les avait écrites. Une correction qui ajoute un cas crée souvent la remarque suivante : une pull request de documentation a demandé neuf tours de relecture IA, avec neuf remarques sur un même paragraphe.

Deux mesures ont été faites le 2026-12-28 :
- sur 43 remarques de la relecture IA faites après une première correction, dans sept pull requests de documentation, environ 24 portent sur un texte que les corrections venaient de changer ; les autres étaient là depuis le début ;
- `relecteur`, relancé sur dix états passés pris juste après une correction (sept tickets), retrouve 8 des 19 remarques du tour suivant, dont 2 des 4 bloquantes ; il les retrouve toutes dans 4 cas sur 10.

Pendant ce ticket, la règle a été appliquée à elle-même, et sa pull request a quand même été bloquée plusieurs fois. Plusieurs remarques bloquantes venaient de phrases ajoutées pour répondre à des cas rares, que les consignes demandaient de chercher, puis de traiter ou d'écrire comme limites, même dans un texte sur la façon de travailler. Chaque phrase ajoutée créait la remarque suivante.

## Critères du choix
- Tout ce que crée une session est relu par un agent qui ne part pas de son contexte.
- Une seule règle, facile à retenir, qui dit quand s'arrêter : un relecteur trouve toujours quelque chose.
- Moins de tours de relecture IA, qui reste seule juge avant la fusion.
- Durée et quota raisonnables pour un projet tenu par une seule personne.

## Options étudiées
- Garder les règles en place, les corrections de documentation étant relues par la session seule.
- Relire seulement ce que les corrections ont changé.
- Relancer un agent tant qu'il reste une remarque bloquante, sans limite.
- Relire la proposition des seuls tickets à risque.
- Une règle unique : tout est relu en entier, une remarque bloquante relance un passage, trois passages au plus.
- Sur les cas improbables : continuer à les signaler et à les écrire comme limites, ou ne plus en faire des remarques.

## Décision
La règle unique. Un agent indépendant relit la proposition de chaque ticket, son travail et chaque lot de corrections qui change le sens d'un texte ou du code, chaque fois sur le ticket entier. Une remarque bloquante fondée relance un passage ; s'il en reste une au troisième, le développeur choisit la suite. Le premier passage sur le travail est fait par deux relecteurs en même temps, dont les remarques se complètent et se corrigent en une fois ; le deuxième a lieu aussi sans remarque bloquante quand les corrections du premier changent le sens, car une telle correction peut créer un nouveau défaut. Une correction simplifie avant d'ajouter, et une remarque bloquante ne s'écarte qu'avec une preuve.

Les relectures, par les agents comme par la relecture IA, ne cherchent plus que les cas utiles : un cas improbable, sans enjeu de sécurité, de fuite ni de perte de données, n'est ni une remarque, ni une limite à écrire. Un texte sur la façon de travailler sur un ticket ne se relit pas à la recherche de cas rares. La recherche reste entière pour le code, les données, la sécurité, les procédures du serveur et la mise en production.

Relire toutes les propositions et les petites corrections de code vient du principe que tout est relu, pas des mesures, qui ne portent que sur des corrections faites surtout dans la documentation.

Restent vrais des fiches remplacées :
- `relecteur` et `relecteur-proposition` s'ajoutent à la relecture IA, sans verdict, check ni fusion : la fiche [0002](0002-relecture-ia-des-pr.md), qui écarte un agent local comme juge, reste valable ;
- les agents de relecture sont en lecture seule par leur consigne, pas par un réglage : leur outil Bash et `gh` ne sont pas restreints, écart accepté avec le critère de la fiche 0002 (un relecteur qui ne peut rien modifier) ;
- `relecteur-proposition` ne lit que les tickets du responsable du projet, sans leurs commentaires, et aucun site, pour qu'un texte écrit par un inconnu ne puisse pas lui donner d'instructions ; là aussi, seule sa consigne l'interdit ;
- les oublis qui ne demandent aucun jugement sont refusés par des hooks git ou signalés par un script avant l'envoi, pas par une relecture ;
- une proposition validée n'est rouverte par la session que pour un défaut qui oblige à changer ce qui a été validé, ou si le projet a changé depuis sur ce qu'elle touche.

Le fonctionnement détaillé est dans le skill `workflow-github` (`relectures.md`).

## Conséquences
- De trois à sept relectures par ticket jusqu'à la fin du développement tant qu'aucun changement demandé par le développeur n'ouvre un nouveau compte, puis une à trois par lot de corrections, d'environ deux à trois minutes chacune sans compter le traitement des remarques, sur le quota de l'abonnement.
- Un cas improbable qui se produit quand même n'aura été ni traité ni annoncé : il se règle à ce moment-là.
- Des tours de relecture IA resteront nécessaires : à l'essai, un passage retrouve un peu moins de la moitié des remarques du tour suivant. Il en fait aussi d'autres, environ quatre, à traiter comme les autres.
- Les corrections des remarques mineures du dernier passage ne sont relues que par la session qui les a faites : c'est ce qui permet de s'arrêter.
- Quand une relecture est impossible (quota, panne), ou pour un correctif urgent, le développeur choisit d'attendre ou de continuer, même pour une proposition.
- La consigne d'un agent est lue dans la copie de travail : quand un ticket la modifie, `relecteur` et `relecteur-proposition` la comparent à celle de `main` et suivent celle de `main`. `testeur` ne fait pas cette comparaison.
- L'essai porte sur peu de tickets et a été jugé par la session qui a proposé la règle : ses chiffres sont un ordre de grandeur. L'effet se vérifie sur les pull requests suivantes du workspace.

## Avantages et inconvénients des options
### Garder les règles en place
- Avantage : aucun coût de plus.
- Inconvénient : la session ne voit pas les défauts que créent ses corrections ; plusieurs règles d'arrêt à retenir.

### Relire seulement ce que les corrections ont changé
- Avantage : passage plus court.
- Inconvénient : manque les défauts présents depuis le début, près de la moitié des remarques suivantes, et les phrases devenues fausses ailleurs.

### Relancer sans limite
- Avantage : aucune remarque bloquante connue ne reste.
- Inconvénient : peut durer longtemps ; des remarques bloquantes répétées montrent souvent une mauvaise solution, qu'une correction de plus ne répare pas.

### Relire la proposition des seuls tickets à risque
- Avantage : pas de relecture sur les petits tickets, où le gain est sans doute faible.
- Inconvénient : le tri est un jugement, fait par la session qui a écrit la proposition.

### Une règle unique
- Avantage : un seul principe pour tout ce qui est créé, et une fin claire.
- Inconvénient : plus de relectures par ticket, dont certaines ne trouveront rien.

### Continuer à signaler les cas improbables
- Avantage : ce que le site ne traite pas est écrit.
- Inconvénient : il y en a toujours un de plus, et chaque limite écrite est un texte à relire, qui attire à son tour des remarques.

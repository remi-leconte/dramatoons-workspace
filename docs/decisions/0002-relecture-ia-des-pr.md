# 0002. Relecture IA de chaque pull request dans GitHub Actions

- **État** : acceptée
- **Date** : 2026-11-19 ; évolutions le 2026-12-03 (gravité des remarques) et le 2026-12-11 (relecteur commun)
- **Tickets** : [dramatoons-front#166](https://github.com/remi-leconte/dramatoons-front/issues/166) ; gravité des remarques : [dramatoons-front#216](https://github.com/remi-leconte/dramatoons-front/issues/216), [dramatoons-api#174](https://github.com/remi-leconte/dramatoons-api/issues/174), [dramatoons-browser-extension#23](https://github.com/remi-leconte/dramatoons-browser-extension/issues/23) ; relecteur commun : [dramatoons-workspace#23](https://github.com/remi-leconte/dramatoons-workspace/issues/23), [dramatoons-workspace#29](https://github.com/remi-leconte/dramatoons-workspace/issues/29)

## Contexte
Le code est écrit par Claude Code et validé par le développeur avant le commit ; le développeur ne relit pas les pull requests. Une seconde lecture, indépendante de la session qui a écrit le code, doit vérifier chaque PR avant sa fusion, en priorité sur la sécurité et les règles métier. Du 2026-11-09 au 2026-11-19, cette lecture était faite par un agent local (`relecteur-pr`), lancé par la session de développement elle-même.

## Critères du choix
- Aucune PR fusionnée sans relecture, sans dépendre de la discipline de la session qui l'a écrite.
- Relecteur isolé : il ne peut rien modifier, et la PR relue ne peut pas changer ses consignes.
- Mêmes consignes pour tous les dépôts.
- Coût limité : la relecture consomme le quota de l'abonnement Claude.

## Options étudiées
- Agent local `relecteur-pr`, lancé par la session de développement, qui fusionnait les PR sans remarque (2026-11-09).
- Relecture dans GitHub Actions, sous la forme d'un check obligatoire de la PR.
- Relecture des PR par le développeur : non documentée.

Puis, pour la relecture dans GitHub Actions :
- bloquer à toute remarque, ou classer les remarques en bloquantes et mineures, les mineures ne bloquant que pendant 2 tours ;
- un relecteur copié dans chaque dépôt, ou un relecteur commun dans le workspace, appelé par les autres dépôts.

## Décision
La relecture IA tourne dans GitHub Actions, à chaque PR, et donne un check exigé par les règles de protection des branches (par la règle seule pour la documentation d'exploitation, dépôt privé sans protection de branche). Le relecteur est commun, écrit une fois dans le workspace, avec ses consignes (`relecture/consignes.md`). Il classe chaque remarque : une remarque bloquante bloque toujours, une remarque mineure pendant 2 tours seulement.

Le fonctionnement détaillé est dans le skill `ci-livraison` (`relecture-ia.md`).

## Conséquences
- Une PR ne se fusionne qu'avec un check de relecture vert.
- Les PR d'un ticket s'ouvrent en brouillon puis passent prêtes ensemble, pour que chaque relecture lise les PR liées.
- Une modification du relecteur vaut, dès sa fusion, pour tous les dépôts ; elle n'est jamais relue avec les consignes qu'elle modifie, mais une PR qui modifie le workflow de relecture est relue par sa propre version de ce workflow : la relecture bloque tout affaiblissement, sauf s'il est demandé par le ticket.
- Chaque tour consomme le quota de l'abonnement : la taille des tickets et le nombre de relances comptent.
- Les remarques mineures ne bloquent plus indéfiniment, au prix de petites imperfections laissées passer après 2 tours.

## Avantages et inconvénients des options
### Agent local `relecteur-pr`
- Avantage : rien à installer dans GitHub.
- Inconvénient : lancé par la session qui a écrit le code, et sans check sur la PR (front#166) ; il fusionnait lui-même.

### Relecture dans GitHub Actions
- Avantage : check obligatoire, relecteur en lecture seule, configuration de la PR non chargée, remarques publiées sur la PR.
- Inconvénient : workflow à maintenir ; un tour par push, chacun sur le quota de l'abonnement ; GitHub exécute le workflow de relecture de la PR elle-même, donc une PR qui le modifie change sa propre relecture (les consignes demandent de bloquer tout affaiblissement du relecteur).

### Relecture par le développeur
- Non documentée.

### Bloquer à toute remarque
- Avantage : rien ne passe sans correction.
- Inconvénient : des tours répétés pour des remarques de style.

### Remarques classées, mineures limitées à 2 tours
- Avantage : la sécurité et les règles métier bloquent toujours ; moins de tours.
- Inconvénient : une remarque mineure peut rester non corrigée.

### Relecteur copié dans chaque dépôt
- Avantage : chaque dépôt est autonome.
- Inconvénient : copies à tenir identiques, qui divergent.

### Relecteur commun
- Avantage : écrit une fois, appliqué partout.
- Inconvénient : une erreur dans le relecteur touche tous les dépôts à la fois.

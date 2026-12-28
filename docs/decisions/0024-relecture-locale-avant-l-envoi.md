# 0024. Relecture locale par des agents indépendants, et contrôles automatiques, avant l'envoi en relecture IA

- **État** : remplacée par [0034](0034-regle-unique-des-relectures-independantes.md)
- **Date** : 2026-12-25
- **Tickets** : [dramatoons-workspace#226](https://github.com/remi-leconte/dramatoons-workspace/issues/226), [dramatoons-workspace#228](https://github.com/remi-leconte/dramatoons-workspace/issues/228)

## Contexte
La relecture IA de chaque pull request ([0002](0002-relecture-ia-des-pr.md)) trouvait beaucoup de problèmes qui auraient pu l'être avant l'envoi : documentation pas mise à jour partout, cas rares non écrits comme limites, garanties trop larges, oublis dans le suivi des tickets. Chaque remarque coûte un tour de relecture de plus, qui relit toutes les PR du ticket et consomme le quota de l'abonnement. Avant ce choix, le travail d'un ticket de l'API ou du front n'était relu, avant sa présentation au développeur, que par ses tests ; celui du workspace, de l'exploitation et du modèle du proxy était relu par la session même qui l'avait écrit, sans sous-agent.

## Critères du choix
- Trouver avant l'envoi le plus possible des remarques que ferait la relecture IA, mesuré sur d'anciens tickets.
- Un relecteur qui ne part pas du contexte de la session qui a écrit le travail.
- La relecture IA reste seule juge avant la fusion : rien ne la remplace ni ne l'affaiblit.
- Durée et quota raisonnables pour un projet tenu par une seule personne.
- Ce qui ne demande aucun jugement est contrôlé par un outil, pas par une relecture.

## Options étudiées
- Relecture par la session qui a écrit le travail, avec les consignes de la relecture IA.
- Un agent relecteur, lancé une fois.
- Deux agents relecteurs lancés en même temps, puis un sur le travail corrigé, puis un troisième seulement s'il reste une remarque bloquante.
- Un relecteur général et un relecteur spécialisé dans la documentation.
- Pour les oublis mécaniques : relecture, ou contrôles automatiques (hooks git au commit, script avant l'envoi).

## Décision
Un agent `relecteur`, en lecture seule, applique les consignes de la relecture IA en vigueur et une méthode fixe, sur tous les dépôts du ticket ensemble : deux en même temps au premier passage, un au deuxième, un troisième seulement si le deuxième a trouvé une remarque bloquante. Sur trois anciens tickets, une première méthode retrouvait la moitié des remarques de l'époque ; la méthode retenue en retrouve près des trois quarts avec deux relecteurs, et le relecteur spécialisé n'apportait pas plus qu'un second relecteur général. Les oublis mécaniques (préfixe du commit, taille des fichiers chargés en entier, règles qui ne visent aucun fichier, PR manquantes ou mal citées) sont refusés par des hooks git dans tous les dépôts, ou signalés par un script avant l'envoi.

Le fonctionnement détaillé est dans le skill `workflow-github` (étapes 2 et 4 du cycle d'un ticket).

## Conséquences
- `relecteur` s'ajoute à la relecture IA sans la remplacer : il ne donne aucun verdict, ne pose aucun check et ne fusionne rien. L'option écartée par [0002](0002-relecture-ia-des-pr.md), un agent local lancé par la session qui avait écrit le code, était la seule relecture des PR, sans check, et fusionnait lui-même ; `relecteur`, lui aussi lancé par cette session, ne fait que s'ajouter à la relecture IA, qui reste le check exigé avant la fusion.
- `relecteur` est en lecture seule par sa consigne, pas par un réglage : son outil Bash n'est pas restreint, comme pour `testeur`, et `gh` y a les droits d'écriture. C'est un écart accepté avec le critère « il ne peut rien modifier » de [0002](0002-relecture-ia-des-pr.md), sans effet sur la relecture IA, qui reste seule juge.
- La relecture IA fera encore des remarques : la relecture locale ne trouve pas tout, ni les mêmes choses à chaque passage.
- Trois ou quatre relectures de plus par ticket à la fin du développement, plus une à chaque modification faite ensuite qui change une règle métier ou une cinquantaine de lignes, sur le quota de l'abonnement, en échange de tours de relecture IA évités.
- La consigne de `relecteur` est lue dans la copie de travail : un ticket qui la modifie est relu par sa version modifiée ; le relecteur compare alors sa consigne à celle de `main`, et la relecture IA reste juge de ce changement.
- Les hooks refusent des commits dans tous les dépôts, y compris un commit sans rapport quand une règle vise un fichier disparu.

## Avantages et inconvénients des options
### Relecture par la session qui a écrit le travail
- Avantage : aucun coût de plus.
- Inconvénient : la session ne voit plus ce qu'elle a oublié ; elle relisait sans méthode fixe.

### Un agent relecteur, lancé une fois
- Avantage : regard indépendant, coût faible.
- Inconvénient : un passage ne trouve pas les mêmes choses d'une fois à l'autre, ni les défauts introduits par les corrections.

### Deux relecteurs, puis un, puis un troisième si besoin
- Avantage : le plus de remarques retrouvées à l'essai ; le passage sur le travail corrigé trouve les défauts introduits par les corrections.
- Inconvénient : 10 à 25 minutes et trois ou quatre relectures par ticket.

### Relecteur général et relecteur spécialisé
- Avantage : un regard dédié à la documentation.
- Inconvénient : à l'essai, pas plus de remarques qu'un second relecteur général, et deux consignes à tenir.

### Contrôles automatiques pour les oublis mécaniques
- Avantage : sûrs et immédiats, sans quota.
- Inconvénient : des scripts à maintenir, qui ne voient que ce qu'on leur a appris à chercher.

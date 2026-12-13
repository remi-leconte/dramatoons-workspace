# 0006. Un dépôt par partie, et un workspace commun

- **État** : acceptée
- **Date** : 2026-11-06, création du workspace ; la séparation du site et de l'API en deux dépôts date de leur création (2026-05 et 2026-06), sans trace de sa raison. Évolutions le 2026-12-05 (tickets fonctionnels) et le 2026-12-11 (workspace sous ticket).
- **Tickets** : tickets fonctionnels : [dramatoons-workspace#4](https://github.com/remi-leconte/dramatoons-workspace/issues/4) ; workspace sous ticket : [dramatoons-workspace#23](https://github.com/remi-leconte/dramatoons-workspace/issues/23)

## Contexte
Le projet a plusieurs parties : l'API, le site, l'extension navigateur, la documentation d'exploitation (privée) et le modèle du proxy (public). Chacune vit dans son propre dépôt git. Les instructions de Claude Code, les règles métier, le workflow et les consignes de relecture valent pour toutes, et un même besoin touche souvent plusieurs dépôts à la fois.

## Critères du choix
- Écrire une seule fois ce qui est commun (règles métier, workflow, relecture).
- Pouvoir rendre un dépôt privé sans cacher les autres.
- Livrer chaque partie à son rythme (une release pour l'API et le site, `main` pour l'extension).
- Suivre un besoin qui touche plusieurs dépôts comme un seul ticket.

## Options étudiées
- Un dépôt par partie, et un dépôt workspace commun à la racine, qui contient la configuration de Claude Code et les éléments communs, et ignore les autres dépôts clonés dans ses sous-dossiers.
- Les éléments communs recopiés dans chaque dépôt (situation du relecteur IA avant le 2026-12-11, workspace#23).
- Un seul dépôt pour tout le projet : non documentée.

Puis, pour les tickets qui touchent plusieurs dépôts :
- un ticket principal dans le dépôt du site, avec des sous-tickets dans les autres (avant le 2026-12-05) ;
- un ticket fonctionnel dans le workspace, sans terme technique, avec un ticket technique par dépôt touché.

## Décision
Un dépôt par partie, et le workspace commun `dramatoons-workspace`. Il porte le `CLAUDE.md` général, les skills (règles métier, workflow, CI et livraison), les agents, les consignes et le relecteur IA commun, et les tickets fonctionnels. `clone-all.sh` clone les autres dépôts dans ses sous-dossiers. Chaque ticket a un ticket fonctionnel dans le workspace, dont les tickets techniques, un par dépôt touché, sont les sous-tickets. Depuis le 2026-12-11, le workspace se modifie lui aussi par ticket et PR relue.

## Conséquences
- Un changement se commite dans le dépôt du dossier concerné, jamais à la racine pour un autre dépôt.
- Un ticket qui touche plusieurs dépôts a une PR par dépôt ; la relecture lit les PR liées, et elles sont fusionnées ensemble.
- Les numéros de tickets sont propres à chaque dépôt : une branche porte celui du ticket technique de son dépôt.
- La documentation d'exploitation reste privée, alors que le reste est public.
- Un nouveau poste doit lancer `clone-all.sh` pour retrouver l'arborescence et le contrôle des messages de commit.

## Avantages et inconvénients des options
### Un dépôt par partie et un workspace commun
- Avantage : le commun est écrit une fois ; visibilité et livraison propres à chaque dépôt.
- Inconvénient : plusieurs PR et sous-tickets par ticket ; dépôts à cloner au bon endroit.

### Éléments communs recopiés dans chaque dépôt
- Avantage : chaque dépôt se suffit à lui-même.
- Inconvénient : les copies divergent ; chaque correction est à refaire partout.

### Un seul dépôt
- Non documentée.

### Ticket principal dans le dépôt du site
- Avantage : pas de dépôt de plus pour les tickets.
- Inconvénient : le besoin et la recette sont mêlés au travail technique d'un seul dépôt.

### Ticket fonctionnel dans le workspace
- Avantage : un ticket lisible sans connaître le code, sur lequel se fait la recette, avec un ticket technique par dépôt.
- Inconvénient : un ticket de plus à créer et à faire avancer à la main.

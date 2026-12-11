# Workspace, exploitation et modèle du proxy

Le workspace (`dramatoons-workspace`, la racine), l'exploitation (`dramatoons-exploitation`, privé, `exploitation/`) et le modèle public du proxy (`skeleton-reverse-proxy`) n'ont ni release, ni recette, ni déploiement automatiques. Toute modification, même d'une phrase, passe par un ticket.

- **Tickets** : le ticket fonctionnel (workspace) et un sous-ticket par dépôt touché. Quand le ticket modifie le workspace lui-même, il y a son propre sous-ticket, distinct du ticket fonctionnel : c'est lui qui porte la branche, les commits et la PR. Champ Release : la version en cours, comme les autres tickets.
- **Branches et PR** (workspace ; exploitation et modèle du proxy après workspace#29) : la branche de ticket (`<technical label>/#<id>-<description>`) part de `main`, et sa PR vise `main`. Le cycle d'un ticket est le même (brouillon, `gh pr ready`, checks, fusion par Claude avec les PR liées, l'API d'abord). Commits avec le préfixe `<label>(#<id>):`, comme dans les dépôts de code.
- **Relecture IA** : le relecteur commun (`.github/workflows/relecture.yml` du workspace) relit chaque PR vers `main` du workspace.
- **Exploitation et modèle du proxy, jusqu'à workspace#29** : pas encore de relecteur ; par exception, « je valide le ticket xxx » vaut demande de commiter directement sur `main`, avec le sous-ticket dans le préfixe. Le hook `commit-msg` n'y est pas encore branché (workspace#29) : le préfixe, la longueur et l'absence de `Co-Authored-By` s'y vérifient à la main.
- **Statuts**, posés à la main par Claude : `In QA` à la fusion (l'utilisateur recette alors `main`), `Done` quand l'utilisateur a validé la recette du ticket fonctionnel ; le ticket fonctionnel suit [ticket-fonctionnel.md](ticket-fonctionnel.md), « Statuts ».

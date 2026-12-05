# Ticket fonctionnel

Tout ticket a un ticket fonctionnel, même un ticket purement technique (CI, refactor, infra, hotfix) : il y a presque toujours quelque chose à recetter. Il dit ce qu'on fait, pourquoi, où, et ce qu'il faudra recetter, sans entrer dans le code. Ses sous-tickets sont les tickets techniques, un par dépôt concerné (API, front, extension), tous au même niveau.

## Création
- Dans `dramatoons-workspace`, à partir d'un modèle de `.github/ISSUE_TEMPLATE/` : `evolution.md` (nouveau besoin, changement, ticket technique) ou `anomalie.md` (problème constaté). Claude suit le modèle et crée le ticket avec `gh issue create -R remi-leconte/dramatoons-workspace --title … --body-file …`.
- Ajouté au projet avec sa Release, celle de ses tickets techniques, et ses Functional labels ; pas de Technical label : il n'a ni branche ni PR.
- Les tickets techniques s'y rattachent comme sous-tickets : `gh api -X POST repos/remi-leconte/dramatoons-workspace/issues/<n>/sub_issues -F sub_issue_id=<id>`, où `<id>` est l'identifiant interne du ticket technique (`gh api repos/remi-leconte/<dépôt>/issues/<numéro> --jq .id`), pas son numéro.

## Écriture : pour quelqu'un qui connaît le métier, pas le code
- Aucun terme technique : ni fichier, classe, composant, endpoint, champ, table, code HTTP, ni « API », « front », « base », « migration », « requête ». On parle de pages, boutons, messages, rôles (visiteur, lecteur, modérateur, administrateur), webtoons, suivis, bibliothèque, catalogue, extension.
- **Critères d'acceptation** : numérotés, au format « Étant donné… quand… alors… », un comportement observable chacun, cas refusés compris. Ce que le ticket ne change pas mais qu'on pourrait croire touché a aussi son critère (exemple : un compte qui a déjà un mot de passe court peut toujours se connecter).
- **Décision métier** : ce que le ticket technique aurait tranché seul (quoi garder, quoi afficher, quel message) va dans « À trancher » jusqu'à la réponse de l'utilisateur, puis dans les critères.
- **Ticket technique sans changement visible** : « Besoin » donne la raison (fiabilité, sécurité, maintenance, coût), « Attendu » dit « Rien de visible » et ce qui change en coulisse, la recette est la non-régression des pages concernées.
- **Recette** : les étapes à suivre sur le staging (pour l'extension : la version de `main` chargée dans le navigateur), et ce qui ne se vérifie pas à la main, avec la façon dont c'est vérifié (tests automatiques, contrôle par Claude). Un critère qui ne se vérifie qu'en production est dit comme tel.
- **Limites acceptées** : dites en termes métier ; leur détail technique reste dans le ticket technique.

## Dans le cycle d'un ticket
- **Étape 1** : Claude propose d'abord le ticket fonctionnel, puis les tickets techniques qui le réalisent, dans la conversation ; l'utilisateur valide les deux.
- **Étape 2** : Claude crée le ticket fonctionnel, puis les tickets techniques rattachés. Il donne à `testeur` le ticket fonctionnel et les tickets techniques : chaque critère d'acceptation que le diff touche est un cas à couvrir.
- **Étape 4** : le ticket fonctionnel est relu contre le diff, comme les tickets techniques : un critère changé en route y est corrigé. Un critère qui crée ou change une règle métier met à jour le skill `regles-metier` dans le ticket technique.
- **Relecture IA** : le workflow rassemble le ticket fonctionnel (parent du ticket de la PR) et tous ses tickets techniques. Le ticket fonctionnel n'a jamais de PR : la ligne `dramatoons-workspace` de `pr-liees-manquantes.txt` n'est pas une remarque (`relecture/consignes.md`).

## Statuts
Aucun workflow ne touche le ticket fonctionnel : Claude le fait avancer à la main, au même moment que ses tickets techniques. Il n'est jamais plus avancé que le moins avancé d'entre eux, sauf pour la recette, qui se fait sur lui.

| Moment | Ticket fonctionnel | Tickets techniques |
| --- | --- | --- |
| Création | `Backlog` (Claude) | `Backlog` (Claude) |
| Début du développement | `In Progress`, attribué à `remi-leconte` (Claude) | idem (Claude) |
| PR ouvertes / check rouge | `In Review` / `In Progress`, ou `Rework` s'il est déjà passé par la recette (Claude) | idem (Claude) |
| Tous les tickets techniques en `In QA` (après le déploiement de la recette, ou la fusion pour l'extension) | `In QA` (Claude, quand il a vérifié les tickets techniques) | `In QA` (workflow ; Claude pour l'extension) |
| Recette réussie | `Ready to Deploy` (l'utilisateur) | `Ready to Deploy` (Claude, dès qu'il le voit et au plus tard à « je valide la recette ») : le job de production ne passe en `Done` que les tickets dans ce statut |
| Recette échouée | `Rework` (l'utilisateur) | `Rework` pour ceux à reprendre (Claude, après en avoir discuté) |
| Mise en production | `Done` (Claude, quand tous ses tickets techniques le sont, et après la confirmation de l'utilisateur pour un critère qui ne se vérifie qu'en production) | `Done` (workflow ; Claude pour l'extension, à sa publication) |

## Ancien fonctionnement
Un ticket créé avant ce fonctionnement (ticket principal dans `dramatoons-front`, sous-tickets dans les autres dépôts, pas de ticket fonctionnel) le garde jusqu'à sa fin : l'utilisateur y recette le ticket principal, Claude reporte sur ses sous-tickets, et le ticket principal n'est jamais plus avancé que le moins avancé d'entre eux.

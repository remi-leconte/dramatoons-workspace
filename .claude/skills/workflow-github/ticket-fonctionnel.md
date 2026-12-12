# Ticket fonctionnel

Tout ticket a un ticket fonctionnel, même un ticket purement technique (CI, refactor, infra, hotfix) : il y a presque toujours quelque chose à recetter. Il dit ce qu'on fait, pourquoi, où, et ce qu'il faudra recetter, sans entrer dans le code. Ses sous-tickets sont les tickets techniques, un par dépôt touché (API, front, extension, workspace, exploitation, modèle du proxy), tous au même niveau ; quand le ticket modifie le workspace, son sous-ticket dans le workspace porte la PR ([depots-main.md](depots-main.md)).

## Création
- Dans `dramatoons-workspace`, à partir d'un modèle de `.github/ISSUE_TEMPLATE/` : `evolution.md` (nouveau besoin, changement, ticket technique) ou `anomalie.md` (problème constaté). Claude suit le modèle et crée le ticket avec `gh issue create -R remi-leconte/dramatoons-workspace --title … --body-file …`.
- Ajouté au projet avec sa Release, celle de ses tickets techniques, et ses Functional labels (ci-dessous) ; pas de Technical label : il n'a ni branche ni PR.
- Les tickets techniques s'y rattachent comme sous-tickets : `gh api -X POST repos/remi-leconte/dramatoons-workspace/issues/<n>/sub_issues -F sub_issue_id=<id>`, où `<id>` est l'identifiant interne du ticket technique (`gh api repos/remi-leconte/<dépôt>/issues/<numéro> --jq .id`), pas son numéro.

## Functional labels
Champ à plusieurs valeurs du projet, rempli par Claude à la création du ticket fonctionnel (les tickets techniques ne le remplissent pas). Chaque valeur a sa description dans le projet. On met :
- **une nature** : Nouvelle fonctionnalité, Amélioration, Nouvelle règle métier, Suppression (modèle évolution) ; Anomalie, Problème d'affichage, Règle métier non respectée (modèle anomalie) ; Sans changement visible (travail de fond) ; Question / à étudier ;
- **une gravité**, pour une anomalie seulement : Critique, Majeur, Mineur. Elle dit l'effet pour l'utilisateur ; quand la traiter relève du champ Priority ;
- **une ou plusieurs parties concernées** : Compte, Bibliothèque et suivis, Catalogue et webtoons, Recherche, Administration, Extension navigateur, Site web (le site en général, sans partie précise) ; plus Sécurité si le ticket touche aux données exposées, aux mots de passe ou aux droits d'accès.

`gh project item-edit` ne sait pas écrire un champ à plusieurs valeurs : passer par `gh api graphql`, mutation `updateProjectV2ItemFieldValue` avec `value: {multiSelectOptionIds: [...]}` (champ `PVTMSF_lAHOAjbdoM4BgsYhzho02fY`). Les identifiants des valeurs se lisent par `node(id: "<champ>") { ... on ProjectV2MultiSelectField { multiSelectOptions { id name } } }`.

## Écriture : pour quelqu'un qui connaît le métier, pas le code
- **Seulement ce qui intéresse le lecteur** (métier, utilisateur, testeur) : ce qu'il voit, ce qu'il fait, ce qu'il vérifie. Pas le travail de mise en place (commandes, réglages du serveur, étapes de l'administrateur) : il va dans le ticket technique. Un ticket fonctionnel n'est pas une documentation.
- **Jamais Claude** : ni nommé, ni décrit (« contrôle par Claude », « Claude fournit… »). Quand le testeur doit transmettre ou recevoir quelque chose de technique (un code, un fichier de réglage), c'est « à un administrateur » ou « d'un administrateur » ; un contrôle qui n'est pas à la main se dit sans dire qui le fait (« vérifié par les tests automatiques », « vérifié sur le serveur »).
- Aucun terme technique : ni fichier, classe, composant, endpoint, champ, table, code HTTP, ni « API », « front », « base », « migration », « requête ». On parle de pages, boutons, messages, rôles (visiteur, lecteur, modérateur, administrateur), webtoons, suivis, bibliothèque, catalogue, extension.
- **Critères d'acceptation** : numérotés, au format « Étant donné… quand… alors… », un comportement observable chacun, cas refusés compris. Ce que le ticket ne change pas mais qu'on pourrait croire touché a aussi son critère (exemple : un compte qui a déjà un mot de passe court peut toujours se connecter).
- **Décision métier** : ce que le ticket technique aurait tranché seul (quoi garder, quoi afficher, quel message) va dans « À trancher » jusqu'à la réponse de l'utilisateur, puis dans les critères.
- **Ticket technique sans changement visible** : « Besoin » donne la raison (fiabilité, sécurité, maintenance, coût), « Attendu » dit « Rien de visible » et ce qui change en coulisse, la recette est la non-régression des pages concernées.
- **Recette** : les étapes à suivre sur le staging (pour l'extension : la version de `main` chargée dans le navigateur), et ce qui ne se vérifie pas à la main, avec la façon dont c'est vérifié (tests automatiques, contrôle sur le serveur). Un critère qui ne se vérifie qu'en production est dit comme tel.
- **Cases de la recette** : chaque ligne de la liste « Recette » commence par une case vide (`- [ ] `), que seul l'utilisateur coche en recettant. Avant de modifier le texte d'un ticket, Claude le relit juste avant d'écrire et garde les cases cochées (`- [x] `) des lignes conservées ; une ligne cochée reformulée garde sa case si son sens ne change pas, sinon elle repart vide et Claude le signale à l'utilisateur. Limite : une case cochée pendant les quelques secondes de l'écriture peut être perdue ; la vérifier après chaque modification du ticket.
- **Limites acceptées** : dites en termes métier ; leur détail technique reste dans le ticket technique.

## Taille d'un ticket
Plus un ticket est gros, plus les rondes de relecture IA sont nombreuses et coûteuses. Trois signaux (pas des limites : l'utilisateur décide) font proposer un découpage à l'étape 1 :
- **plus d'un domaine** du tableau ci-dessous, sauf un second domaine qui ne fait qu'utiliser le premier (le front qui appelle l'endpoint créé dans le même ticket) ;
- **plus de 5 ou 6 règles métier** ajoutées ou modifiées ;
- **plus d'environ 300 lignes modifiées dans des fichiers existants**, tests non compris (un fichier nouveau ne compte pas, mais au-delà d'environ 300 lignes c'est aussi à discuter).

| Dépôt | Domaines |
| --- | --- |
| API | droits et visibilité (voters, `security`) ; données (entités, migrations) ; listings et requêtes ; comptes et session |
| Front | écrans et composants ; appels à l'API et session ; routes et gardes |
| Extension | correspondance des titres ; script dans la page ; arrière-plan (activation, session, concurrence) ; fenêtre |
| Tous | CI et workflows ; déploiement |

## Dans le cycle d'un ticket
- **Étape 1** : Claude propose d'abord le ticket fonctionnel, puis les tickets techniques qui le réalisent, dans la conversation ; l'utilisateur valide les deux.
- **Étape 2** : Claude crée le ticket fonctionnel, puis les tickets techniques rattachés. Il donne à `testeur` le ticket fonctionnel et les tickets techniques : chaque critère d'acceptation que le diff touche est un cas à couvrir.
- **Étape 4** : le ticket fonctionnel est relu contre le diff, comme les tickets techniques : un critère changé en route y est corrigé. Un critère qui crée ou change une règle métier met à jour le skill `regles-metier` dans le ticket technique.
- **Relecture IA** : le workflow rassemble le ticket fonctionnel (parent du ticket de la PR) et tous ses tickets techniques. Le ticket fonctionnel n'a jamais de PR : sa ligne dans `pr-liees-manquantes.txt` (copies du relecteur pas encore branchées sur le relecteur commun) n'est pas une remarque (`relecture/consignes.md`).

## Statuts
Aucun workflow ne touche le ticket fonctionnel : Claude le fait avancer à la main, au même moment que ses tickets techniques. Il n'est jamais plus avancé que le moins avancé d'entre eux, sauf pour la recette, qui se fait sur lui.

| Moment | Ticket fonctionnel | Tickets techniques |
| --- | --- | --- |
| Création | `Backlog` (Claude) | `Backlog` (Claude) |
| Début du développement | `In Progress`, attribué à `remi-leconte` (Claude) | idem (Claude) |
| PR ouvertes / check rouge | `In Review` / `In Progress`, ou `Rework` s'il est déjà passé par la recette (Claude) | idem (Claude) |
| Tous les tickets techniques en `In QA` (après le déploiement de la recette, ou la fusion pour l'extension, le workspace, l'exploitation et le modèle du proxy) | `In QA` (Claude, quand il a vérifié les tickets techniques) | `In QA` (workflow ; Claude pour l'extension, le workspace, l'exploitation et le modèle du proxy) |
| Recette réussie | `Ready to Deploy` (l'utilisateur) | `Ready to Deploy` (Claude, dès qu'il le voit et au plus tard à « je valide la recette ») : le job de production ne passe en `Done` que les tickets dans ce statut ; pour le workspace, l'exploitation et le modèle du proxy, `Done` directement ([depots-main.md](depots-main.md)) |
| Recette échouée | `Rework` (l'utilisateur) | `Rework` pour ceux à reprendre (Claude, après en avoir discuté) |
| Mise en production | `Done` (Claude, quand tous ses tickets techniques le sont, et après la confirmation de l'utilisateur pour un critère qui ne se vérifie qu'en production) | `Done` (workflow ; Claude pour l'extension, à sa publication ; pour le workspace, l'exploitation et le modèle du proxy, dès la recette réussie : [depots-main.md](depots-main.md)) |

## Ancien fonctionnement
Un ticket créé avant ce fonctionnement (ticket principal dans `dramatoons-front`, sous-tickets dans les autres dépôts, pas de ticket fonctionnel) le garde jusqu'à sa fin : l'utilisateur y recette le ticket principal, Claude reporte sur ses sous-tickets, et le ticket principal n'est jamais plus avancé que le moins avancé d'entre eux.

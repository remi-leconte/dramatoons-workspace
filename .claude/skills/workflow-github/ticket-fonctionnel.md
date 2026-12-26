# Ticket fonctionnel

Tout ticket a un ticket fonctionnel, même un ticket purement technique (CI, refactor, infra, hotfix) : il y a presque toujours quelque chose à recetter. Il dit ce qu'on fait, pourquoi, où, et ce qu'il faudra recetter, sans entrer dans le code. Ses sous-tickets sont les tickets techniques, un par dépôt touché (API, front, extension, workspace, exploitation, modèle du proxy), tous au même niveau ; quand le ticket modifie le workspace, son sous-ticket dans le workspace, distinct du ticket fonctionnel, porte la branche, les commits et la PR.

## Création
- Dans `dramatoons-workspace`, à partir d'un modèle de `.github/ISSUE_TEMPLATE/` : `evolution.md` (nouveau besoin, changement, ticket technique) ou `anomalie.md` (problème constaté). Claude suit le modèle et crée le ticket avec `gh issue create -R remi-leconte/dramatoons-workspace --title … --body-file …`.
- Ajouté au projet avec sa Release, celle de ses tickets techniques, et ses Functional labels (ci-dessous) ; pas de Technical label : il n'a ni branche ni PR.
- Les tickets techniques s'y rattachent comme sous-tickets : `gh api -X POST repos/remi-leconte/dramatoons-workspace/issues/<n>/sub_issues -F sub_issue_id=<id>`, où `<id>` est l'identifiant interne du ticket technique (`gh api repos/remi-leconte/<dépôt>/issues/<numéro> --jq .id`), pas son numéro.
- Chaque ticket est ajouté au projet avec sa Release (les jobs de statut lisent celle du ticket lui-même), et chaque ticket technique avec son Technical label ; un autre champ vide d'un ticket technique reprend la valeur du ticket fonctionnel.
- Les numéros sont propres à chaque dépôt (le #12 du front n'est pas le #12 de l'API) : une branche, ses commits et sa PR portent le numéro du ticket technique **de son dépôt**.

## Functional labels
Champ à plusieurs valeurs du projet, rempli par Claude à la création du ticket fonctionnel (les tickets techniques ne le remplissent pas). Chaque valeur a sa description dans le projet. On met :
- **une nature** : Nouvelle fonctionnalité, Amélioration, Nouvelle règle métier, Suppression (modèle évolution) ; Anomalie, Problème d'affichage, Règle métier non respectée (modèle anomalie) ; Sans changement visible (travail de fond) ; Question / à étudier ;
- **une gravité**, pour une anomalie seulement : Critique, Majeur, Mineur. Elle dit l'effet pour l'utilisateur ; quand la traiter relève du champ Priority ;
- **une ou plusieurs parties concernées** : Compte, Bibliothèque et suivis, Catalogue et webtoons, Recherche, Administration, Extension navigateur, Site web (le site en général, sans partie précise) ; plus Sécurité si le ticket touche aux données exposées, aux mots de passe ou aux droits d'accès.

`gh project item-edit` ne sait pas écrire un champ à plusieurs valeurs : passer par `gh api graphql`, mutation `updateProjectV2ItemFieldValue` avec `value: {multiSelectOptionIds: [...]}` (champ `PVTMSF_lAHOAjbdoM4BgsYhzho02fY`). Les identifiants des valeurs se lisent par `node(id: "<champ>") { ... on ProjectV2MultiSelectField { multiSelectOptions { id name } } }`.

## Identifiants du projet
- Projet GitHub **Dramatoons** (n° 4, propriétaire `remi-leconte`), commun aux dépôts. Champs : **Release** (version), **Technical label** (une valeur parmi `feature`, `fix`, `refactor`, `infra`, `docs`, `tests`, préfixe de la branche), **Functional labels** (plusieurs valeurs, du ticket fonctionnel : [ticket-fonctionnel.md](ticket-fonctionnel.md)). Les labels des dépôts (`bug`, `enhancement`…) ne servent plus.
- Identifiants pour `gh project item-edit --project-id <projet> --id <élément> --field-id <champ> --single-select-option-id <option>` :
  - projet `PVT_kwHOAjbdoM4BgsYh` ;
  - élément d'un ticket : `gh project item-list 4 --owner remi-leconte --limit 300 --format json --jq '.items[]|select(.content.number==<n> and (.content.repository|test("<dépôt>")))|.id'` (ou la sortie de `gh project item-add`) ;
  - Status `PVTSSF_lAHOAjbdoM4BgsYhzhfq9h4` : Backlog `f75ad846`, In Progress `47fc9ee4`, In Review `cbf9c796`, In QA `df73e18b`, Ready to Deploy `e68189a9`, Done `98236657`, Rework `8951dce6` ;
  - Technical label `PVTSSF_lAHOAjbdoM4BgsYhzho0vg0` : feature `90b002fc`, fix `29404bc6`, refactor `1644b5e5`, infra `8b2d1021`, docs `4096153b`, tests `292f7597` ;
  - Release `PVTSSF_lAHOAjbdoM4BgsYhzhgjZuY` : une option par version, à lire avec `gh project field-list 4 --owner remi-leconte --format json`.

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
- **Étape 1** : Claude propose d'abord le ticket fonctionnel, puis les tickets techniques qui le réalisent, dans la conversation ; l'utilisateur valide les deux. Claude cherche dans tous les dépôts les listes ouvertes que le ticket touchera (`CLAUDE.md` du workspace, « Une règle s'écrit par son principe ») ; un dépôt où il y en a une a son sous-ticket.
- **Étape 2** : Claude crée le ticket fonctionnel, puis les tickets techniques rattachés. Il donne à `testeur` et à `relecteur` le ticket fonctionnel et les tickets techniques : pour `testeur`, chaque critère d'acceptation que le diff touche est un cas à couvrir ; `relecteur` vérifie que tout ce que les tickets annoncent est fait, et que tout ce qui est fait est annoncé.
- **Réécriture d'une liste ouverte, ou ajout de « seuls… » à une liste limitée** (étape 2) : avant de le faire, Claude cherche dans le code les cas de la famille absents de la liste ; un doute, ou un écart entre la règle et le code, se signale à l'utilisateur. La réécriture, les cas oubliés qu'elle couvre désormais et la mention « seuls… » ajoutée à une liste limitée s'annoncent dans le ticket technique et la description de la PR.
- **Étape 4** : le ticket fonctionnel est relu contre le diff, comme les tickets techniques : un critère changé en route y est corrigé. Un critère qui crée ou change une règle métier met à jour le skill `regles-metier` dans le ticket technique.
- **Relecture IA** : le workflow rassemble le ticket fonctionnel (parent du ticket de la PR) et tous ses tickets techniques. Le ticket fonctionnel n'a jamais de PR : sa ligne éventuelle dans `pr-liees-manquantes.txt` n'est pas une remarque (`relecture/consignes.md`).

### Comparer aux pratiques professionnelles
À l'étape 1, Claude se demande comment une équipe professionnelle traite le problème du ticket, dans tous les domaines : code, données, environnements, exploitation, façon de travailler.
- **Le projet suit déjà la pratique** : une phrase le dit, sans plus.
- **Le projet s'en écarte** : la pratique est présentée en premier, comparée à ce que fait le projet et avec son coût, même si elle remet en cause le ticket ou l'existant. L'utilisateur choisit.
- **Source** : une pratique qui change la recommandation est vérifiée dans une source reconnue (documentation officielle, ouvrage ou site de référence), citée avec son lien, jamais donnée de mémoire ; si aucune n'est trouvée, Claude le dit.
- **Taille du projet** : pour une pratique pensée pour de grandes équipes, Claude dit si elle vaut son coût pour un site tenu par une seule personne, ou s'il en existe une version plus légère. Ce qui compte alors est l'effort qu'elle demande au quotidien, pas le nombre de changements à faire pour l'adopter.
- **Signal d'alerte** : une procédure difficile à expliquer, ou pleine d'étapes manuelles et d'exceptions, est signalée à l'utilisateur, et la pratique standard est cherchée au lieu d'améliorer la procédure.

### Relecture de la proposition
À l'étape 1, Claude fait relire la proposition d'un ticket à risque par l'agent `relecteur-proposition`, avant de la présenter à l'utilisateur (pourquoi : fiche [0027](../../../docs/decisions/0027-relecture-de-la-proposition.md)).
- **Tickets à risque** : seuls ces trois cas en sont ; les autres tickets sont discutés sans cette relecture :
  - le ticket fait un choix d'architecture (définition : `docs/decisions/README.md`, « Quand écrire une fiche ») ;
  - il modifie ou efface des données déjà enregistrées ;
  - il change une règle de travail, et ne corrige pas seulement son texte.
- **Lancement** : après `git fetch` du workspace et de chaque dépôt touché, Claude donne à l'agent le texte complet de la proposition (ticket fonctionnel et tickets techniques, tels qu'ils seraient créés) et la branche d'où partira le travail dans chaque dépôt (`main` si la release n'y existe pas encore), sans dire ce qu'il craint ni ce qu'il attend. Relecture impossible (quota, panne) : [cas-particuliers.md](cas-particuliers.md), « Passage d'un agent de relecture en échec ».
- **Après un passage** : Claude vérifie dans la documentation officielle ce que l'agent, sans accès à Internet, liste comme à y vérifier ; une affirmation fausse est traitée comme une remarque. Il vérifie chaque remarque et corrige la proposition pour celles qui sont fondées, points à préciser compris. Une décision qui revient à l'utilisateur lui est posée avec la proposition, jamais tranchée à sa place. Une remarque non fondée est écartée, et Claude le dit en une phrase.
- **Deux passages au plus par proposition** : le second a lieu dans ces deux cas, et seulement dans ceux-là : le premier a trouvé un défaut fondé qui change la proposition, ou l'utilisateur choisit une autre solution pendant la discussion. Il porte sur la proposition corrigée ; quand la correction dépend d'une décision de l'utilisateur, il attend sa réponse. Ce qui change après le dernier passage est vérifié par Claude avec la même consigne, et il le dit.
- **Présentation** : une ligne par passage (« Relecture de la proposition, passage 1 : 1 défaut qui la change, 4 points à préciser »).

### Proposition validée
Cette règle vaut pour tous les tickets, à risque ou non.
- Une proposition est validée quand l'utilisateur a donné son accord pour la développer (début de l'étape 2). S'il la valide sans la faire développer tout de suite, Claude met d'abord le texte du ticket fonctionnel et des tickets techniques en accord avec ce qui a été validé ; les tickets qui n'existent pas encore sont alors créés, avec son accord, dans la Release que Claude propose en demandant cet accord. Il écrit ensuite « Proposition validée le <date> » en tête de chaque ticket technique : une session suivante n'a que ces textes pour savoir ce qui a été validé. Tous restent en `Backlog` ; au début du développement, l'étape 2 les met dans la version en cours, comme les autres. Un ticket créé sans cette mention, resté en `Backlog`, n'est pas une proposition validée : il se discute normalement.
- Claude ne la rouvre que pour un défaut grave, c'est-à-dire qui oblige à changer ce que l'utilisateur a validé, ou si le projet a changé depuis sur ce qu'elle touche. Il s'arrête alors sur ce point, en donne la raison et le rediscute ; la mention est retirée des tickets techniques jusqu'à la nouvelle validation. La proposition ainsi changée est une nouvelle proposition, avec ses propres passages si le ticket est à risque.
- Tout autre détail se règle pendant le développement. Les questions que le cycle demande de poser à l'utilisateur pendant le développement lui restent posées (par exemple une règle ambiguë).
- L'utilisateur peut demander un changement à tout moment : cette règle ne limite que Claude. Si, après la validation, il choisit une autre solution, c'est une nouvelle proposition, relue comme telle si le ticket est à risque ; tout autre changement est vérifié selon « Après une modification » ([SKILL.md](SKILL.md)).

## Statuts
Le ticket fonctionnel suit les mêmes statuts que ses tickets techniques ([SKILL.md](SKILL.md), « Statuts des tickets » ; différences de l'extension : [extension.md](extension.md) ; du workspace, de l'exploitation et du modèle du proxy : [depots-main.md](depots-main.md)). Aucun workflow ne le touche : Claude le fait avancer à la main, au même moment qu'eux. Il n'est jamais plus avancé que le moins avancé d'entre eux, sauf pour la recette, qui se fait sur lui :
- `In QA` : posé par Claude, quand il a vérifié que tous ses tickets techniques y sont ;
- `Ready to Deploy` ou `Rework` : posé par l'utilisateur, selon le résultat de la recette (seul le `Rework` dû à un check rouge, sur un ticket déjà passé par la recette, est posé par Claude) ;
- `Done` : posé par Claude, quand tous ses tickets techniques y sont, et après la confirmation de l'utilisateur pour un critère qui ne se vérifie qu'en production.

## Ancien fonctionnement
Un ticket créé avant ce fonctionnement (ticket principal dans `dramatoons-front`, sous-tickets dans les autres dépôts, pas de ticket fonctionnel) le garde jusqu'à sa fin : l'utilisateur y recette le ticket principal, Claude reporte sur ses sous-tickets, et le ticket principal n'est jamais plus avancé que le moins avancé d'entre eux.

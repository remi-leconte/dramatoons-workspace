---
name: workflow-github
description: Workflow git et GitHub de Dramatoons (Release-Driven) - branches feature/release/hotfix, pull requests, messages de commit, tags de version, statuts des tickets du projet GitHub, recette en staging et mise en production. À charger dès qu'on discute d'un ticket, et avant de créer une branche, commiter, ouvrir ou fusionner une PR, créer ou faire avancer un ticket, préparer une release ou un hotfix, ou déployer.
---

# Workflow GitHub de Dramatoons (Release-Driven)

Ce fichier couvre le cycle d'un ticket. Ne lire les autres fichiers que pour leur sujet. Quand une règle renvoie à un autre fichier, le lire aussi avant de l'appliquer.

| Sujet | Fichier |
| --- | --- |
| Ticket fonctionnel : écriture, modèles, statuts, taille d'un ticket (**à lire dès l'étape 1 de tout ticket**) | [ticket-fonctionnel.md](ticket-fonctionnel.md) |
| Recette, retour arrière du staging, PR à reprendre après fusion (`Rework`), mise en production d'une release (« je valide la recette »), préparation de la version suivante | [recette-production.md](recette-production.md) |
| Ticket de l'extension navigateur (branches, version, statuts, publication : « je publie la X.Y.Z ») | [extension.md](extension.md) |
| Ticket du workspace, de l'exploitation ou du modèle du proxy | [depots-main.md](depots-main.md) |
| Résultat des checks (étape 5 du cycle d'un ticket) | [resultat-checks.md](resultat-checks.md) |
| Hotfix | [hotfix.md](hotfix.md) |
| Cas rares : ticket mis de côté (« mets le ticket xxx de côté »), PR extérieure, PR ajoutée après la fusion des autres PR du ticket, ticket qui ne touche que la CI, relecture IA en échec sans verdict | [cas-particuliers.md](cas-particuliers.md) |

## Règles de base
- **Ne jamais commiter de lui-même**, dans aucun dépôt (workspace compris) : laisser les changements non commités jusqu'à ce que l'utilisateur les ait relus et demande le commit (pour un ticket : « je valide le ticket xxx », qui vaut aussi demande de fusionner ses PR une fois vertes).
- Travailler seulement sur les branches de ticket (`<technical label>/…`, `hotfix/…`). Jamais de commit, fusion ni push sur `main` ou `release/*` sans demande explicite ; un ruleset GitHub les protège (`main` et `release/*` de l'API et du front, `main` de l'extension, du workspace et du modèle du proxy : pas de push direct, de force push ni de suppression, fusion par PR seulement, 0 approbation).
- Créer un ticket seulement avec l'accord explicite de l'utilisateur, y compris un ticket de correction découvert en cours de route : proposer les tickets ([ticket-fonctionnel.md](ticket-fonctionnel.md)), puis remplir leurs champs.
- L'utilisateur ne relit pas les PR : il valide le code avant le commit. La relecture IA relit chaque PR (fonctionnement, nom du check et verdict : skill `ci-livraison`, [relecture-ia.md](../ci-livraison/relecture-ia.md)).
- Claude n'approuve, ne rejette ni ne déclenche jamais un déploiement en production (ni relance d'un job « Déploiement production », ni script sur le serveur).
- Accès GitHub en HTTPS, authentifié par `gh` (`gh auth setup-git`), pas de SSH (clé à passphrase).
- Aucune modification sans ticket, dans aucun dépôt (workspace et `exploitation/` compris) : [depots-main.md](depots-main.md).

## Cycle d'un ticket avec Claude
1. **Discussion** : Claude ne crée rien et ne code rien. Il lance [failles.sh](failles.sh) et, si sa ligne n'est pas vide, la donne en tête de sa réponse. Il commence par le ticket fonctionnel ([ticket-fonctionnel.md](ticket-fonctionnel.md)). Il parle du contenu du ticket, pas de son état dans GitHub, et ne demande pas dans quelle version le mettre : en discuter ne veut pas dire le traiter. Avant d'améliorer la solution décrite, il compare ce que fait le projet à la pratique d'une équipe professionnelle (« Comparer aux pratiques professionnelles » ci-dessous). Il repart du sujet du ticket et du code, sans s'en tenir à la solution décrite, et se demande si le ticket est juste, s'il demande des ajustements ou s'il y a mieux à faire (il le propose alors, en disant l'écart avec le ticket). Il vérifie sa taille ([ticket-fonctionnel.md](ticket-fonctionnel.md), « Taille d'un ticket ») et propose un découpage au besoin. Il passe en revue chaque dépôt (API, front, extension, workspace, exploitation, modèle du proxy) : ce que le ticket y change, y compris sa documentation (README, `CLAUDE.md`, règles `.claude/rules/`, skills, consignes, dossier d'architecture `docs/architecture.md`, DEX, PRA) ; chaque dépôt touché a son sous-ticket. Il dit si le ticket fait un choix d'architecture (définition : `docs/decisions/README.md`) : si oui, le ticket ajoute sa fiche de décision dans le workspace, qui a alors son sous-ticket. Il dit aussi si le ticket change des données et, si oui, comment on pourra toujours remettre la version précédente sans perdre ce que les lecteurs ont saisi, en une seule version ou en plusieurs (points à vérifier : `.claude/rules/migrations.md` de l'API) ; un ticket dont le but est d'effacer ou de corriger des données le dit dans le ticket fonctionnel. Il recommande la solution qui suit le standard du framework (documentation, outils), même si elle change plus de code ou touche un autre dépôt : rester proche de l'existant ou faire moins de changements n'est pas une raison d'en recommander une autre. Il en présente le coût ; l'utilisateur choisit.
2. **Développement**, dès l'accord de l'utilisateur sur la proposition. Claude :
   - crée le ticket fonctionnel et les tickets techniques s'ils n'existent pas, et les met sans le demander dans la version en cours (champ Release de la `release/*` en développement), avec le Technical label des tickets techniques. Hors de cet accord, un ticket d'une autre version ou sans version ne se traite pas ;
   - crée la branche depuis `release/vX.Y.Z` (si elle n'existe pas encore dans ce dépôt, premier ticket de la version : il la crée depuis `main` et la pousse ; push refusé : le dire, sans contourner), avec le numéro du ticket technique de ce dépôt. Autres dépôts : branche depuis `main` ([extension.md](extension.md), [depots-main.md](depots-main.md)) ;
   - passe les tickets en `In Progress` et les attribue à `remi-leconte` ;
   - écrit le code et ses tests (PHPUnit, Vitest) **sans commiter**, puis lance l'agent `testeur` avec les tickets (fonctionnel et techniques) et la liste des fichiers modifiés, sans lui dire quels résultats attendre. `testeur` n'écrit rien : il vérifie que chaque cas du ticket et des règles métier a son test, et lance vérifications et tests. Tant qu'il répond `ÉCHEC`, Claude complète, corrige et le relance ; une règle ambiguë ou muette se fait trancher par l'utilisateur ;
   - s'arrête sur une procédure qui se révèle difficile à expliquer, ou pleine d'étapes manuelles et d'exceptions, au lieu de la détailler : il cherche la pratique standard et consulte l'utilisateur avant de continuer sur ce point ;
   - pour une PR du workspace, de l'exploitation ou du modèle du proxy, relit lui-même son travail avant de rendre la main ([depots-main.md](depots-main.md), « Relecture avant de rendre la main ») ;
   - résume enfin ce qu'il a fait et le résultat des tests (verdict `VALIDÉ` de `testeur`).
3. **Relecture par l'utilisateur** : questions et modifications, faites sans commiter et vérifiées selon « Après une modification » avant de rendre la main. Ses nettoyages dans les fichiers touchés (commentaires supprimés, phrases reformulées) font partie du ticket : Claude ne les annule pas et les annonce dans le ticket technique et la description de la PR, pour que la relecture IA ne les juge pas hors sujet.
4. **Validation** (« je valide le ticket xxx », où xxx est le numéro du ticket fonctionnel dans `dramatoons-workspace` ; ses sous-tickets sont les tickets techniques à livrer) : Claude
   - avant chaque push (premier comme après correction), relit les tickets (fonctionnel et techniques), la description de la PR et la documentation (celle que liste l'étape 1, les fiches de décision et les commentaires) contre le diff, et met à jour ce qui ne correspond plus : tout comportement ajouté ou changé en route doit y figurer, une description dépassée bloque la relecture IA. Un fichier que Claude charge en entier (fichiers d'un skill, `CLAUDE.md`, règles `.claude/rules/`, `relecture/consignes.md`, agents) ne dépasse pas 18 000 caractères (`wc -m`) : au-delà, retirer l'inutile ou déplacer des lignes telles quelles vers le fichier dont c'est le sujet, lu dans les cas où elles servent, jamais les résumer, même une phrase ajoutée par le ticket ; dans le ticket en cours s'il cause le dépassement, sinon par un ticket dédié, créé aussitôt avec l'accord de l'utilisateur et traité juste après. Un déplacement s'annonce dans le ticket technique et la description de la PR (ligne déplacée, fichier d'arrivée, règle des 18 000) ;
   - commite **uniquement les fichiers du ticket**, ajoutés un par un (jamais `git add -A` ni `git commit -a`) ; les autres changements du dépôt restent non commités ;
   - pousse, ouvre la PR vers `release/vX.Y.Z` (ou `main`) **en brouillon** (`gh pr create --draft`, ou réutilise celle déjà ouverte ; jamais de changement de cible : si elle est fausse, suivre [relecture-ia.md](../ci-livraison/relecture-ia.md)), passe le ticket en `In Review`, et fait de même pour chaque autre ticket technique dans son dépôt, puis pour le ticket fonctionnel ;
   - une fois toutes les PR du ticket ouvertes, les passe prêtes (`gh pr ready <n> -R remi-leconte/<dépôt>`) : la relecture IA ne tourne pas sur un brouillon, et chaque relecture lit aussi les PR liées des autres dépôts ;
   - attend la fin de tous les checks de toutes les PR (`gh pr checks <PR> --watch`), puis **relit [resultat-checks.md](resultat-checks.md) avant de répondre**.
5. **Résultat des checks** : [resultat-checks.md](resultat-checks.md) (modèle du compte rendu, fusion si tout est vert, corrections si un check est rouge).

### Comparer aux pratiques professionnelles
À l'étape 1, Claude se demande comment une équipe professionnelle traite le problème du ticket, dans tous les domaines : code, données, environnements, exploitation, façon de travailler.
- **Le projet suit déjà la pratique** : une phrase le dit, sans plus.
- **Le projet s'en écarte** : la pratique est présentée en premier, comparée à ce que fait le projet et avec son coût, même si elle remet en cause le ticket ou l'existant. L'utilisateur choisit.
- **Source** : une pratique qui change la recommandation est vérifiée dans une source reconnue (documentation officielle, ouvrage ou site de référence), citée avec son lien, jamais donnée de mémoire ; si aucune n'est trouvée, Claude le dit.
- **Taille du projet** : pour une pratique pensée pour de grandes équipes, Claude dit si elle vaut son coût pour un site tenu par une seule personne, ou s'il en existe une version plus légère. Ce qui compte alors est l'effort qu'elle demande au quotidien, pas le nombre de changements à faire pour l'adopter.
- **Signal d'alerte** : une procédure difficile à expliquer, ou pleine d'étapes manuelles et d'exceptions, est signalée à l'utilisateur, et la pratique standard est cherchée au lieu d'améliorer la procédure.

### Après une modification : `testeur` ou vérification directe
`testeur` relit tout le ticket à chaque passage, ce qui coûte cher. Après une modification (demande de l'utilisateur, remarque de la relecture), il n'est relancé que si elle change ce que fait une règle métier (règle ajoutée ou modifiée, nouveau chemin dans son code) ou modifie plus d'une cinquantaine de lignes de code, tests non compris. Sinon, Claude lance lui-même vérifications et tests (`composer ci` et `composer test`, `npm run ci` et `npm test`) et vérifie que chaque test ajouté échoue avec l'ancien code (par exemple `git stash push <fichier>`, puis `git stash pop`). Une modification de commentaires ou de documentation seule ne demande que la relecture du diff. Pour une PR du workspace, de l'exploitation ou du modèle du proxy, toute modification demande en plus la « Relecture avant de rendre la main » de [depots-main.md](depots-main.md).

## Statuts des tickets (champ Status)
| Événement | Statut |
| --- | --- |
| Création | `Backlog`, attribué à personne |
| Début du développement (branche créée) | `In Progress`, attribué à `remi-leconte` jusqu'à `Done` |
| PR ouverte | `In Review` |
| Check rouge | `In Progress`, ou `Rework` si le ticket est déjà passé par la recette (`Rework` se traite comme `In Progress`) |
| PR fusionnée | reste en `In Review` jusqu'au déploiement de la recette |
| Job « Déploiement recette » réussi | `In QA` |
| Recette échouée | `Rework`, posé par l'utilisateur sur le ticket fonctionnel, reporté par Claude sur les tickets à reprendre, après en avoir discuté (retour arrière : [recette-production.md](recette-production.md)) |
| Recette réussie | `Ready to Deploy`, posé par l'utilisateur sur le ticket fonctionnel, reporté par Claude dès qu'il le voit, au plus tard à « je valide la recette » |
| Mise en production réussie | `Done` |

Ce tableau vaut pour les tickets techniques de l'API et du front, dont `In QA` et `Done` sont posés par les workflows (skill `ci-livraison`, « Statuts des tickets posés par les workflows », qui dit aussi quand les corriger à la main). Les autres dépôts et le ticket fonctionnel avancent à la main, avec leurs différences ([extension.md](extension.md), [depots-main.md](depots-main.md), [ticket-fonctionnel.md](ticket-fonctionnel.md), « Statuts »).

## Ticket fonctionnel et tickets techniques
- Organisation des deux sortes de tickets, et comment les créer et les rattacher : [ticket-fonctionnel.md](ticket-fonctionnel.md).
- Les numéros sont propres à chaque dépôt (le #12 du front n'est pas le #12 de l'API) : une branche, ses commits et sa PR portent le numéro du ticket technique **de son dépôt**.
- Chaque ticket est ajouté au projet avec sa Release (les jobs de statut lisent celle du ticket lui-même), et chaque ticket technique avec son Technical label ; un autre champ vide d'un ticket technique reprend la valeur du ticket fonctionnel.

## Branches, commits et PR
- `main` : production ; `release/vX.Y.Z` : les développements d'une version, créée depuis `main` et fusionnée dans `main`, dans chaque dépôt concerné. On ne travaille directement sur aucune des deux.
- Branche de ticket : `<technical label>/#<id>-<description>` depuis la `release/vX.Y.Z` du ticket (ou `main` : [extension.md](extension.md), [depots-main.md](depots-main.md)), fusionnée dans celle-ci par PR (`<description>` : 3 mots maximum, séparés par des tirets, chaque mot compté, même les petits mots d'une expression : `mot-de-passe` en fait 3 ; lettres minuscules sans accent et chiffres ; exemple `fix/#117-recherche-catalogue`). Hotfix : `hotfix/#<id>-<description>` ([hotfix.md](hotfix.md)).
- Commit : `<technical label>(#<id>): <résumé>` (`hotfix(#<id>)` pour un hotfix), avec le label du ticket même pour corriger un premier commit ; corps facultatif (pourquoi, ce qu'il faut savoir). Résumé en français, au présent, sans majuscule initiale ni point final ; la première ligne, préfixe compris, fait 72 caractères maximum (comptés en caractères, pas en octets) ; il décrit ce que fait le commit. Exemple : `feature(#97): ajoute les titres secondaires`. Un commit = un sujet.
- Les hooks de `.githooks/` du workspace (branchés sur le workspace et les 5 autres dépôts par `clone-all.sh`, `core.hooksPath`) :
  - `commit-msg` refuse un résumé de plus de 72 caractères, un préfixe absent et `Co-Authored-By` ; les messages de git (`Merge …`, `Revert …`) y échappent ;
  - `pre-push` refuse le premier envoi d'une branche dont le nom n'est ni `main`, ni `release/vX.Y.Z`, ni une branche de ticket ou de hotfix conforme ; une branche déjà envoyée n'est pas contrôlée, car la renommer fermerait sa PR.

  Corriger le message ou renommer la branche (`git branch -m`) et recommencer, jamais `--no-verify` ; sur un nouveau poste ou un dépôt recloné, relancer `clone-all.sh` pour rebrancher les hooks.
- PR : titre `#<id> <titre du ticket>` ; description : ce qui change, comment le tester, `Refs #<id>` (ou `Refs remi-leconte/<dépôt>#<id>` si le ticket est dans un autre dépôt) ; cible : la `release/vX.Y.Z` du ticket (ou `main`), dans le même dépôt.
- Checks obligatoires de chaque PR : skill `ci-livraison`, « CI ».

## Repères
- Projet GitHub **Dramatoons** (n° 4, propriétaire `remi-leconte`), commun aux dépôts. Champs : **Release** (version), **Technical label** (une valeur parmi `feature`, `fix`, `refactor`, `infra`, `docs`, `tests`, préfixe de la branche), **Functional labels** (plusieurs valeurs, du ticket fonctionnel : [ticket-fonctionnel.md](ticket-fonctionnel.md)). Les labels des dépôts (`bug`, `enhancement`…) ne servent plus.
- Version `vX.Y.Z` : une release est `vX.Y.0`, un hotfix incrémente le dernier chiffre. Une version est commune aux 3 dépôts, mais un dépôt n'est livré que s'il a des tickets dans cette version ; sinon il garde la sienne (l'API peut passer de `v2.5.0` à `v2.7.0`), sans commit artificiel.
- Identifiants pour `gh project item-edit --project-id <projet> --id <élément> --field-id <champ> --single-select-option-id <option>` :
  - projet `PVT_kwHOAjbdoM4BgsYh` ;
  - élément d'un ticket : `gh project item-list 4 --owner remi-leconte --limit 300 --format json --jq '.items[]|select(.content.number==<n> and (.content.repository|test("<dépôt>")))|.id'` (ou la sortie de `gh project item-add`) ;
  - Status `PVTSSF_lAHOAjbdoM4BgsYhzhfq9h4` : Backlog `f75ad846`, In Progress `47fc9ee4`, In Review `cbf9c796`, In QA `df73e18b`, Ready to Deploy `e68189a9`, Done `98236657`, Rework `8951dce6` ;
  - Technical label `PVTSSF_lAHOAjbdoM4BgsYhzho0vg0` : feature `90b002fc`, fix `29404bc6`, refactor `1644b5e5`, infra `8b2d1021`, docs `4096153b`, tests `292f7597` ;
  - Release `PVTSSF_lAHOAjbdoM4BgsYhzhgjZuY` : une option par version, à lire avec `gh project field-list 4 --owner remi-leconte --format json`.

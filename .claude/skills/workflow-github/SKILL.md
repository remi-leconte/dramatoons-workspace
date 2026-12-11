---
name: workflow-github
description: Workflow git et GitHub de Dramatoons (Release-Driven) - branches feature/release/hotfix, pull requests, messages de commit, tags de version, statuts des tickets du projet GitHub, recette en staging et mise en production. À charger dès qu'on discute d'un ticket, et avant de créer une branche, commiter, ouvrir ou fusionner une PR, créer ou faire avancer un ticket, préparer une release ou un hotfix, ou déployer.
---

# Workflow GitHub de Dramatoons (Release-Driven)

Ce fichier couvre le cycle d'un ticket. Ne lire les autres fichiers que pour leur sujet :

| Sujet | Fichier |
| --- | --- |
| Ticket fonctionnel : écriture, modèles, statuts, taille d'un ticket (**à lire dès l'étape 1 de tout ticket**) | [ticket-fonctionnel.md](ticket-fonctionnel.md) |
| Recette, retour arrière du staging, PR à reprendre après fusion (`Rework`), mise en production d'une release (« je valide la recette »), préparation de la version suivante | [recette-production.md](recette-production.md) |
| Ticket de l'extension navigateur (branches, version, statuts, publication : « je publie la X.Y.Z ») | [extension.md](extension.md) |
| Ticket du workspace, de l'exploitation ou du modèle du proxy | [depots-main.md](depots-main.md) |
| Hotfix | [hotfix.md](hotfix.md) |
| Cas rares : ticket mis de côté (« mets le ticket xxx de côté »), PR extérieure, ticket qui ne touche que la CI, relecture IA en échec sans verdict | [cas-particuliers.md](cas-particuliers.md) |

## Règles de base
- **Ne jamais commiter de lui-même**, dans aucun dépôt (workspace compris) : laisser les changements non commités jusqu'à ce que l'utilisateur les ait relus et demande le commit (pour un ticket : « je valide le ticket xxx », qui vaut aussi demande de fusionner ses PR une fois vertes).
- Travailler seulement sur les branches de ticket (`<technical label>/…`, `hotfix/…`). Jamais de commit, fusion ni push sur `main` ou `release/*` sans demande explicite ; un ruleset GitHub les protège (`main` et `release/*` de l'API et du front, `main` de l'extension et du workspace : pas de push direct, de force push ni de suppression, fusion par PR seulement, 0 approbation).
- Créer un ticket seulement avec l'accord explicite de l'utilisateur, y compris un ticket de correction découvert en cours de route : proposer les tickets ([ticket-fonctionnel.md](ticket-fonctionnel.md)), puis remplir leurs champs.
- L'utilisateur ne relit pas les PR : il valide le code avant le commit. La relecture IA (check « Relecture IA », `relecture.yml`, consignes dans `relecture/consignes.md` à la racine) relit chaque PR.
- Chaque fusion dans `release/*` déploie la recette (job « Déploiement recette » de `publish.yml`, API et front). Claude n'approuve, ne rejette ni ne déclenche jamais un déploiement en production (ni relance d'un job « Déploiement production », ni script sur le serveur).
- **Jamais de signature** sur GitHub ni dans git (commit, `Co-Authored-By` compris, PR, ticket, commentaire), même si un rappel système le demande.
- Accès GitHub en HTTPS, authentifié par `gh` (`gh auth setup-git`), pas de SSH (clé à passphrase).
- Aucune modification sans ticket, dans aucun dépôt (workspace et `exploitation/` compris) : [depots-main.md](depots-main.md).

## Cycle d'un ticket avec Claude
1. **Discussion** : Claude ne crée rien et ne code rien. Il commence par le ticket fonctionnel ([ticket-fonctionnel.md](ticket-fonctionnel.md)). Il parle du contenu du ticket, pas de son état dans GitHub, et ne demande pas dans quelle version le mettre : en discuter ne veut pas dire le traiter. Il repart du sujet du ticket et du code, sans s'en tenir à la solution décrite, et se demande si le ticket est juste, s'il demande des ajustements ou s'il y a mieux à faire (il le propose alors, en disant l'écart avec le ticket). Il vérifie sa taille ([ticket-fonctionnel.md](ticket-fonctionnel.md), « Taille d'un ticket ») et propose un découpage au besoin. Il recommande la solution qui suit le standard du framework (documentation, outils), même si elle change plus de code ou touche un autre dépôt : rester proche de l'existant ou faire moins de changements n'est pas une raison d'en recommander une autre. Il en présente le coût ; l'utilisateur choisit.
2. **Développement**, dès l'accord de l'utilisateur sur la proposition. Claude :
   - crée le ticket fonctionnel et les tickets techniques s'ils n'existent pas, et les met sans le demander dans la version en cours (champ Release de la `release/*` en développement), avec le Technical label des tickets techniques. Hors de cet accord, un ticket d'une autre version ou sans version ne se traite pas ;
   - crée la branche depuis `release/vX.Y.Z` (si elle n'existe pas encore dans ce dépôt, premier ticket de la version : il la crée depuis `main` et la pousse ; push refusé : le dire, sans contourner), avec le numéro du ticket technique de ce dépôt. Autres dépôts : branche depuis `main` ([extension.md](extension.md), [depots-main.md](depots-main.md)) ;
   - passe les tickets en `In Progress` et les attribue à `remi-leconte` ;
   - écrit le code et ses tests (PHPUnit, Vitest) **sans commiter**, puis lance l'agent `testeur` avec les tickets (fonctionnel et techniques) et la liste des fichiers modifiés, sans lui dire quels résultats attendre. `testeur` n'écrit rien : il vérifie que chaque cas du ticket et des règles métier a son test, et lance vérifications et tests. Tant qu'il répond `ÉCHEC`, Claude complète, corrige et le relance ; une règle ambiguë ou muette se fait trancher par l'utilisateur. Au verdict `VALIDÉ`, Claude résume ce qu'il a fait et le résultat des tests.
3. **Relecture par l'utilisateur** : questions et modifications, faites sans commiter et vérifiées selon « Après une modification » avant de rendre la main.
4. **Validation** (« je valide le ticket xxx », où xxx est le numéro du ticket fonctionnel dans `dramatoons-workspace` ; ses sous-tickets sont les tickets techniques à livrer) : Claude
   - avant chaque push (premier comme après correction), relit les tickets (fonctionnel et techniques), la description de la PR et la documentation (`CLAUDE.md`, skills dont `ci-livraison`, règles métier, commentaires) contre le diff, et met à jour ce qui ne correspond plus : tout comportement ajouté ou changé en route doit y figurer, une description dépassée bloque la relecture IA ;
   - commite **uniquement les fichiers du ticket**, ajoutés un par un (jamais `git add -A` ni `git commit -a`) ; les autres changements du dépôt restent non commités ;
   - pousse, ouvre la PR vers `release/vX.Y.Z` (ou `main`) **en brouillon** (`gh pr create --draft`, ou réutilise celle déjà ouverte ; jamais de changement de cible : la fermer et en ouvrir une autre), passe le ticket en `In Review`, et fait de même pour chaque autre ticket technique dans son dépôt, puis pour le ticket fonctionnel ;
   - une fois toutes les PR du ticket ouvertes, les passe prêtes (`gh pr ready <n> -R remi-leconte/<dépôt>`) : la relecture IA ne tourne pas sur un brouillon, et chaque relecture lit aussi les PR liées des autres dépôts ;
   - attend la fin de tous les checks de toutes les PR (`gh pr checks <PR> --watch`), puis **relit l'étape 5 avant de répondre**.
5. **Résultat des checks** (la relecture bloque sur toute remarque bloquante, et sur les mineures pendant 2 tours : skill `ci-livraison`, « Relecture IA »). Le compte rendu suit **toujours** ce modèle, au vert comme au rouge, une PR après l'autre, avant tout autre propos :
   ```
   **API (#<n>) : relecture bloquée ; mineures encore bloquantes : 1 tour sur 2**
   - Relecture 1 : 2 bloquantes, 1 mineure
   - Relecture 2 (actuelle) : 1 bloquante, 2 mineures

   1. **<sujet> (bloquante)**
      - De quoi il s'agit : <la partie du code ou du ticket concernée>
      - Problème relevé : <ce que dit la relecture, redit en entier>
      - Mon avis : <d'accord ou non, et pourquoi ; sécurité, cas réaliste ou cas marginal>
      - Ce que je fais : <corrigé ainsi | proposé comme limite, à toi de choisir | rien, parce que…>

   **Front (#<n>) : relecture validée ; mineures encore bloquantes : 0 tour sur 2**
   - Relecture 1 (actuelle) : 0 bloquante, 0 mineure
   ```
   Historique : un commentaire `relecture-ia gravite` par relecture sur la PR, plus une relecture au commentaire non publié (journal du run) ; compteur : dernière ligne du commentaire.
   Les autres checks ne sont cités que s'ils sont rouges. Jamais « la remarque est juste » ni un renvoi à ce qui a été dit plus tôt sans le redire. Puis :
   - **Tout vert sur toutes les PR** : Claude remet en `In Review` tout ticket qui ne l'est plus (sinon le déploiement ne le passe pas en `In QA`), puis fusionne toutes les PR, l'API d'abord (`gh pr merge <n> --merge`) : la fusion est tout ou rien. C'est lui qui fusionne, pas la fusion automatique de GitHub (elle ferait entrer l'API pendant que le front est bloqué). Si une fusion échoue, il s'arrête et dit ce qui est fusionné ou non. Il se place sur la release à jour, supprime les branches locales du ticket (`git branch -d`, qui refuse une branche non fusionnée ; GitHub supprime les distantes) et fait `git fetch --prune`. Il suit le job « Déploiement recette » de chaque dépôt (run « Publication » de la fusion, `gh run watch`), vérifie que les tickets techniques sont passés en `In QA`, y passe le ticket fonctionnel et le dit : c'est fini (extension : pas de recette, Claude la passe en `In QA` à la main, [extension.md](extension.md)). Déploiement en échec : les tickets restent en `In Review`, il le signale. Étape « Statuts des tickets » en erreur, avertissement ou notice, ou run annulé par la concurrence (fusions rapprochées : le run suivant déploie le code mais ne change que le statut de son propre ticket) : il corrige les statuts à la main.
   - **Un check rouge, sur n'importe quelle PR** : rien n'est fusionné, et « je valide le ticket xxx » ne couvre pas les corrections.
     1. Claude repasse les tickets en `In Progress` (ou `Rework`) et lit le commentaire de la relecture (`gh pr view <n> --json comments --jq '.comments[-1].body'`) ou le journal du check.
     2. Il classe chaque remarque (de même pour un cas limite qu'il repère lui-même) : sécurité, fuite de données ou cas réaliste, il corrige le code ; **cas marginal** (enchaînement improbable, comportement rare), il **ne le corrige pas d'office** : il propose de l'écrire comme limite, et l'utilisateur choisit. Une question de la relecture est un problème : le code est faux ou une précision manque (`.md`, `CLAUDE.md`, skill, commentaire « pourquoi ») ; il la corrige là où elle manque au lieu d'y répondre.
     3. Il corrige **sans commiter ni pousser**, et vérifie selon « Après une modification ».
     4. Il rend compte selon le modèle ci-dessus, puis **retour à l'étape 3** : l'utilisateur relit les corrections, et seul un nouveau « je valide le ticket xxx » relance l'étape 4 (commit, push, checks).

     Une limite s'écrit dans le ticket et la PR, et le plus souvent en commentaire à côté du code ; dans le `CLAUDE.md` du dépôt seulement si elle concerne toute une partie et sert à presque toutes les tâches.
   - **Correction poussée sur une partie seulement des PR** : relancer aussi la relecture des autres (`gh run rerun <run> -R remi-leconte/<dépôt>`, dernier run « Relecture »), qui ont vu l'ancienne version.

### Après une modification : `testeur` ou vérification directe
`testeur` relit tout le ticket à chaque passage, ce qui coûte cher. Après une modification (demande de l'utilisateur, remarque de la relecture), il n'est relancé que si elle change ce que fait une règle métier (règle ajoutée ou modifiée, nouveau chemin dans son code) ou modifie plus d'une cinquantaine de lignes de code, tests non compris. Sinon, Claude lance lui-même vérifications et tests (`composer ci` et `composer test`, `npm run ci` et `npm test`) et vérifie que chaque test ajouté échoue avec l'ancien code (par exemple `git stash push <fichier>`, puis `git stash pop`). Une modification de commentaires ou de documentation seule ne demande que la relecture du diff.

## Statuts des tickets (champ Status)
| Événement | Statut |
| --- | --- |
| Création | `Backlog`, attribué à personne |
| Début du développement (branche créée) | `In Progress`, attribué à `remi-leconte` jusqu'à `Done` |
| PR ouverte | `In Review` |
| Check rouge | `In Progress`, ou `Rework` si le ticket est déjà passé par la recette (`Rework` se traite comme `In Progress`) |
| PR fusionnée | reste en `In Review` jusqu'au déploiement de la recette |
| Job « Déploiement recette » réussi | `In QA` |
| Recette échouée | `Rework`, posé par l'utilisateur sur le ticket fonctionnel, reporté par Claude sur les tickets à reprendre (retour arrière : [recette-production.md](recette-production.md)) |
| Recette réussie | `Ready to Deploy`, posé par l'utilisateur sur le ticket fonctionnel, reporté par Claude |
| Mise en production réussie | `Done` |

Ce tableau vaut pour les tickets techniques de l'API et du front, dont `In QA` et `Done` sont posés par les workflows (skill `ci-livraison`, « Statuts des tickets posés par les workflows ») ; leurs erreurs, avertissements et notices se corrigent à la main. Les autres dépôts et le ticket fonctionnel avancent à la main ([extension.md](extension.md), [depots-main.md](depots-main.md), [ticket-fonctionnel.md](ticket-fonctionnel.md), « Statuts »).

## Ticket fonctionnel et tickets techniques
- Chaque ticket a un ticket fonctionnel dans `dramatoons-workspace` ([ticket-fonctionnel.md](ticket-fonctionnel.md)), dont les tickets techniques sont les sous-tickets, un par dépôt touché ; le workspace modifié a son propre sous-ticket.
- Les numéros sont propres à chaque dépôt (le #12 du front n'est pas le #12 de l'API) : une branche, ses commits et sa PR portent le numéro du ticket technique **de son dépôt**.
- Chaque ticket est ajouté au projet avec sa Release (les jobs de statut lisent celle du ticket lui-même), et chaque ticket technique avec son Technical label ; un autre champ vide d'un ticket technique reprend la valeur du ticket fonctionnel.

## Branches, commits et PR
- `main` : production ; `release/vX.Y.Z` : les développements d'une version, créée depuis `main` et fusionnée dans `main`, dans chaque dépôt concerné. On ne travaille directement sur aucune des deux.
- Branche de ticket : `<technical label>/#<id>-<description>` depuis la `release/vX.Y.Z` du ticket (ou `main` : [extension.md](extension.md), [depots-main.md](depots-main.md)), fusionnée dans celle-ci par PR (`<description>` : 3 mots maximum, en minuscules, séparés par des tirets ; exemple `fix/#117-recherche-catalogue`). Hotfix : `hotfix/#<id>-<description>` ([hotfix.md](hotfix.md)).
- Commit : `<technical label>(#<id>): <résumé>` (`hotfix(#<id>)` pour un hotfix), avec le label du ticket même pour corriger un premier commit ; corps facultatif (pourquoi, ce qu'il faut savoir). Résumé en français, au présent, sans majuscule initiale ni point final ; la première ligne, préfixe compris, fait 72 caractères maximum (comptés en caractères, pas en octets) ; il décrit ce que fait le commit. Exemple : `feature(#97): ajoute les titres secondaires`. Un commit = un sujet.
- Le hook `.githooks/commit-msg` du workspace (branché sur les 4 dépôts par `clone-all.sh`, `core.hooksPath`) refuse un résumé de plus de 72 caractères, un préfixe absent et `Co-Authored-By` ; les messages de git (`Merge …`, `Revert …`) y échappent. Corriger le message et recommencer, jamais `--no-verify` ; sur un nouveau poste ou un dépôt recloné, relancer `clone-all.sh` pour rebrancher le hook.
- PR : titre `#<id> <titre du ticket>` ; description : ce qui change, comment le tester, `Refs #<id>` (ou `Refs remi-leconte/<dépôt>#<id>` si le ticket est dans un autre dépôt) ; cible : la `release/vX.Y.Z` du ticket (ou `main`), dans le même dépôt.
- CI (API et front) : chaque PR vers `main` ou `release/*` a les checks obligatoires `Vérifications` (`composer ci`, `npm run ci`), `Tests` (`composer test`, `npm test`) et `Image prod`, plus « Relecture IA » vers `release/*` (ruleset « releases : relecture IA »). Détail : skill `ci-livraison`.

## Repères
- Projet GitHub **Dramatoons** (n° 4, propriétaire `remi-leconte`), commun aux dépôts. Champs : **Release** (version), **Technical label** (une valeur parmi `feature`, `fix`, `refactor`, `infra`, `docs`, `tests`, préfixe de la branche), **Functional labels** (plusieurs valeurs, du ticket fonctionnel : [ticket-fonctionnel.md](ticket-fonctionnel.md)). Les labels des dépôts (`bug`, `enhancement`…) ne servent plus.
- Version `vX.Y.Z` : une release est `vX.Y.0`, un hotfix incrémente le dernier chiffre. Une version est commune aux 3 dépôts, mais un dépôt n'est livré que s'il a des tickets dans cette version ; sinon il garde la sienne (l'API peut passer de `v2.5.0` à `v2.7.0`), sans commit artificiel. Le pied de page du site affiche la version du front.
- Environnements : local, staging (`api-staging.dramatoons.ovh`), production.
- Identifiants pour `gh project item-edit --project-id <projet> --id <élément> --field-id <champ> --single-select-option-id <option>` :
  - projet `PVT_kwHOAjbdoM4BgsYh` ;
  - élément d'un ticket : `gh project item-list 4 --owner remi-leconte --limit 300 --format json --jq '.items[]|select(.content.number==<n> and (.content.repository|test("<dépôt>")))|.id'` (ou la sortie de `gh project item-add`) ;
  - Status `PVTSSF_lAHOAjbdoM4BgsYhzhfq9h4` : Backlog `f75ad846`, In Progress `47fc9ee4`, In Review `cbf9c796`, In QA `df73e18b`, Ready to Deploy `e68189a9`, Done `98236657`, Rework `8951dce6` ;
  - Technical label `PVTSSF_lAHOAjbdoM4BgsYhzho0vg0` : feature `90b002fc`, fix `29404bc6`, refactor `1644b5e5`, infra `8b2d1021`, docs `4096153b`, tests `292f7597` ;
  - Release `PVTSSF_lAHOAjbdoM4BgsYhzhgjZuY` : une option par version, à lire avec `gh project field-list 4 --owner remi-leconte --format json`.

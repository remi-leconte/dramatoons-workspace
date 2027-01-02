# Relectures indépendantes

Règle unique des relectures faites par des agents avant l'envoi en relecture IA : quand en lancer une, sur quoi, et quand s'arrêter. Pourquoi : fiche [0038](../../../docs/decisions/0038-limites-de-reflexion-et-definition-d-une-remarque.md).

## Règles générales
1. **Tout ce qui est créé pour un ticket est relu par un agent indépendant** : proposition, code, test, documentation, correction. Seuls ces cas y échappent :
   - une correction qui ne change pas le sens (faute, lien, reformulation de même sens) ; dans le doute, elle est relue ;
   - les corrections des remarques mineures du dernier passage ;
   - pendant la discussion d'une proposition, un changement qui ne change pas la solution et n'ajoute pas de règle ;
   - le texte d'un ticket, d'une description de PR ou d'un message de commit : il ne déclenche pas de passage, il est relu avec le reste au passage suivant ;
   - un hotfix, quand l'utilisateur demande de ne pas attendre ;
   - une relecture impossible, quand l'utilisateur choisit de continuer ([cas-particuliers.md](cas-particuliers.md), « Passage d'un agent de relecture en échec »).

   Dans ces cas, Claude relit lui-même ce que l'agent n'a pas relu, avec la même consigne que lui, et le dit.
2. **L'agent relit tout le ticket**, dans tous ses dépôts, pas seulement ce qui vient de changer.
3. **Chaque remarque est bloquante ou mineure, et toutes sont traitées** : Claude vérifie chacune, sauf celle qu'une limite de réflexion écarte, dans le fonctionnement réel (par exemple le code ou la configuration), pas seulement dans la documentation du projet, avant de la corriger, de l'écarter ou de poser une question à l'utilisateur. Si la documentation décrit mal ce qui existe, c'est elle qu'il corrige ; si le code ne respecte pas une règle, c'est le code. Il corrige les remarques fondées et explique à l'utilisateur celles qu'il écarte. Un cas que `relecture/consignes.md` (« Décision ») écarte n'est ni corrigé, ni écrit comme limite ; de même pour un cas qu'écarte une limite de réflexion acceptée dans le ticket ([regles-et-limites.md](regles-et-limites.md)). Une décision qui revient à l'utilisateur lui est posée, jamais tranchée à sa place.
4. **Une remarque bloquante fondée relance un passage**, une fois le travail corrigé. Quand il ne reste que des remarques mineures, Claude les corrige et passe à la suite (seule exception : le travail d'un ticket, tableau ci-dessous).
5. **Trois passages au plus** pour une même proposition, un même développement ou un même lot de corrections (celles faites entre deux moments où l'utilisateur a la main). Tout changement que l'utilisateur demande ou choisit ensuite ouvre un nouveau compte, même pendant la discussion d'une proposition. S'il reste une remarque bloquante fondée au troisième passage, Claude s'arrête sans rien corriger de ce passage, présente ses remarques, et l'utilisateur choisit la suite : c'est souvent la solution qui est mauvaise, pas sa rédaction.
6. **Corriger en simplifiant** :
   - lire toutes les remarques avant d'en corriger une, chercher leur cause commune, et corriger en une fois tous les endroits qui disent la même chose ;
   - supprimer d'abord la phrase en cause, si Claude l'a ajoutée dans ce ticket sans que l'utilisateur l'ait demandée ; sinon la réécrire plus simplement, et n'ajouter un cas qu'en dernier. Une règle déjà en place avant le ticket ne se supprime pas et ne se résume pas pour répondre à une remarque ;
   - un paragraphe déjà corrigé après une remarque, et qui en reçoit une autre sur le fond, est réécrit entièrement, ou Claude demande à l'utilisateur s'il est utile. Une exception que demande `CLAUDE.md` (« Une règle s'écrit par son principe ») reste écrite.
7. **Une remarque bloquante n'est écartée qu'avec une preuve vérifiable** (règle en vigueur, ticket validé, code, documentation officielle), donnée à l'utilisateur.

Deux exceptions :
- `testeur` ne suit pas les règles 2 à 5, sauf la vérification de chaque remarque (règle 3) : il est relancé jusqu'à son `VALIDÉ` ;
- la relecture IA des PR ne suit pas les règles 4 et 5 : elle garde son compteur (skill `ci-livraison`, [relecture-ia.md](../ci-livraison/relecture-ia.md), « Verdict »).

## Par étape
| Ce qui est relu | Agent | Passages |
| --- | --- | --- |
| La proposition de chaque ticket, avant sa présentation (étape 1, « Chercher la solution ») | `relecteur-proposition` | Règles 4 et 5. |
| Les tests du travail (étape 2) | `testeur` | Relancé tant qu'il répond `ÉCHEC`. Un ticket qui ne change que de la documentation n'a rien à tester : `testeur` n'est pas lancé, et le compte rendu le dit. |
| Le travail, une fois `VALIDÉ` par `testeur` quand il est lancé (étape 2) | `relecteur` | Deux lancés en même temps au premier passage, un seul aux suivants. Règles 4 et 5, avec une exception : le deuxième passage a lieu aussi, sans remarque bloquante, quand les corrections du premier changent le sens d'un texte ou du code. |
| Un lot de corrections fait ensuite : demande de l'utilisateur, remarque de la relecture IA, écart trouvé avant l'envoi, conflit résolu… | `relecteur`, et `testeur` dans les cas ci-dessous | Un `relecteur` par passage, avant de présenter ou d'envoyer. Règles 4 et 5. |

Pour le workspace, l'exploitation et le modèle du proxy, le travail et chaque lot de corrections demandent en plus les vérifications de [depots-main.md](depots-main.md), « Relecture avant de rendre la main ».

**Modification de l'utilisateur** : une règle ou du code dont il a lui-même changé le sens est relu avant l'envoi. Une remarque sur ce qu'il a écrit lui est présentée ; Claude ne le modifie pas sans son accord.

**`testeur` après une correction** : une fois son `VALIDÉ` donné, il n'est relancé que si la correction change ce que fait une règle métier (règle ajoutée ou modifiée, nouveau chemin dans son code) ou modifie plus d'une cinquantaine de lignes de code, tests non compris. Sinon, dès que du code change, Claude lance lui-même vérifications et tests (`composer ci` et `composer test`, `npm run ci` et `npm test`) et vérifie que chaque test ajouté échoue avec l'ancien code (par exemple `git stash push <fichier>`, puis `git stash pop`).

## Lancer un agent
Ne jamais lui dire ce qu'on craint ni ce qu'on attend.
- **`relecteur-proposition`** : après `git fetch` du workspace et de chaque dépôt touché, lui donner le texte complet de la proposition (ticket fonctionnel et tickets techniques, tels qu'ils seraient créés) et la branche d'où partira le travail dans chaque dépôt (`main` si la release n'y existe pas encore). Après sa réponse :
  - Claude vérifie dans la documentation officielle ce que l'agent, sans accès à Internet, liste comme à y vérifier ; une affirmation fausse est traitée comme une remarque.
  - Quand la correction dépend d'une décision de l'utilisateur, le passage suivant attend sa réponse et ouvre un nouveau compte.
- **`testeur`** : lui donner les tickets (fonctionnel et techniques) et la liste des fichiers modifiés.
- **`relecteur`** : avant de le lancer, Claude fait lui-même la comparaison avec le ticket fonctionnel que demande `.claude/agents/relecteur.md` (point 4) ; une règle ou une exception qui serait bloquante est retirée, ou proposée à l'utilisateur. Mettre ensuite à jour les tickets, et la description de la PR si elle existe, pour qu'ils décrivent le travail corrigé ; après `git fetch` du workspace et de chaque dépôt touché, lui donner les tickets et la branche cible de chaque dépôt.

## Rendre compte
Une ligne par passage, dernier compris : « Passage 1 : 2 bloquantes, 5 mineures » (pour deux relecteurs, leurs remarques réunies, sans compter deux fois la même), avec ce qui a été corrigé, puis chaque remarque écartée, avec sa raison (sa preuve si elle est bloquante). Pour une proposition : « Relecture de la proposition, passage 1 : 1 bloquante, 4 mineures ».

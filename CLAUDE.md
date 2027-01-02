# Dramatoons

Site de suivi de lecture de webtoons (BD en ligne). Prod : `dramatoons.ovh`, API sur `api.dramatoons.ovh` (staging : `api-staging.`).

## Composants
- `api/` : Symfony + API Platform, MariaDB, Redis, tout en Docker. PHP n'est PAS installé sur l'hôte.
- `front/` : Vue 3 + TypeScript, en Docker également.
- `extension/` : extension navigateur commune à Firefox et aux navigateurs Chromium (`dramatoons-highlighter`, version alignée sur celle du site), en cours de création. Elle utilise `GET /webtoons?mode=ext`.

La racine est le dépôt `remi-leconte/dramatoons-workspace` : il ne contient que ce qui est commun (`CLAUDE.md`, `.claude/skills/`, `.claude/agents/`, `relecture/`, `clone-all.sh`…) et porte les tickets fonctionnels. Les 3 dossiers ci-dessus sont des dépôts git indépendants (`dramatoons-api`, `dramatoons-front`, `dramatoons-browser-extension`), comme `exploitation/` (`dramatoons-exploitation`, privé : documentation du serveur) et `proxy/` (`skeleton-reverse-proxy`, modèle public du proxy), tous ignorés par le dépôt racine : un changement se commite dans le dépôt du dossier concerné, pas à la racine. `clone-all.sh` les clone au bon endroit sur un nouveau poste.

## Où trouver une information
Ouvrir le document **avant** d'agir, dans les cas de la dernière colonne (un skill se charge par son nom).

| Document | Ce qu'on y trouve | Quand l'ouvrir |
| --- | --- | --- |
| Skill `workflow-github` | cycle d'un ticket (discussion, développement sans commit, relecture par l'utilisateur, « je valide le ticket xxx », fusion), branches, commits, PR, statuts, releases, hotfix | dès qu'on discute d'un ticket, avant de modifier un fichier d'un des dépôts, racine comprise (jamais sans ticket), et avant toute action git ou GitHub |
| Skill `ci-livraison` | workflows GitHub Actions des dépôts : CI, relecture IA, publication, livraison, retour arrière ; failles des composants ; réglages des serveurs | avant de toucher à un workflow, un Dockerfile ou un compose de production, de livrer, de revenir en arrière ou de traiter une faille d'un composant |
| Skill `regles-metier` | règles métier complètes : droits, visibilité, publication, suivis, comptes, extension, mesure de la fréquentation | avant toute conception, modification, relecture ou test touchant à un comportement décrit par une règle métier (par exemple un droit, la visibilité, un suivi, une donnée mesurée) |
| `docs/architecture.md` | vue d'ensemble : parties du projet, échanges, environnements, sécurité | pour situer une partie, et quand un ticket change une partie, un échange ou une protection |
| `docs/decisions/` | pourquoi chaque choix d'architecture a été fait, et les options écartées ; son `README.md` dit quand et comment écrire une fiche | avant de faire un choix d'architecture ou d'en remettre un en cause |
| `relecture/consignes.md` | ce que vérifie la relecture IA, la gravité des remarques, dans quel fichier écrire une règle, une convention ou une limite acceptée | avant de relire son propre travail, de traiter une remarque ou d'ajouter de la documentation |
| `exploitation/` (privé ; commencer par son `README.md`) | le serveur réel : exploitation, sauvegardes, secrets, reprise, journal | pour toute question sur le serveur ; ne rien en recopier dans un dépôt public |
| `CLAUDE.md` et `.claude/rules/` de chaque dépôt | son code : commandes, organisation, conventions, pièges | avant de travailler dans ce dépôt |

**Après un résumé de la conversation** : un skill marqué tronqué (« skill content truncated ») se relit en entier (`Read` sur son `SKILL.md`) avant de continuer, pour ne pas appliquer de mémoire les règles coupées.

En dev : le front répond sur `http://dramatoons.local:5173`, l'API sur `http://dramatoons.local:8081` (même nom d'hôte, sinon le navigateur n'envoie pas le cookie de session du site). Le réseau Docker externe `global_proxy_network` doit exister.

## Règles générales
Une règle dit comment faire. Elle est générale si son idée peut servir dans un autre projet, quels que soient ses mots ; sinon, c'est une règle du site, à sa place dans le tableau ci-dessus. Quand s'appuyer sur ces règles et comment en ajouter une : skill `workflow-github`, `regles-et-limites.md`.

**Une information à un seul endroit** : elle s'écrit dans le document dont c'est le sujet. Les autres y renvoient par un lien qui dit ce qu'on y trouve, sans la recopier ni la résumer ; ici, le renvoi dit aussi quand ouvrir le document. Une valeur écrite dans une commande ou un bloc à copier n'est pas une recopie, car cette commande ou ce bloc doit fonctionner tel quel. Une interdiction importante peut être rappelée en clair à côté du lien. Exceptions : le résumé des règles métier ci-dessous, gardé parce qu'il est chargé à chaque session, et les fiches de décision acceptées, qui ne se réécrivent pas.

**Une règle s'écrit par son principe**, dans les règles métier comme dans la documentation technique : une règle qui vaut pour tous les cas d'une famille dit ce qui les réunit (« tout essai qui vérifie le mot de passe actuel compte »), sans les énumérer, pour rester vraie quand un cas s'ajoute.
- Une **liste ouverte** est une énumération qui tient lieu de règle, et qui devient fausse quand un cas s'ajoute. Seuls ces cinq cas n'en sont pas et restent :
  - une phrase qui exclut ce qu'elle ne cite pas : elle le dit toujours avec un mot comme « seuls » ;
  - une liste qui dit de chaque cas quelque chose qui lui est propre (son message, son comportement, son rôle) ;
  - des exemples annoncés comme tels à côté du principe (« par exemple », « … »), qui ne se complètent pas quand un cas s'ajoute ;
  - une énumération qui décrit sans fixer de règle (sommaire, inventaire), qui reçoit chaque nouveau cas ;
  - une liste lue par un outil (en-tête `paths:`, configuration).
- Un nouveau cas qui doit échapper à une règle écrite par son principe s'écrit comme exception dans cette règle, dans le ticket qui l'ajoute.
- Un ticket réécrit par son principe chaque liste ouverte qu'il **touche** : il modifie la règle qui la contient (la phrase, ou seulement la partie entre deux points-virgules quand une phrase enchaîne plusieurs règles), ou il crée un cas de sa famille, même si rien d'autre ne change dans ce fichier, et quel que soit le dépôt. Les autres listes restent telles quelles, même dans la même phrase ou le même paragraphe, et une fiche de décision acceptée ne se réécrit jamais.
- La réécriture garde le sens de la règle : un cas oublié dans la liste, auquel la règle s'applique déjà dans le code, est couvert ; un cas qui y échappe s'écrit comme exception. Marche à suivre (recherche des listes, vérification dans le code, annonce) : `ticket-fonctionnel.md` du skill `workflow-github`, « Dans le cycle d'un ticket ».

**Tant qu'une action est en cours, le bouton d'une action qui en a besoin est grisé**, sur le site comme dans l'extension, jusqu'à ce que la première se termine, même par un échec ; pendant ce temps, l'action n'est ni mise en attente, ni possible au clavier. Un champ qui s'enregistre tout seul reste utilisable pendant un enregistrement, comme les boutons qui changent sa valeur, et son changement part une fois cet enregistrement réussi. Toute autre commande qui lance une action compte comme un bouton (par exemple l'envoi d'un fichier ou l'interrupteur de l'extension). Cette règle vaut pour ce qu'un ticket ajoute ou modifie : un comportement plus ancien qui s'en écarte n'est pas une remarque tant qu'un ticket ne le change pas.

**Un échec se dit à l'écran, près de ce qui a échoué** : quand une action ou un chargement demandé par la personne échoue, un message le dit, et l'écran ne présente jamais un contenu vide ou ancien comme s'il était le résultat demandé. Exception : une règle métier qui prévoit de ne rien afficher. Cette règle vaut pour ce qu'un ticket ajoute ou modifie.

**Une demande de confirmation dit ce que l'action va entraîner, et le bouton qui confirme nomme l'action.**

**Une action grave sur un compte redemande le mot de passe actuel** : toute action faite depuis une session ouverte, qui permet de prendre un compte, de le supprimer ou d'en bloquer l'accès ([OWASP](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html#require-re-authentication-for-sensitive-features)). Son application au site et ses exceptions : skill `regles-metier`, `utilisateurs.md` (« profil ») et `administration-utilisateurs.md`.

**Un ancien fonctionnement est retiré dès qu'il ne sert plus, même pour remettre la version précédente** (ce qu'est cette version, en production et en recette : fiche [0008](docs/decisions/0008-retour-a-la-version-precedente.md)).
- Un changement tient en une seule version, sauf si revenir à la version précédente ferait perdre des données ou casserait quelque chose que la personne ne peut pas refaire elle-même. La version précédente doit toujours fonctionner avec les données enregistrées.
- La documentation d'un fonctionnement est retirée par le ticket qui retire ce fonctionnement.
- Si l'ancien fonctionnement ne sert plus, même pour remettre la version précédente, le ticket qui le remplace le retire. Sinon, un ticket de retrait est créé en même temps, dans la version qui suit celle où le nouveau commence à servir.
- Seule une consigne qui décrit un geste pour revenir à la version précédente reste plus longtemps. Son ticket de retrait est créé en même temps qu'elle, deux versions plus tard : la version qui rend la consigne inutile est alors en production.
- La documentation ne parle que de la version en place et de la précédente. Elle ne cite la précédente que si le site s'en sert encore, ou si y revenir demande un geste précis. Une phrase qui peut rester vraie pour toutes les versions s'écrit sans citer de version.
- L'historique n'est pas concerné, par exemple les fiches de décision et le journal du serveur.

**Un ticket ne contient que ce que l'utilisateur a demandé ou accepté.** Rien qui change la demande n'y est ajouté sans son accord, par exemple une exception ou un cas particulier. Un ajout jugé nécessaire lui est présenté à part, comme un ajout, avec sa raison, et n'est écrit qu'après son accord.

## Limites de réflexion
Une limite dit où arrêter de réfléchir : ce qu'elle écarte ne se cherche pas et ne se signale pas, à aucune étape d'un ticket, relectures comprises. L'utilisateur seul en décide. Elle n'écarte un sujet de sécurité, de fuite ou de perte de données que si elle le dit clairement.

**Un cas improbable ne se propose pas, ne se signale pas, ne se traite pas et ne s'écrit pas comme limite**, à aucune étape d'un ticket ni dans aucun texte du projet. Il se juge au cas par cas, d'après l'usage réel, jamais d'après une liste. Cette règle ne vaut jamais pour un cas qui touche à la sécurité, à une fuite ou à une perte de données : il est toujours signalé.

**Dès qu'une erreur est gérée, quelle que soit la façon, ce que la personne fait ensuite sur le site ou dans l'extension ne se cherche pas, ne se signale pas, ne se traite pas et ne s'écrit pas comme limite**, à aucune étape d'un ticket. Cette règle ne vaut jamais pour un cas qui touche à la sécurité, à une fuite de données ou à la perte de ce qui était déjà enregistré : il est toujours signalé.

**Un cas qu'un texte sur la façon de travailler sur un ticket ne prévoit pas ne se signale pas**, sauf s'il touche à la sécurité ou à une perte de données. Les textes sur les données, les procédures du serveur, la mise en production, un hotfix ou un retour arrière ne sont pas concernés.

**Un retour ou une restauration vers une version plus ancienne que la précédente ne se cherche pas, ne se signale pas et ne s'écrit pas**, à aucune étape d'un ticket, même pour la sécurité ou une perte de données.

**La question « et si la personne connectée n'était pas le propriétaire du compte ? » ne se pose pas**, à aucune étape d'un ticket, même pour la sécurité (règle métier : `utilisateurs.md` du skill `regles-metier`, « compte » 13). Restent signalés une action qui ne respecte pas la règle « Une action grave sur un compte », une protection existante retirée ou affaiblie, et ce qui permet de voler une session ou un mot de passe ; ce qu'une personne déjà connectée peut faire ensuite ne l'est que dans les deux premiers cas.

## Règles métier
Résumé seulement : **charger le skill `regles-metier` dès qu'une tâche y touche** (tableau ci-dessus).
- un visiteur non connecté ne voit aucun webtoon ;
- un webtoon créé est dépublié ; seuls les modérateurs/administrateurs le publient ou le dépublient ;
- un webtoon dépublié n'est visible que de son créateur, de ceux qui le suivaient avant sa dépublication, et des modérateurs/administrateurs via l'administration.

## Modèle de données
- **User** : `login` (identifiant de connexion), `email` (toujours une adresse validée, fiche 0015), `pendingEmail` (adresse en attente de validation), `roles`, `verified` (non enregistré : dit si `email` est rempli), `publish` (compte actif), `lastLogin`.
- **Webtoon** :
  - `title` (WebtoonTitle principal), `secondaryTitles` ;
  - `status` (`ongoing` | `completed`), `publish` (visible de tous), `creator` (User) ;
  - `image` (nom du fichier de couverture, unique à chaque envoi ; `null` sans couverture) ;
  - `coverBlockedAt` : date du retrait de la couverture à la demande d'un ayant droit ; tant qu'elle est remplie, aucune couverture ne peut être envoyée ;
  - `averageRating` et `readersCount`, dénormalisés et recalculés à chaque écriture d'un WebtoonUser.
- **WebtoonTitle** : un titre (principal ou alternatif) rattaché à un webtoon.
- **WebtoonUser** : le suivi d'un webtoon par un lecteur, unique par couple (`reader`, `webtoon`).
  - `bookmark` : dernier chapitre lu, un entier ; il n'y a pas d'entité Chapitre.
  - `rate` : note.
  - `state` : `reading` (en cours), `pause`, `break` (« Pas intéressé »), `completed`.
  - `updated` : dernière création ou modification du suivi (vide pour un suivi antérieur à ce champ), pour le tri « Modification » de la bibliothèque.
- Rôles : `ROLE_USER` < `ROLE_MODO` < `ROLE_ADMIN` (hiérarchiques).

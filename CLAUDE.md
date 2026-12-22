# Dramatoons

Site de suivi de lecture de webtoons (BD en ligne). Prod : `dramatoons.ovh`, API sur `api.dramatoons.ovh` (staging : `api-staging.`).

## Composants
- `api/` : Symfony + API Platform, MariaDB, Redis, tout en Docker. PHP n'est PAS installé sur l'hôte.
- `front/` : Vue 3 + TypeScript, en Docker également.
- `extension/` : extension navigateur commune à Firefox et aux navigateurs Chromium (`dramatoons-highlighter`, à partir de la version 2.5.0, alignée sur celle du site), en cours de création. Elle utilise `GET /webtoons?mode=ext`.

La racine est le dépôt `remi-leconte/dramatoons-workspace` : il ne contient que ce qui est commun (`CLAUDE.md`, `.claude/skills/`, `.claude/agents/`, `relecture/`, `clone-all.sh`…) et porte les tickets fonctionnels. Les 3 dossiers ci-dessus sont des dépôts git indépendants (`dramatoons-api`, `dramatoons-front`, `dramatoons-browser-extension`), comme `exploitation/` (`dramatoons-exploitation`, privé : documentation du serveur) et `proxy/` (`skeleton-reverse-proxy`, modèle public du proxy), tous ignorés par le dépôt racine : un changement se commite dans le dépôt du dossier concerné, pas à la racine. `clone-all.sh` les clone au bon endroit sur un nouveau poste.

## Où trouver une information
Ouvrir le document **avant** d'agir, dans les cas de la dernière colonne (un skill se charge par son nom).

| Document | Ce qu'on y trouve | Quand l'ouvrir |
| --- | --- | --- |
| Skill `workflow-github` | cycle d'un ticket (discussion, développement sans commit, relecture par l'utilisateur, « je valide le ticket xxx », fusion), branches, commits, PR, statuts, releases, hotfix | dès qu'on discute d'un ticket, avant de modifier un fichier d'un des dépôts, racine comprise (jamais sans ticket), et avant toute action git ou GitHub |
| Skill `ci-livraison` | workflows GitHub Actions des dépôts : CI, relecture IA, publication, livraison, retour arrière ; réglages des serveurs | avant de toucher à un workflow, un Dockerfile ou un compose de production, de livrer ou de revenir en arrière |
| Skill `regles-metier` | règles métier complètes : droits, visibilité, publication, suivis, comptes, extension | avant toute conception, modification, relecture ou test touchant aux droits, à la visibilité, à la publication ou aux suivis |
| `docs/architecture.md` | vue d'ensemble : parties du projet, échanges, environnements, sécurité | pour situer une partie, et quand un ticket change une partie, un échange ou une protection |
| `docs/decisions/` | pourquoi chaque choix d'architecture a été fait, et les options écartées ; son `README.md` dit quand et comment écrire une fiche | avant de faire un choix d'architecture ou d'en remettre un en cause |
| `relecture/consignes.md` | ce que vérifie la relecture IA, la gravité des remarques, dans quel fichier écrire une règle, une convention ou une limite | avant de relire son propre travail, de traiter une remarque ou d'ajouter de la documentation |
| `exploitation/` (privé ; commencer par son `README.md`) | le serveur réel : exploitation, sauvegardes, secrets, reprise, journal | pour toute question sur le serveur ; ne rien en recopier dans un dépôt public |
| `CLAUDE.md` et `.claude/rules/` de chaque dépôt | son code : commandes, organisation, conventions, pièges | avant de travailler dans ce dépôt |

**Une information à un seul endroit** : elle s'écrit dans le document dont c'est le sujet. Les autres y renvoient par un lien qui dit ce qu'on y trouve, sans la recopier ni la résumer ; ici, le renvoi dit aussi quand ouvrir le document. Une valeur écrite dans une commande ou un bloc à copier n'est pas une recopie, car cette commande ou ce bloc doit fonctionner tel quel. Une interdiction importante peut être rappelée en clair à côté du lien. Exceptions : le résumé des règles métier ci-dessous, gardé parce qu'il est chargé à chaque session, et les fiches de décision acceptées, qui ne se réécrivent pas.

**Après un résumé de la conversation** : un skill marqué tronqué (« skill content truncated ») se relit en entier (`Read` sur son `SKILL.md`) avant de continuer, pour ne pas appliquer de mémoire les règles coupées.

En dev : le front répond sur `http://dramatoons.local:5173`, l'API sur `http://dramatoons.local:8081` (même nom d'hôte, sinon le navigateur n'envoie pas le cookie de session du site). Le réseau Docker externe `global_proxy_network` doit exister.

## Règles métier
Résumé seulement : **charger le skill `regles-metier` dès qu'une tâche y touche** (tableau ci-dessus).
- un visiteur non connecté ne voit aucun webtoon ;
- un webtoon créé est dépublié ; seuls les modérateurs/administrateurs le publient ou le dépublient ;
- un webtoon dépublié n'est visible que de son créateur, de ceux qui le suivaient avant sa dépublication, et des modérateurs/administrateurs via l'administration.

## Modèle de données
- **User** : `login` (identifiant de connexion), `email` (toujours une adresse validée, fiche 0015), `pendingEmail` (adresse en attente de validation), `roles`, `verified` (écrit seulement pour la version précédente : les droits viennent de `email` rempli), `publish` (compte actif), `lastLogin`.
- **Webtoon** :
  - `title` (WebtoonTitle principal), `secondaryTitles` ;
  - `status` (`ongoing` | `completed`), `publish` (visible de tous), `creator` (User) ;
  - `image` (nom du fichier de couverture, unique à chaque envoi ; `null` tant qu'aucune couverture n'a été envoyée) ;
  - `averageRating` et `readersCount`, dénormalisés et recalculés à chaque écriture d'un WebtoonUser.
- **WebtoonTitle** : un titre (principal ou alternatif) rattaché à un webtoon.
- **WebtoonUser** : le suivi d'un webtoon par un lecteur, unique par couple (`reader`, `webtoon`).
  - `bookmark` : dernier chapitre lu, un entier ; il n'y a pas d'entité Chapitre.
  - `rate` : note.
  - `state` : `reading` (en cours), `pause`, `break` (« Pas intéressé »), `completed`.
  - `updated` : dernière création ou modification du suivi (vide pour un suivi antérieur à ce champ), pour le tri « Modification » de la bibliothèque.
- Rôles : `ROLE_USER` < `ROLE_MODO` < `ROLE_ADMIN` (hiérarchiques).

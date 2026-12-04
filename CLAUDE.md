# Dramatoons

Site de suivi de lecture de webtoons (BD en ligne). Prod : `dramatoons.ovh`, API sur `api.dramatoons.ovh` (staging : `api-staging.`).

## Composants
- `api/` : Symfony + API Platform, MariaDB, Redis, tout en Docker. PHP n'est PAS installé sur l'hôte.
- `front/` : Vue 3 + TypeScript, en Docker également.
- `extension/` : extension navigateur commune à Firefox et aux navigateurs Chromium (`dramatoons-highlighter`, à partir de la version 2.5.0, alignée sur celle du site), en cours de création. Elle utilise `GET /webtoons?mode=ext`.

La racine est le dépôt `remi-leconte/dramatoons-workspace` : il ne contient que ce qui est commun (`CLAUDE.md`, `.claude/skills/`, `.claude/agents/`, `clone-all.sh`). Les 3 dossiers ci-dessus sont des dépôts git indépendants (`dramatoons-api`, `dramatoons-front`, `dramatoons-browser-extension`), ignorés par le dépôt racine : un changement de code se commite dans le dépôt du dossier concerné, pas à la racine. `clone-all.sh` les clone au bon endroit sur un nouveau poste. Le dépôt racine n'a qu'une branche `main`, sur laquelle on commite directement : il ne suit pas le workflow des 3 autres dépôts.

**Workflow git/GitHub** (branches, PR, statuts des tickets, releases, hotfix, déploiement) : charger le skill `workflow-github` avant toute action git ou GitHub dans un des dépôts de code.

**CI, relecture IA, publication, livraison, retour arrière** (workflows GitHub Actions des 3 dépôts) : charger le skill `ci-livraison` avant de toucher à un workflow, un Dockerfile ou un compose de production, de livrer ou de revenir en arrière.

**Cycle d'un ticket** (détail dans le skill `workflow-github`) :
1. on discute du ticket, sans rien créer, en vérifiant sa taille (découpage proposé au besoin) ;
2. l'utilisateur valide : Claude crée le ticket, écrit le code et ses tests sans commiter, fait vérifier par l'agent `testeur` que les tests couvrent le ticket et passent (corrige et relance jusqu'au verdict `VALIDÉ`), puis résume ce qu'il a fait ;
3. l'utilisateur relit, pose ses questions, demande des modifications (toujours sans commit ; `testeur` n'est relancé que pour une modification importante, sinon Claude lance lui-même les tests) ;
4. « je valide le ticket xxx » : Claude commite uniquement les fichiers liés au ticket, pousse, ouvre la PR (et celles des sous-tickets), qui sont relues dans GitHub par la relecture IA (check « Relecture IA », consignes dans `relecture/consignes.md`) ;
5. tous les checks verts sur toutes les PR : Claude les fusionne et met à jour les tickets (fini) ; un check rouge sur l'une d'elles (toute remarque bloquante, et les remarques mineures pendant 2 tours : skill `ci-livraison`), il ne fusionne rien, corrige sans commiter, l'explique, retour à l'étape 3.

En dev : le front répond sur `http://localhost:5173`, l'API sur `http://localhost:8081`. Le réseau Docker externe `global_proxy_network` doit exister.

## Règles métier
Les règles complètes sont dans le skill `regles-metier` (`.claude/skills/regles-metier/`). **Le charger avant toute conception, modification, relecture ou test touchant aux droits, à la visibilité, à la publication ou aux suivis.**

En résumé :
- un visiteur non connecté ne voit aucun webtoon ;
- un webtoon créé est dépublié ; seuls les modérateurs/administrateurs le publient ou le dépublient ;
- un webtoon dépublié n'est visible que de son créateur, de ceux qui le suivaient avant sa dépublication, et des modérateurs/administrateurs via l'administration.

## Modèle de données
- **User** : `login` (identifiant de connexion), `email`, `roles`, `verified` (email validé), `publish` (compte actif), `lastLogin`.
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

# Cas particuliers du cycle d'un ticket

## Mettre un ticket de côté
Sur « mets le ticket xxx de côté » (valant validation de ce commit), Claude commite le travail en cours sur la branche du ticket, au format habituel, avec un résumé qui dit où il en est, et pousse la branche, **sans ouvrir de PR** : rien n'est déclenché (ni CI, ni relecture, ni recette). Le ticket reste en `In Progress`. À la reprise, Claude fusionne la release dans la branche si elle a avancé, puis le cycle reprend à l'étape 2.

## PR extérieure
Une PR extérieure (autre auteur, fork) n'est jamais fusionnée telle quelle : son check de relecture est rouge (skill `ci-livraison`, [relecture-ia.md](../ci-livraison/relecture-ia.md), « Qui est relu »). Si son contenu est retenu, Claude le reprend sur une branche de ticket du dépôt, et le cycle normal s'applique.
Les commits du dépôt portent l'identité git locale `Rick-dev`, même auteur que le compte GitHub `remi-leconte` : une contribution extérieure se reconnaît à l'auteur de la PR ou à un fork, pas au nom des commits.

## PR ajoutée après la fusion des autres PR du ticket
Une correction d'un seul dépôt après la fusion des PR du ticket (vérification faite après un déploiement, notée dans l'exploitation) se fait sur une nouvelle branche du même sous-ticket, conforme à la règle des noms, depuis `main` ou la release à jour, avec une nouvelle PR. Avant le push, le sous-ticket reçoit une section « Correction après la fusion » qui décrit la correction et cite sa PR déjà fusionnée : la relecture ne lit pas les PR fusionnées du ticket de la PR relue, et jugerait sinon la petite correction contre tout le « À faire ». Sa relecture lit les PR déjà fusionnées des autres sous-tickets comme des PR liées (skill `ci-livraison`, [relecture-ia.md](../ci-livraison/relecture-ia.md), « Contexte »). Le sous-ticket et le ticket fonctionnel suivent les statuts habituels : `In Review` à la PR, `In Progress`, ou `Rework` si le ticket est déjà passé par la recette, sur un check rouge ([SKILL.md](SKILL.md), « Statuts des tickets »), puis `In QA` après la fusion (à la main dans le workspace, l'exploitation et le modèle du proxy, par le déploiement de la recette dans l'API et le front), et l'utilisateur recette la correction, même si le ticket était déjà plus avancé. Une PR refusée en recette suit [recette-production.md](recette-production.md).

## Ticket qui ne touche que la CI
Un ticket qui ne modifie que des workflows de CI (`.github/workflows/`), que PHPUnit et Vitest ne peuvent pas exécuter, n'a pas de test écrit : `testeur` le vérifie par relecture, Claude le teste en simulation (commandes en lecture seule sur les vraies données, sans rien écrire), et le premier run réel après la fusion sert de preuve, que Claude contrôle et signale à l'utilisateur.

## Relecture IA en échec sans verdict
Lire l'erreur du job (`gh run view <run> --log-failed`). Quota de l'abonnement atteint ou panne : ce n'est pas une remarque, le dire à l'utilisateur et relancer le job plus tard (`gh run rerun <run> --failed`). Erreur explicite sur la PR (dossier réservé `_relecture/` ou `_workspace/` versionné) : la corriger comme une remarque.

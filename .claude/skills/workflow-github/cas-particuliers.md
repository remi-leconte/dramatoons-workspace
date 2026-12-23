# Cas particuliers du cycle d'un ticket

## Mettre un ticket de côté
Sur « mets le ticket xxx de côté » (valant validation de ce commit), Claude commite le travail en cours sur la branche du ticket, au format habituel, avec un résumé qui dit où il en est, et pousse la branche, **sans ouvrir de PR** : rien n'est déclenché (ni CI, ni relecture, ni recette). Le ticket reste en `In Progress`. À la reprise, Claude fusionne la release dans la branche si elle a avancé, puis le cycle reprend à l'étape 2.

## PR extérieure
Une PR extérieure (autre auteur, fork) n'est jamais fusionnée telle quelle : son check de relecture est rouge (skill `ci-livraison`, [relecture-ia.md](../ci-livraison/relecture-ia.md), « Qui est relu »). Si son contenu est retenu, Claude le reprend sur une branche de ticket du dépôt, et le cycle normal s'applique.
Les commits du dépôt portent l'identité git locale `Rick-dev`, même auteur que le compte GitHub `remi-leconte` : une contribution extérieure se reconnaît à l'auteur de la PR ou à un fork, pas au nom des commits.

## Correction après la fusion des PR du ticket
Une correction d'un seul dépôt après la fusion des PR du ticket (vérification faite après un déploiement, notée dans l'exploitation) a son propre ticket technique, créé avec l'accord de l'utilisateur dans le dépôt concerné et rattaché au même ticket fonctionnel : sa branche, son commit et sa PR portent ce nouveau numéro, et chaque ticket technique garde ainsi une seule PR, qui fait exactement ce qu'il demande. La relecture lit les PR déjà fusionnées des autres sous-tickets comme des PR liées (skill `ci-livraison`, [relecture-ia.md](../ci-livraison/relecture-ia.md), « Contexte »). Dans l'API et le front, seulement tant que la release n'est pas en production : ensuite, une correction passe par un nouveau ticket fonctionnel (limite acceptée, même renvoi). Le nouveau ticket technique suit les statuts habituels ([SKILL.md](SKILL.md), « Statuts des tickets »). Le ticket fonctionnel repasse en `In Review` à la PR, et Claude le pose lui-même en `In QA` une fois la correction fusionnée, et déployée en recette pour l'API et le front, même si ses autres tickets techniques sont plus avancés : l'utilisateur recette la correction. Une PR refusée en recette suit [recette-production.md](recette-production.md).

## Ticket qui ne touche que la CI
Un ticket qui ne modifie que des workflows de CI (`.github/workflows/`), que PHPUnit et Vitest ne peuvent pas exécuter, n'a pas de test écrit : `testeur` le vérifie par relecture, Claude le teste en simulation (commandes en lecture seule sur les vraies données, sans rien écrire), et le premier run réel après la fusion sert de preuve, que Claude contrôle et signale à l'utilisateur.

## Relecture IA en échec sans verdict
Lire l'erreur du job (`gh run view <run> --log-failed`). Quota de l'abonnement atteint ou panne : ce n'est pas une remarque, le dire à l'utilisateur et relancer le job plus tard (`gh run rerun <run> --failed`). Erreur explicite sur la PR (dossier réservé `_relecture/` ou `_workspace/` versionné) : la corriger comme une remarque.

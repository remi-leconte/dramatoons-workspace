# Cas particuliers du cycle d'un ticket

## Mettre un ticket de côté
Sur « mets le ticket xxx de côté » (valant validation de ce commit), Claude commite le travail en cours sur la branche du ticket, au format habituel, avec un résumé qui dit où il en est, et pousse la branche, **sans ouvrir de PR** : rien n'est déclenché (ni CI, ni relecture, ni recette). Le ticket reste en `In Progress`. À la reprise, Claude fusionne la release dans la branche si elle a avancé, puis le cycle reprend à l'étape 2.

## PR extérieure
Une PR extérieure (autre auteur, fork) n'est jamais fusionnée telle quelle : son check de relecture est rouge (skill `ci-livraison`, [relecture-ia.md](../ci-livraison/relecture-ia.md), « Qui est relu »). Si son contenu est retenu, Claude le reprend sur une branche de ticket du dépôt, et le cycle normal s'applique.
Les commits du dépôt portent l'identité git locale `Rick-dev`, même auteur que le compte GitHub `remi-leconte` : une contribution extérieure se reconnaît à l'auteur de la PR ou à un fork, pas au nom des commits.

## Ticket qui ne touche que la CI
Un ticket qui ne modifie que des workflows de CI (`.github/workflows/`), que PHPUnit et Vitest ne peuvent pas exécuter, n'a pas de test écrit : `testeur` le vérifie par relecture, Claude le teste en simulation (commandes en lecture seule sur les vraies données, sans rien écrire), et le premier run réel après la fusion sert de preuve, que Claude contrôle et signale à l'utilisateur.

## Relecture IA en échec sans verdict
Lire l'erreur du job (`gh run view <run> --log-failed`). Quota de l'abonnement atteint ou panne : ce n'est pas une remarque, le dire à l'utilisateur et relancer le job plus tard (`gh run rerun <run> --failed`). Erreur explicite sur la PR (dossier réservé `_relecture/` ou `_workspace/` versionné) : la corriger comme une remarque.

## Contrôle avant envoi en échec
`avant-envoi.py` qui s'arrête avec un code autre que 0 ou 1 (2 : argument invalide ; 3 : `gh` non connecté, GitHub injoignable, ticket introuvable) n'a rien contrôlé, même si sa sortie standard est vide : le message est sur la sortie d'erreur. Claude le dit à l'utilisateur et ne passe pas les PR prêtes avant un contrôle réussi ; avant un push suivant, PR déjà prêtes, il ne pousse pas non plus avant un contrôle réussi, car chaque push relance la relecture IA.

## Passage d'un agent de relecture en échec
Quota de l'abonnement atteint, `gh` non connecté (tickets illisibles) ou réponse sans ligne « Bilan » : le passage ne compte pas. Claude le dit à l'utilisateur, qui choisit d'attendre ou de continuer, pour une proposition comme pour un travail. S'il continue, ce qui lui est présenté est annoncé comme non relu.

## Règle cassée par une fusion
Une règle `.claude/rules/` peut viser un fichier disparu sans que `pre-commit` ait tourné : deux PR fusionnées sur GitHub (l'une supprime le fichier, l'autre ajoute son chemin à la règle) ou une fusion locale sans conflit. Tout commit du dépôt est alors refusé. Comme pour un dépassement des 18 000 caractères causé par un autre ticket dans un fichier que le ticket en cours touche, Claude propose un ticket dédié, créé aussitôt avec l'accord de l'utilisateur et traité avant le ticket en cours : son commit corrige l'en-tête `paths:`, que le hook laisse donc passer ; jamais `--no-verify`.

Dans ces deux cas, avant de créer la branche du ticket dédié, Claude met de côté les changements non commités du ticket en cours (`git stash push -u`), pour que le ticket dédié parte d'une copie de travail propre et que sa PR ne contienne que lui ; pas « Mettre un ticket de côté », dont le commit serait refusé par le même hook. Une fois la PR du ticket dédié fusionnée, Claude revient sur la branche du ticket en cours, y fusionne la release (ou `main`) à jour (`git merge`, jamais de rebase d'une branche déjà envoyée), puis reprend les changements (`git stash pop`) ; un conflit sur le fichier que les deux tickets touchent se résout dans la copie de travail, puis `git stash drop`, car git garde la copie mise de côté quand la reprise a eu un conflit. Sans cette fusion, la branche n'a pas la correction et le hook refuse encore le commit.

Limite : une fusion qui a eu un conflit se termine par un commit qui passe par `pre-commit`, lequel contrôle tous les fichiers apportés par la fusion, y compris ceux que le ticket ne touche pas. Si la release (ou `main`) contient un fichier trop long ou une règle cassée, le ticket dédié se traite donc avant cette fusion, même dans le cas « juste après » de l'étape 4 de [SKILL.md](SKILL.md) ; jamais `--no-verify`.

## Commit ou envoi refusé par un hook
- Les hooks de `.githooks/` du workspace (branchés sur le workspace et les 5 autres dépôts par `clone-all.sh`, `core.hooksPath`) :
  - `commit-msg` refuse un résumé de plus de 72 caractères, un préfixe absent ou dont le label ou le numéro diffère de celui de la branche de ticket (rien à comparer sur `main`, `release/*` ou une tête détachée pendant un rebase ; un ticket dont le label change après le premier envoi de sa branche garde dans ses commits l'ancien label, celui de la branche), et `Co-Authored-By` ; les messages de git (`Merge …`, `Revert …`) y échappent ;
  - `pre-commit` refuse un fichier chargé en entier (`CLAUDE.md`, skills, `.claude/rules/`, agents, `relecture/consignes.md`) de plus de 18 000 caractères touché par le commit, et une règle `.claude/rules/` dont un chemin de `paths:` ne vise aucun fichier enregistré ;
  - `pre-push` refuse le premier envoi d'une branche dont le nom n'est ni `main`, ni `release/vX.Y.Z`, ni une branche de ticket ou de hotfix conforme ; une branche déjà envoyée n'est pas contrôlée, car la renommer fermerait sa PR.

  Corriger le message, le fichier ou la règle, ou renommer la branche (`git branch -m`), et recommencer, jamais `--no-verify` (fichier ou règle corrigé : nouvelle validation, étape 4 du cycle) ; sur un nouveau poste ou un dépôt recloné, relancer `clone-all.sh` pour rebrancher les hooks.

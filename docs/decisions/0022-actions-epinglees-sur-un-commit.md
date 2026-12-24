# 0022. Actions des workflows épinglées sur un commit, avec le réglage qui l'exige

- **État** : acceptée
- **Date** : 2026-12-24
- **Tickets** : [dramatoons-workspace#218](https://github.com/remi-leconte/dramatoons-workspace/issues/218), [dramatoons-api#266](https://github.com/remi-leconte/dramatoons-api/issues/266), [dramatoons-front#278](https://github.com/remi-leconte/dramatoons-front/issues/278), [dramatoons-browser-extension#36](https://github.com/remi-leconte/dramatoons-browser-extension/issues/36), [dramatoons-workspace#219](https://github.com/remi-leconte/dramatoons-workspace/issues/219)

## Contexte
Les workflows des dépôts s'appuient sur des actions écrites par d'autres (GitHub, Docker…). Le site les désignait par une étiquette (`@v4`), que quiconque contrôle le dépôt de l'action peut déplacer vers un autre code. C'est arrivé en mars 2025 à `tj-actions/changed-files`, dont les étiquettes ont été déplacées vers un code qui volait les secrets. Or certaines de ces actions tournent dans les jobs qui publient les images déployées en recette puis en production, avec un jeton qui peut écrire dans le registre d'images. La livraison de l'extension et la relecture IA épinglaient déjà leurs actions sur un commit, pas le site ni les contrôles des PR de l'extension.

GitHub recommande d'épingler chaque action sur un commit complet, seule façon d'utiliser une version immuable ([Secure use reference](https://docs.github.com/en/actions/reference/security/secure-use)), et propose un réglage du dépôt qui refuse toute action non épinglée ([GitHub Changelog](https://github.blog/changelog/2025-08-15-github-actions-policy-now-supports-blocking-and-sha-pinning-actions/)).

## Critères du choix
- Qu'une action ne puisse pas changer de code sans une modification relue.
- Qu'un oubli soit refusé sans dépendre de la vigilance de la relecture.
- Outils standard, sans procédure avec des exceptions.

## Options étudiées
- Garder les étiquettes.
- Épingler seulement les jobs qui reçoivent un jeton qui écrit ou un secret.
- Épingler toutes les actions, sans le réglage.
- Épingler toutes les actions, avec le réglage qui l'exige.

## Décision
Toutes les actions de tous les workflows sont épinglées sur un commit complet, avec leur version en commentaire, et le réglage qui l'exige est activé dans chaque dépôt. C'est la seule option où un oubli est refusé par GitHub lui-même ; et le réglage s'appliquant au dépôt entier, il impose d'épingler aussi les jobs sans secret.

## Conséquences
- Une action ne reçoit plus ses correctifs d'elle-même : elle se met à jour par un ticket, tant que les mises à jour ne sont pas proposées automatiquement ([dramatoons-exploitation#50](https://github.com/remi-leconte/dramatoons-exploitation/issues/50)).
- Les workflows réutilisables restent appelés par une branche : la relecture commune, appelée par `@main`, a tourné avec le réglage actif lors d'un essai (la documentation de GitHub ne parle que d'un appel par étiquette). Elle dépend donc de la protection de `main` du workspace.

## Avantages et inconvénients des options
### Garder les étiquettes
- Avantage : les correctifs des actions arrivent sans rien faire.
- Inconvénient : le code exécuté peut changer à tout moment, y compris dans les jobs qui publient les images de production.

### Épingler seulement les jobs qui reçoivent un jeton qui écrit ou un secret
- Avantage : moins de versions à tenir à jour.
- Inconvénient : la frontière se surveille à la main à chaque modification d'un workflow, et le réglage ne peut pas être activé.

### Épingler toutes les actions, sans le réglage
- Avantage : même protection tant que personne n'oublie.
- Inconvénient : un oubli n'est repéré que si la relecture le voit.

### Épingler toutes les actions, avec le réglage
- Avantage : un oubli est refusé avant que l'action ne tourne.
- Inconvénient : toutes les actions sont à mettre à jour, y compris celles des contrôles sans secret.

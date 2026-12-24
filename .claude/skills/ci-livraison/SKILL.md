---
name: ci-livraison
description: CI, relecture IA, publication, déploiement en recette, livraison en production, retour arrière et statuts posés par les workflows, pour l'API, le front et l'extension de Dramatoons, et relecteur IA commun du workspace. À charger avant de modifier un fichier de `.github/workflows/`, un Dockerfile ou un fichier compose de production, avant de livrer ou de revenir en arrière (recette ou production), ou pour comprendre un check, un run ou un statut de ticket posé par un workflow.
---

# CI et livraison de Dramatoons

Ce skill décrit les workflows GitHub Actions des dépôts. Le cycle d'un ticket (branches, PR, statuts manuels, recette, mise en production) est dans le skill `workflow-github`.

Ce fichier couvre la CI, la publication et le déploiement en recette, la livraison en production de l'API et du front, et les statuts posés par les workflows. Ne lire les autres fichiers que pour leur sujet. Quand une règle renvoie à un autre fichier, le lire aussi avant de l'appliquer.

| Sujet | Fichier |
| --- | --- |
| Relecture IA (`relecture.yml`, relecteur commun, verdict et compteur des relectures bloquées par des mineures) | [relecture-ia.md](relecture-ia.md) |
| Configuration des serveurs (`.env.local`, `.env.image`, variables de l'API et du front) | [serveurs.md](serveurs.md) |
| Retour arrière, en recette ou en production | [retour-arriere.md](retour-arriere.md) |
| Livraison de l'extension | [extension.md](extension.md) |

## CI (`.github/workflows/ci.yml`)
Tourne sur chaque PR vers `main` ou `release/*` (API, front) ou vers `main` (extension), sur un runner Ubuntu de GitHub. Les checks sont obligatoires pour fusionner (rulesets) ; vers `release/*`, et vers `main` pour l'extension, s'y ajoute « Relecture / Relecture IA » ([relecture-ia.md](relecture-ia.md)).

| Check | API | Front | Extension |
| --- | --- | --- | --- |
| Vérifications | `composer install` (dev compris), puis `composer ci` | Node 24, `npm ci`, puis `npm run ci` | `npm ci`, puis `npm run ci` |
| Tests | MariaDB et Redis en services du job (`DATABASE_URL`, `REDIS_URL` dans l'`env` du job), `composer install`, puis `composer test` | Node 24, `npm ci`, puis `npm test` | `npm ci`, puis `npm test` |
| Image prod | construit l'étape `prod` de `docker/php/Dockerfile`, sans la publier | construit l'étape `prod` du `Dockerfile`, sans la publier | – |

`composer ci` (API) enchaîne :
1. `composer validate` (les avertissements ne bloquent pas) ;
2. `doctrine:schema:validate --skip-sync` : mapping cohérent, sans base ;
3. `cache:warmup --env=dev` : compile le conteneur de dev que lit PHPStan ;
4. PHPStan niveau 5 sur `src/` (`phpstan.dist.neon`, extensions Symfony et Doctrine).

Le job n'a pas de base : Symfony y lit le `.env` versionné, dont le `DATABASE_URL` n'est jamais contacté. `lint:container` n'est pas lancé : il échoue sur un service de formulaire de VichUploader, qui exige `symfony/form`, absent (l'API n'a pas de formulaire).

`npm run ci` (front) enchaîne, sans rien corriger : `type-check` (vue-tsc), `oxlint` puis `eslint` (tout avertissement compte comme une erreur), `prettier --check` sur `src/` (corriger avec `npm run format`).

`npm run ci` (extension) enchaîne :
1. `scripts/verifier.mjs` : manifeste valide, de la version de `package.json`, fichiers référencés présents, syntaxe de chaque fichier JS selon la convention `.mjs`/`.js` (`extension/CLAUDE.md`) ; `web-ext lint` ne suit que Firefox, ce script couvre aussi ce qui ne sert qu'à Chromium ;
2. `scripts/lint-firefox.mjs` : `web-ext lint` sur `src/` (le validateur du store de Mozilla) ; tout avertissement échoue, sauf `BACKGROUND_SERVICE_WORKER_IGNORED` (Firefox ignore exprès la clé `service_worker` de Chromium) ;
3. `scripts/construire.mjs` : le zip de production ;
4. `scripts/lint-firefox.mjs dist/src` : le validateur sur la copie de production.

**Failles des dépendances** : la CI ne lance pas `composer audit` ni `npm audit`, car une faille publiée rendrait rouges toutes les PR, même sans rapport. Les alertes Dependabot sont activées sur l'API, le front et l'extension, mais leurs emails n'arrivent pas, et elles ne partent que pour les failles revues par GitHub ([documentation](https://docs.github.com/en/code-security/dependabot/dependabot-alerts/about-dependabot-alerts)) : pour l'API, `composer audit` en trouve que GitHub n'a pas encore revues. L'API a donc en plus le workflow « Failles » (`.github/workflows/failles.yml`), hors des PR : chaque jour sur `main`, à chaque `push` sur `main` ou `release/*`, et à la main. Il lance `composer audit --locked` (paquets abandonnés seulement signalés), liste les failles dans le résumé du run, et donne leur décompte par gravité dans une annotation de titre « Failles » : avertissement « 61 (22 high, 11 low, 28 medium) », note « 0 », ou avertissement « Vérification impossible (code N) », avec le code de sortie de l'outil, quand il n'a pas donné de résultat utilisable ; une faille sans gravité y est comptée comme « inconnue ». Il réussit toujours, même avec des failles ([0019](../../../docs/decisions/0019-surveillance-des-failles-hors-des-pr.md)) : son check s'attache au dernier commit de `main` ou de la release, et apparaît donc sur les PR qui en partent (mise en production, report de `main` dans la release, hotfix) ; rouge, il les bloquerait. Seule une panne de l'installation de PHP ou de Composer (passagère) peut encore le rendre rouge : relancer le run. GitHub désactive un workflow planifié après 60 jours sans activité dans un dépôt public : la date du dernier run sur `main` le montre. Il reste alors désactivé, même pour un `push`, jusqu'à sa réactivation à la main (`gh workflow enable failles.yml -R remi-leconte/dramatoons-api`, ou l'onglet Actions du dépôt). La ligne des failles prévient à la place des emails : le skill `workflow-github`, [failles.sh](../workflow-github/failles.sh), la donne au début de la discussion d'un ticket et dans le compte rendu de ses checks. Elle compte la production seulement : les alertes Dependabot ouvertes du front et de l'extension (dépendances de développement comprises, sauf les alertes à faible impact que la règle prédéfinie de GitHub classe `auto_dismissed`), et l'annotation « Failles » du dernier run terminé sur `main` de l'API, avec la date de son dernier lancement. Limite acceptée pour l'extension : Dependabot ne lit que `main`, qui attend la publication sur les stores ; la ligne compte donc la prochaine version (« Extension (prochaine version) »), et une faille corrigée en sort avant la publication. « Décompte impossible » remplace le décompte d'un dépôt quand GitHub ne répond pas, et pour l'API quand aucun run n'a eu lieu sur `main`, quand le dernier date de plus de 2 jours (workflow désactivé ou planification en retard), quand il est en échec ou sans résultat. La correction se fait par un ticket dédié (`composer update` puis `composer audit`, ou `npm update` puis `npm audit`). Les mises à jour automatiques de Dependabot ne sont pas activées : leurs PR, d'un autre auteur, ne suivraient pas le workflow.

**Actions épinglées** : dans tous les dépôts, chaque action tierce est désignée par un commit complet, avec sa version en commentaire (`uses: docker/login-action@<commit> # v4.8.0`), et non par une étiquette, qu'un tiers peut déplacer vers un autre code ([fiche 0022](../../../docs/decisions/0022-actions-epinglees-sur-un-commit.md)). Le réglage « Require actions to be pinned to a full-length commit SHA » (Settings > Actions > General) l'exige dans chaque dépôt : un workflow qui utilise une action non épinglée échoue avant de la lancer. Un workflow réutilisable appelé par une branche passe le réglage : la relecture commune, appelée par `@main`, a tourné avec le réglage actif (essai du 2026-12-24 sur l'exploitation ; la documentation de GitHub ne parle que d'un appel par étiquette). Tant que les mises à jour ne sont pas proposées automatiquement (remi-leconte/dramatoons-exploitation#50), une action ne change que par un ticket : prendre le commit de l'étiquette de la nouvelle version (`gh api repos/<propriétaire>/<action>/commits/<étiquette> --jq .sha`) et mettre à jour le commentaire de version, partout où l'action sert.

## Publication et déploiement en recette (`.github/workflows/publish.yml`, API et front)
Déclenché par un `push` sur `release/*` (la fusion d'une PR), jamais par une PR.

- **Publication image** : construit l'étape `prod` du Dockerfile (`linux/amd64`) et la publie, publique, sur `ghcr.io/remi-leconte/dramatoons-api` (seule l'image `php`, qui sert aussi aux services `worker`, qui envoie les emails, et `scheduler`, qui exécute les tâches planifiées ; nginx, MariaDB et Redis sont des images officielles) ou `ghcr.io/remi-leconte/dramatoons-front`. Étiquettes `release-vX.Y.Z` (dernière fusion) et `sha-<commit>`, pas de `latest`. L'image du front porte la version de sa release, déduite du nom de la branche (`--build-arg APP_VERSION`) et affichée dans le pied de page. `.dockerignore` exclut de l'image ce qui ne sert pas en production (tests, outillage de dev, `CLAUDE.md`, `README.md`), et les outils de `require-dev` (PHPStan, PHPUnit) n'y sont pas installés. Ce job est distinct du check « Image prod » de la CI. Les publications d'une branche passent l'une après l'autre ; sur trois fusions très rapprochées, celle du milieu, encore en attente, est remplacée et son `sha-<commit>` n'est pas publié.
- **Déploiement recette** : dans l'environnement GitHub `staging`, dont les secrets (`SSH_HOST`, `SSH_KNOWN_HOSTS`, `SSH_PRIVATE_KEY`, `PROJECT_TOKEN`) ne sont donnés qu'à `release/*`. Il lance en SSH le script de déploiement du serveur (versionné dans le dépôt privé `exploitation/`), avec seulement le nom du dépôt (`api` ou `front`) et le commit. Le script télécharge les fichiers compose de ce commit (et `docker/nginx/default.conf` pour l'API), récupère l'image `sha-<commit>`, redémarre tous les services du fichier compose (les migrations de l'API passent au démarrage de `php` ; les services `worker` et `scheduler` de l'API, sans migrations, envoient les emails et exécutent les tâches planifiées ; les services que le fichier compose ne connaît plus sont supprimés), vérifie que le service répond, puis supprime les anciennes images. Le dossier de la recette ne contient que `.env.local`, `.env.image`, les fichiers téléchargés (et `config/jwt/` pour l'API), sans le code. Les journaux d'Actions sont publics : le script n'y écrit ni configuration ni journaux des conteneurs.
- **Droits** : aucun par défaut (`permissions: {}`). « Publication image » : `contents: read`, `packages: write`, aucun secret. « Déploiement recette » : `contents: read` et `pull-requests: read` (retrouver la PR fusionnée), plus les secrets de son environnement.

## Livraison en production (`.github/workflows/livraison.yml`, API et front)
Déclenché par un `push` sur `main` (fusion d'une release) :
1. **Release fusionnée** : retrouve la PR fusionnée et sa branche `release/vX.Y.Z` (un hotfix passe aussi par sa release). Une fusion qui ne vient pas d'une release ne livre rien. Échoue sans rien livrer si le contenu de `main` diffère du dernier commit de la release (hotfix non repris dans la release, conflit résolu à la fusion) ou si le tag `vX.Y.Z` existe déjà.
2. **Version** : ajoute l'étiquette `vX.Y.Z` à l'image `sha-<dernier commit de la release>`, celle qui a été recettée, sans la reconstruire, et pose le tag `vX.Y.Z` sur `main`. Un tag posé avec le `GITHUB_TOKEN` ne déclenche aucun workflow : la suite se fait dans celui-ci.
3. **Déploiement production** : attend l'approbation de l'utilisateur (environnement `production`, sans contournement par un administrateur, secrets donnés seulement à `main`), puis déploie `vX.Y.Z`. La recette n'est pas redéployée. Pour l'API, le script sauvegarde d'abord la base et ne déploie rien si la sauvegarde échoue.

- Droits : « Release fusionnée » `contents: read`, `pull-requests: read` ; « Version » `contents: write`, `packages: write` ; « Déploiement production » aucun droit, seulement les secrets de son environnement.
- Les livraisons passent l'une après l'autre (concurrence `livraison`) : un run qui attend l'approbation bloque le suivant. Si la version ne doit pas partir, **rejeter** le job « Déploiement production », puis corriger par un hotfix.
- Approuver la production de l'API avant celle du front : le nouveau front peut appeler des points d'entrée que seule la nouvelle API connaît.
- **Interdit à Claude d'agir sur un déploiement en production** (liste des actions interdites : skill `workflow-github`, « Règles de base »).

## Statuts des tickets posés par les workflows (API et front)
Les jobs « Déploiement recette » et « Déploiement production » finissent par une étape « Statuts des tickets » (`gh project`) :
- recette : le ticket de la PR fusionnée (lu dans le nom de sa branche) passe en `In QA`, s'il est en `In Review`. Une fusion qui ne vient pas d'une branche de ticket ne change rien. Une relance du job (retour arrière, déploiement échoué) ne change aucun statut : le commit redéployé n'est pas forcément la dernière version du ticket ;
- production : les tickets du dépôt dont le champ Release vaut la version livrée, et qui sont en `Ready to Deploy`, passent en `Done`. Chaque ticket technique a donc sa propre Release ; le ticket fonctionnel, dans le workspace, n'est jamais touché par ces étapes. Les tickets de l'API passent en `Done` à l'approbation de sa production, ceux du front à la sienne.

Le `GITHUB_TOKEN` ne peut pas écrire dans un projet d'utilisateur : l'étape utilise le secret d'environnement `PROJECT_TOKEN`, qui n'existe que dans `staging` et `production` (jamais donné à une PR), et trouve le projet par `--owner "@me"`. Un jeton d'un autre compte fait le plus souvent échouer l'étape, parfois avec un simple avertissement. Il expire : sa création et son renouvellement sont décrits dans le dépôt privé `exploitation/` ; le renouveler dans les deux environnements de l'API et du front.

L'étape ne fait jamais échouer le job (`continue-on-error`) : relancer un déploiement pour un statut serait pire que de le corriger à la main. Le run signale une étape en échec par une erreur, une étape sans ticket à changer par un avertissement, une relance par une notice. Se corrigent à la main (skill `workflow-github`) : ces cas, un ticket principal d'un ancien ticket en avance sur son sous-ticket, et le ticket dont le run « Publication » a été remplacé par la concurrence.

L'étape contient les identifiants du projet, du champ Status et de ses options, mais aussi les noms `In Review`, `Ready to Deploy` et `Release`, utilisés comme filtres : renommer ou recréer l'un d'eux impose de mettre l'étape à jour.

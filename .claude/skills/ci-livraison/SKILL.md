---
name: ci-livraison
description: CI, relecture IA, publication, déploiement en recette, livraison en production, retour arrière et statuts posés par les workflows, pour l'API, le front et l'extension de Dramatoons, et relecteur IA commun du workspace. À charger avant de modifier un fichier de `.github/workflows/`, un Dockerfile ou un fichier compose de production, avant de livrer ou de revenir en arrière (recette ou production), ou pour comprendre un check, un run ou un statut de ticket posé par un workflow.
---

# CI et livraison de Dramatoons

Ce skill décrit les workflows GitHub Actions des dépôts. Le cycle d'un ticket (branches, PR, statuts manuels, recette, mise en production) est dans le skill `workflow-github`.

## CI (`.github/workflows/ci.yml`)
Tourne sur chaque PR vers `main` ou `release/*` (API, front) ou vers `main` (extension), sur un runner Ubuntu de GitHub. Les checks sont obligatoires pour fusionner (rulesets) ; vers `release/*`, et vers `main` pour l'extension, s'y ajoute « Relecture IA ».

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

**Failles des dépendances** : la CI ne lance pas `composer audit` ni `npm audit`, car une faille publiée rendrait rouges toutes les PR, même sans rapport. Les alertes Dependabot des dépôts préviennent ; la correction se fait par un ticket dédié (`composer update` puis `composer audit`, ou `npm update` puis `npm audit`). Les mises à jour automatiques de Dependabot ne sont pas activées : leurs PR, d'un autre auteur, ne suivraient pas le workflow.

## Relecture IA (`.github/workflows/relecture.yml`)
Relit chaque PR vers `release/*` (API, front) ou vers `main` (extension, workspace), à l'ouverture, à chaque push et à la sortie de brouillon, avec Claude Code (`anthropics/claude-code-action`), et produit le check « Relecture IA ». Les consignes du relecteur sont dans `relecture/consignes.md` (workspace). Le relecteur commun (`.github/workflows/relecture.yml` du workspace, appelable par `workflow_call` avec `secrets: inherit`) relit les PR du workspace ; les autres dépôts gardent leur copie jusqu'à workspace#29.

- **Qui est relu** : seulement les PR de `remi-leconte` dont la branche vient du dépôt ; le jeton de l'abonnement (`CLAUDE_CODE_OAUTH_TOKEN`) n'est jamais utilisé pour une PR extérieure. Pour toute autre PR, le check est rouge (« pas de relecture IA ») plutôt que sauté, car un check sauté compte comme réussi : une PR extérieure n'est jamais fusionnée telle quelle, son contenu est repris sur une branche de ticket. Un brouillon a un check rouge (« pas encore relu ») jusqu'au passage en prêt. Un nouveau push annule la relecture en cours.
- **Synchronisation** : une PR `main` → `release/*` (après un hotfix ou une livraison) a le check vert sans relecture, son contenu étant déjà relu et livré. L'extension n'a pas de PR de synchronisation.
- **Contexte** : le job rassemble d'abord, sans IA, dans `_relecture/` : la PR, son ticket, son parent (le ticket fonctionnel, dans `dramatoons-workspace`, ou le ticket principal d'un ancien ticket) et tous les sous-tickets de ce parent, et les PR ouvertes des autres dépôts pour ces tickets (de `remi-leconte`, branche du dépôt) ; plusieurs PR pour un même ticket sont signalées. PR liées de l'API et du front : vers la release de la PR relue, ou, depuis un dépôt sans release, vers n'importe quelle `release/*` (le jeton ne lit pas le champ Release : le relecteur vérifie que l'API et le front visent la même) ; des autres dépôts : vers `main`. Le relecteur commun ne cherche pas de PR au ticket fonctionnel, et la relecture d'un dépôt public ne lit rien de `dramatoons-exploitation` (`depots-prives.txt`) : son commentaire est public. Les PR d'un ticket s'ouvrent en brouillon puis passent prêtes ensemble (`gh pr ready`), pour que chaque relecture trouve les autres.
- Une branche hors convention ou un ticket introuvable n'arrête pas le job : la relecture le signale comme remarque. Une autre erreur de lecture d'un ticket (GitHub indisponible) fait échouer le job sans verdict. Une PR qui versionne `_relecture/` ou `_workspace/` (dossiers écrits par le job) fait échouer le check sans verdict.
- **Isolement du relecteur** : outils Read, Glob et Grep seulement (`--tools`), limités au dossier de travail (pas de `--allowedTools` : toute autre lecture demande une permission que personne n'accorde). La configuration Claude du dépôt relu (`CLAUDE.md`, `.claude/`, `.mcp.json`) n'est pas chargée (`--setting-sources user`). L'action remet le `CLAUDE.md` et le `.claude/` de la branche cible ; ceux de la PR sont copiés dans `_relecture/` (`CLAUDE.pr.md`, `claude.pr/`) et lus comme une donnée. Le workspace est cloné depuis `main` dans `_workspace/`, même pour une PR du workspace : une PR n'est jamais relue avec les consignes ni les skills qu'elle modifie.
- **Limite** : GitHub exécute le `relecture.yml` de la PR elle-même ; une PR qui le modifie change sa propre relecture. Les consignes demandent de relire ce fichier en premier et de bloquer tout affaiblissement. Les workflows d'un contributeur extérieur attendent une approbation (réglage du dépôt « Require approval for all external contributors »).
- Les actions de ce job (`actions/checkout`, l'action Claude) sont épinglées sur un commit, et non sur une étiquette : elles reçoivent le jeton de l'abonnement. Les mettre à jour volontairement.
- On ne change jamais la cible d'une PR relue : son check resterait celui de l'ancienne cible ; la fermer et en ouvrir une autre. La relecture n'écoute pas `edited` : chaque modification de la PR lancerait un run, et un run sauté remplacerait un verdict rouge par un check réussi. Une correction de la seule description se fait relire en relançant le dernier run « Relecture » (`gh run rerun <run>`).
- **Verdict** : le relecteur classe chaque remarque `bloquante` ou `mineure` (critères dans `relecture/consignes.md`) ; le workflow, et non le relecteur, en tire le check, avec un compteur par PR (donc par ticket technique) de tours de remarques mineures, qui part à 2 :
  - au moins une remarque bloquante : rouge, compteur remis à 2 ;
  - seulement des remarques mineures, compteur au-dessus de 0 : rouge, compteur diminué de 1 ;
  - seulement des remarques mineures, compteur à 0 : vert ; le commentaire « VALIDÉE » est publié avec le résumé, sans les remarques mineures ;
  - aucune remarque : vert, compteur inchangé.

  Le relecteur analyse toujours toute la PR, même compteur à 0. Le compteur n'est stocké nulle part : chaque relecture le recalcule à partir de la marque `<!-- relecture-ia gravite=… -->` de ses commentaires précédents sur la PR, ceux de `github-actions[bot]` seulement (n'importe qui peut imiter la marque), et la dernière marque de chacun (le texte du relecteur peut en citer une). Le commentaire affiche les tours encore bloquants. Un résultat du relecteur absent ou mal formé fait échouer le check ; une gravité inattendue compte comme bloquante.
  - **Limites** : toute relance d'un run compte comme un tour de plus, y compris celle d'une PR liée inchangée, relancée après une correction poussée sur une autre PR du ticket. À l'inverse, un tour dont le commentaire n'est pas publié (run annulé par un nouveau push entre les deux jobs, échec du job de commentaire) ne compte pas : s'il avait une remarque bloquante, le compteur n'est pas remis à 2 ; une remarque bloquante encore présente bloque toujours au tour suivant.
- Un second job, seul à pouvoir écrire sur la PR, publie le verdict en commentaire ; le texte passe par une sortie de job, ce qui permet de relancer le run. La relecture ne fusionne rien et la fusion automatique de GitHub n'est pas utilisée : Claude fusionne toutes les PR d'un ticket ensemble (skill `workflow-github`).
- Le check est exigé par le ruleset des releases (et de `main` pour l'extension et le workspace). Les PR `release/*` → `main` ne sont pas relues : le ruleset de `main` de l'API et du front ne doit pas l'exiger.
- Chaque relecture consomme le quota de l'abonnement ; quota atteint : check rouge, relancer plus tard (« Re-run failed jobs »). Après une correction poussée sur une seule PR d'un ticket, relancer aussi la relecture des autres.

## Publication et déploiement en recette (`.github/workflows/publish.yml`, API et front)
Déclenché par un `push` sur `release/*` (la fusion d'une PR), jamais par une PR.

- **Publication image** : construit l'étape `prod` du Dockerfile (`linux/amd64`) et la publie, publique, sur `ghcr.io/remi-leconte/dramatoons-api` (seule l'image `php`, qui sert aussi au service `worker` des tâches planifiées ; nginx, MariaDB et Redis sont des images officielles) ou `ghcr.io/remi-leconte/dramatoons-front`. Étiquettes `release-vX.Y.Z` (dernière fusion) et `sha-<commit>`, pas de `latest`. L'image du front porte la version de sa release, déduite du nom de la branche (`--build-arg APP_VERSION`) et affichée dans le pied de page. `.dockerignore` exclut de l'image ce qui ne sert pas en production (tests, outillage de dev, `CLAUDE.md`, `README.md`), et les outils de `require-dev` (PHPStan, PHPUnit) n'y sont pas installés. Ce job est distinct du check « Image prod » de la CI. Les publications d'une branche passent l'une après l'autre ; sur trois fusions très rapprochées, celle du milieu, encore en attente, est remplacée et son `sha-<commit>` n'est pas publié.
- **Déploiement recette** : dans l'environnement GitHub `staging`, dont les secrets (`SSH_HOST`, `SSH_KNOWN_HOSTS`, `SSH_PRIVATE_KEY`, `PROJECT_TOKEN`) ne sont donnés qu'à `release/*`. Il lance en SSH le script de déploiement du serveur (versionné dans le dépôt privé `exploitation/`), avec seulement le nom du dépôt (`api` ou `front`) et le commit. Le script télécharge les fichiers compose de ce commit (et `docker/nginx/default.conf` pour l'API), récupère l'image `sha-<commit>`, redémarre tous les services du fichier compose (les migrations de l'API passent au démarrage de `php` ; le `worker` de l'API, sans migrations, exécute les tâches planifiées), vérifie que le service répond, puis supprime les anciennes images. Le dossier de la recette ne contient que `.env.local`, `.env.image`, les fichiers téléchargés (et `config/jwt/` pour l'API), sans le code. Les journaux d'Actions sont publics : le script n'y écrit ni configuration ni journaux des conteneurs.
- **Droits** : aucun par défaut (`permissions: {}`). « Publication image » : `contents: read`, `packages: write`, aucun secret. « Déploiement recette » : `contents: read` et `pull-requests: read` (retrouver la PR fusionnée), plus les secrets de son environnement.
- Après un déploiement réussi, le ticket de la PR fusionnée passe en `In QA` (voir « Statuts des tickets »).

### Configuration des serveurs
Le serveur réel (inventaire, dossiers, comptes, script de déploiement, sauvegardes, proxy, liste des secrets) est décrit dans le dépôt privé `exploitation/` (DEX, PRA, journal) : le lire pour toute question sur le serveur ; ne jamais en recopier le contenu dans un dépôt public.

Chaque serveur a un `.env.local` non versionné, passé à Compose par `docker compose --env-file .env.local --env-file .env.image …`. `.env.image` ne contient que l'`IMAGE_TAG` qui tourne (`sha-<commit>` en recette, `vX.Y.Z` en prod), écrit par le script de déploiement ; sans lui, Compose refuse. Sans `--env-file .env.local`, une commande `docker compose` lit le `.env` de dev et vise la pile de dev. Compose remplace les `$` : une valeur qui en contient se met entre apostrophes.

- Proxy du serveur : sur une adresse privée, il ajoute l'IP du client à `X-Forwarded-For`, que le nginx de l'API lit (`real_ip`) ; sans elle, tous les lecteurs comptent comme une seule adresse (limite de débit, tentatives de connexion).
- Communs : `COMPOSE_FILE=compose.yaml:compose.prod.yaml`, `DEPLOY_ENV` (`staging` ou `prod` : nom du projet Compose, et des volumes pour l'API), `HTTP_PORT` (port local de nginx).
- API : variables `MARIADB_*` (`MARIADB_USER` et `MARIADB_PASSWORD` sans `@ : / ? # %`, car ils entrent dans `DATABASE_URL`), `APP_SECRET`, `DEFAULT_URI`, `FRONTEND_URL`, `CORS_ALLOW_ORIGIN`, `MAILER_DSN`, `JWT_PASSPHRASE` (obligatoires : Compose refuse de démarrer sans) ; `INITIAL_ADMIN_EMAIL`, `INITIAL_ADMIN_PASSWORD`, `DELETED_USER_PASSWORD`, seulement pour `app:create-admin` et `app:create-deleted-user`. Une nouvelle variable s'ajoute dans `.env` (valeur de dev) et dans l'`environment` de `compose.prod.yaml`.
- Front : `API_URL` (obligatoire) et `STAGING_AUTH` (recette seulement, `login:mot de passe`) ; nginx les écrit entre apostrophes dans `config.js` au démarrage (`docker/40-config-js.sh`) : elles ne doivent contenir ni `'` ni `\`, sinon `config.js` est invalide, `window.APP_CONFIG` n'est pas défini et le site ne fonctionne plus.

### Revenir en arrière en recette
- Dans GitHub, ouvrir le run « Publication » d'un commit précédent de la release et relancer **seulement** son job « Déploiement recette » (« Re-run this job ») : l'image déjà publiée, celle qui a été recettée, est redéployée. « Re-run all jobs » reconstruirait l'image et déplacerait `release-vX.Y.Z` : à éviter.
- Au-delà de 30 jours, GitHub ne relance plus le job : lancer à la main sur le serveur le script de déploiement avec le commit voulu.
- **API, migrations** : l'ancienne image ne défait pas les migrations (son entrypoint ignore celles qu'il ne connaît pas). Si les commits annulés contiennent une migration, la défaire d'abord depuis l'image qui tourne encore, seule à contenir son `down()` : `docker compose --env-file .env.local --env-file .env.image exec -u www-data php php bin/console doctrine:migrations:migrate 'DoctrineMigrations\Version<précédente>' --no-interaction`, puis redéployer. Une migration irréversible impose de restaurer la sauvegarde de la base.

## Livraison en production (`.github/workflows/livraison.yml`, API et front)
Déclenché par un `push` sur `main` (fusion d'une release) :
1. **Release fusionnée** : retrouve la PR fusionnée et sa branche `release/vX.Y.Z` (un hotfix passe aussi par sa release). Une fusion qui ne vient pas d'une release ne livre rien. Échoue sans rien livrer si le contenu de `main` diffère du dernier commit de la release (hotfix non repris dans la release, conflit résolu à la fusion) ou si le tag `vX.Y.Z` existe déjà.
2. **Version** : ajoute l'étiquette `vX.Y.Z` à l'image `sha-<dernier commit de la release>`, celle qui a été recettée, sans la reconstruire, et pose le tag `vX.Y.Z` sur `main`. Un tag posé avec le `GITHUB_TOKEN` ne déclenche aucun workflow : la suite se fait dans celui-ci.
3. **Déploiement production** : attend l'approbation de l'utilisateur (environnement `production`, sans contournement par un administrateur, secrets donnés seulement à `main`), puis déploie `vX.Y.Z`. La recette n'est pas redéployée. Pour l'API, le script sauvegarde d'abord la base et ne déploie rien si la sauvegarde échoue. Après le déploiement, les tickets de la version passent en `Done`.

- Droits : « Release fusionnée » `contents: read`, `pull-requests: read` ; « Version » `contents: write`, `packages: write` ; « Déploiement production » aucun droit, seulement les secrets de son environnement.
- Les livraisons passent l'une après l'autre (concurrence `livraison`) : un run qui attend l'approbation bloque le suivant. Si la version ne doit pas partir, **rejeter** le job « Déploiement production », puis corriger par un hotfix.
- Approuver la production de l'API avant celle du front : le nouveau front peut appeler des points d'entrée que seule la nouvelle API connaît.
- **Revenir à la version précédente** : dans le run « Livraison » de cette version, relancer **seulement** « Déploiement production » (dans les 30 jours, nouvelle approbation), ou lancer à la main sur le serveur le script de déploiement avec son `vX.Y.Z`. Les migrations de l'API ne sont pas défaites : avant une migration irréversible, ou si des données sont abîmées, restaurer la sauvegarde faite juste avant le déploiement.
- Claude n'approuve, ne rejette ni ne relance jamais un déploiement en production (skill `workflow-github`).

## Livraison de l'extension (`extension/.github/workflows/livraison.yml`)
Déclenché par un tag `vX.Y.Z`, que Claude pose sur `main` à la demande de l'utilisateur. Refuse un tag d'une autre forme, un tag dont le commit n'est pas posé directement sur `main` (`git rev-list --first-parent` : fusion d'une PR relue), ou dont la version n'est pas celle du manifeste. Deux jobs :
- « Construction » (`contents: read`) : contrôles, `npm run ci`, `npm test`, zip de production transmis comme artefact ; cache npm désactivé (`package-manager-cache: false`), le zip ne dépend que du lockfile installé à neuf ;
- « Release GitHub » (`contents: write`, seul jeton en écriture) : n'installe ni n'exécute rien du dépôt, récupère le zip et crée la release du tag (notes générées par GitHub).

Actions épinglées sur un commit. Un tag déjà livré fait échouer la création de la release : supprimer d'abord la release dans GitHub pour relivrer. L'envoi sur le store de Mozilla reste manuel, depuis le zip de la release ; sur Chrome et les autres navigateurs Chromium, l'utilisateur installe ce zip lui-même.

## Statuts des tickets posés par les workflows (API et front)
Les jobs « Déploiement recette » et « Déploiement production » finissent par une étape « Statuts des tickets » (`gh project`) :
- recette : le ticket de la PR fusionnée (lu dans le nom de sa branche) passe en `In QA`, s'il est en `In Review`. Une fusion qui ne vient pas d'une branche de ticket ne change rien. Une relance du job (retour arrière, déploiement échoué) ne change aucun statut : le commit redéployé n'est pas forcément la dernière version du ticket ;
- production : les tickets du dépôt dont le champ Release vaut la version livrée, et qui sont en `Ready to Deploy`, passent en `Done`. Chaque ticket technique a donc sa propre Release ; le ticket fonctionnel, dans le workspace, n'est jamais touché par ces étapes. Les tickets de l'API passent en `Done` à l'approbation de sa production, ceux du front à la sienne.

Le `GITHUB_TOKEN` ne peut pas écrire dans un projet d'utilisateur : l'étape utilise le secret d'environnement `PROJECT_TOKEN`, qui n'existe que dans `staging` et `production` (jamais donné à une PR), et trouve le projet par `--owner "@me"`. Un jeton d'un autre compte fait le plus souvent échouer l'étape, parfois avec un simple avertissement. Il expire : sa création et son renouvellement sont décrits dans le dépôt privé `exploitation/` ; le renouveler dans les deux environnements de l'API et du front.

L'étape ne fait jamais échouer le job (`continue-on-error`) : relancer un déploiement pour un statut serait pire que de le corriger à la main. Le run signale une étape en échec par une erreur, une étape sans ticket à changer par un avertissement, une relance par une notice. Se corrigent à la main (skill `workflow-github`) : ces cas, un ticket principal d'un ancien ticket en avance sur son sous-ticket, et le ticket dont le run « Publication » a été remplacé par la concurrence.

L'étape contient les identifiants du projet, du champ Status et de ses options, mais aussi les noms `In Review`, `Ready to Deploy` et `Release`, utilisés comme filtres : renommer ou recréer l'un d'eux impose de mettre l'étape à jour.

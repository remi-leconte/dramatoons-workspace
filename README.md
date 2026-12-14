# Dramatoons : espace de travail

[Dramatoons](https://dramatoons.ovh) est un site de suivi de lecture de webtoons (bandes dessinées en ligne) : chaque lecteur tient sa bibliothèque, note les webtoons et retrouve le dernier chapitre lu.

> **Dramatoons n'héberge aucun webtoon.** Il conserve la fiche de chaque webtoon (titres, statut, couverture) et la progression de chaque lecteur (dernier chapitre lu, note, état), jamais le contenu des webtoons : aucun chapitre, aucune planche, et aucun lien vers des plateformes de diffusion non autorisées. Les webtoons se lisent ailleurs, sur les plateformes choisies par le lecteur.

Ce dépôt ne contient pas de code applicatif. C'est l'espace de travail commun aux dépôts du projet. Il porte surtout la configuration de [Claude Code](https://claude.com/claude-code), avec qui le projet est développé à partir de la version 2.4.0 : les instructions, les règles métier et le workflow sont écrits une fois ici, et valent pour tous les dépôts. Ce dépôt se modifie lui aussi par ticket et pull request relue.

## Les dépôts

| Dépôt | Rôle | Technologies |
| --- | --- | --- |
| [dramatoons-api](https://github.com/remi-leconte/dramatoons-api) | API REST : webtoons, suivis de lecture, comptes et rôles | PHP, Symfony, API Platform, MariaDB, Redis |
| [dramatoons-front](https://github.com/remi-leconte/dramatoons-front) | Site web | Vue 3, TypeScript, Vite |
| [dramatoons-browser-extension](https://github.com/remi-leconte/dramatoons-browser-extension) | Extension pour Firefox et les navigateurs Chromium (en cours de création) | JavaScript |
| [skeleton-reverse-proxy](https://github.com/remi-leconte/skeleton-reverse-proxy) | Modèle générique du proxy placé devant le site et l'API | nginx, certbot, Docker |

Tout tourne dans Docker, en développement comme en production.

## Contenu

| Fichier | Rôle |
| --- | --- |
| [`CLAUDE.md`](CLAUDE.md) | Instructions générales lues par Claude Code : composants, modèle de données, résumé des règles métier |
| [`.claude/skills/regles-metier/`](.claude/skills/regles-metier/) | Règles métier complètes : visibilité des webtoons, publication, suivis, rôles, extension |
| [`.claude/skills/workflow-github/`](.claude/skills/workflow-github/SKILL.md) | Workflow git et GitHub : branches, tickets, pull requests, recette, livraison, hotfix |
| [`.claude/agents/testeur.md`](.claude/agents/testeur.md) | Agent qui vérifie qu'un ticket est couvert par des tests et que ces tests passent |
| [`docs/architecture.md`](docs/architecture.md) | Dossier d'architecture technique : vue d'ensemble des parties du projet, de leurs échanges, des environnements, de la livraison et de la sécurité |
| [`docs/decisions/`](docs/decisions/) | Fiches de décision d'architecture : pourquoi chaque choix a été fait, et les options écartées |
| [`relecture/consignes.md`](relecture/consignes.md) | Consignes de la relecture IA des pull requests, lancée par GitHub Actions dans chaque dépôt du projet |
| [`.github/workflows/relecture.yml`](.github/workflows/relecture.yml) | Relecteur IA commun : relit les pull requests de ce dépôt, et celles des autres dépôts, qui l'appellent |
| [`clone-all.sh`](clone-all.sh) | Clone les autres dépôts au bon endroit |

Chaque dépôt de code a en plus son propre `CLAUDE.md`, pour ce qui ne concerne que lui.

## Exploitation

La documentation d'exploitation du serveur réel est tenue dans un dépôt privé, `dramatoons-exploitation`, versionné comme les autres :

- **dossier d'exploitation (DEX)** : inventaire du serveur, accès et organisation, déploiement, sauvegardes et restauration, proxy et certificats, commandes courantes, liste des secrets avec leur rangement ;
- **plan de reprise d'activité (PRA)** : objectifs de durée d'interruption et de perte de données, scénarios, reconstruction sur un serveur neuf ;
- **journal des interventions** sur le serveur, et points en attente ;
- **script de déploiement** installé sur le serveur.

Aucun secret n'y est écrit : mots de passe, clés et jetons sont rangés dans un gestionnaire de mots de passe, que la documentation cite par nom d'entrée. Le modèle générique du proxy, sans valeur réelle, est public : [skeleton-reverse-proxy](https://github.com/remi-leconte/skeleton-reverse-proxy).

## Comment le projet est développé

- **Un ticket par développement**, suivi dans un projet GitHub commun aux dépôts, et regroupé par version (`release/vX.Y.0`).
- **Le développeur décide, Claude Code exécute** : chaque ticket est discuté avant d'être codé. Le code et ses tests restent non commités jusqu'à la validation du développeur.
- **Deux contrôles par IA** : l'agent `testeur` vérifie, avant le commit, que les règles métier du ticket sont couvertes par des tests qui passent ; dans GitHub, la relecture IA relit chaque pull request, en priorité sur la sécurité et les règles métier : toute remarque bloquante la bloque, et les remarques mineures pendant 2 tours seulement.
- **Intégration et livraison continues** (GitHub Actions) : vérifications et tests sur chaque pull request, image Docker publiée et recette mise à jour à chaque fusion dans la release. À la fusion de la release dans `main`, l'image recettée est livrée telle quelle, et la mise en production attend l'approbation du développeur.

## Démarrer

```sh
git clone https://github.com/remi-leconte/dramatoons-workspace.git dramatoons
cd dramatoons
./clone-all.sh
```

Lancer ensuite Claude Code à la racine : il lit le `CLAUDE.md`, les skills et les agents, puis le `CLAUDE.md` du dépôt sur lequel il travaille, et ses règles `.claude/rules/` quand il lit un fichier qu'elles visent. Le démarrage de l'API et du front est décrit dans leurs dépôts respectifs.

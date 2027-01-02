# Dramatoons : espace de travail

[Dramatoons](https://dramatoons.ovh) est un site de suivi de lecture de webtoons (bandes dessinées en ligne) : chaque lecteur tient sa bibliothèque, note les webtoons et retrouve le dernier chapitre lu.

> **Dramatoons n'héberge aucun webtoon.** Il conserve la fiche de chaque webtoon (titres, statut, couverture) et la progression de chaque lecteur (dernier chapitre lu, note, état), jamais le contenu des webtoons : aucun chapitre, aucune planche, et aucun lien vers des plateformes de diffusion non autorisées. Les webtoons se lisent ailleurs, sur les plateformes choisies par le lecteur.

Ce dépôt ne contient pas de code applicatif. C'est l'espace de travail commun aux dépôts du projet. Il porte surtout la configuration de [Claude Code](https://claude.com/claude-code), avec qui le projet est développé : les instructions, les règles métier et le workflow sont écrits une fois ici, et valent pour tous les dépôts.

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
| [`CLAUDE.md`](CLAUDE.md) | Instructions générales lues par Claude Code : composants, règles générales, limites de réflexion, résumé des règles métier, modèle de données |
| [`.claude/skills/regles-metier/`](.claude/skills/regles-metier/) | Règles métier complètes : visibilité des webtoons, publication, suivis, rôles, extension, mesure de la fréquentation |
| [`.claude/skills/workflow-github/`](.claude/skills/workflow-github/SKILL.md) | Workflow git et GitHub : branches, tickets, pull requests, recette, livraison, hotfix |
| [`.claude/skills/ci-livraison/`](.claude/skills/ci-livraison/SKILL.md) | Workflows GitHub Actions des dépôts : vérifications, relecture IA, publication, livraison, retour arrière |
| [`.claude/agents/testeur.md`](.claude/agents/testeur.md) | Agent qui vérifie qu'un ticket est couvert par des tests et que ces tests passent |
| [`.claude/agents/relecteur.md`](.claude/agents/relecteur.md) | Agent qui relit le travail d'un ticket avec les consignes de la relecture IA, avant de le présenter au développeur |
| [`.claude/agents/relecteur-proposition.md`](.claude/agents/relecteur-proposition.md) | Agent qui relit la proposition d'un ticket avant tout développement |
| [`docs/architecture.md`](docs/architecture.md) | Dossier d'architecture technique : vue d'ensemble des parties du projet, de leurs échanges, des environnements, de la livraison et de la sécurité |
| [`docs/decisions/`](docs/decisions/) | Fiches de décision d'architecture : pourquoi chaque choix a été fait, et les options écartées |
| [`relecture/consignes.md`](relecture/consignes.md) | Consignes de la relecture IA des pull requests, lancée par GitHub Actions dans chaque dépôt du projet |
| [`.github/workflows/relecture.yml`](.github/workflows/relecture.yml) | Relecteur IA commun : relit les pull requests de ce dépôt, et celles des autres dépôts, qui l'appellent |
| [`clone-all.sh`](clone-all.sh) | Clone les autres dépôts au bon endroit |

Chaque dépôt de code a en plus son propre `CLAUDE.md`, pour ce qui ne concerne que lui.

## Exploitation

La documentation d'exploitation du serveur réel est tenue dans un dépôt privé, `dramatoons-exploitation`, versionné comme les autres :

- **dossier d'exploitation (DEX)** : inventaire du serveur, accès et organisation, déploiement, sauvegardes et restauration, proxy et certificats, commandes courantes, liste des secrets avec leur rangement, VPN de la recette, pare-feu, mises à jour du système, surveillance, journaux, suivi des erreurs, statistiques ;
- **plan de reprise d'activité (PRA)** : objectifs de durée d'interruption et de perte de données, scénarios, reconstruction sur un serveur neuf ;
- **journal des interventions** sur le serveur, et points en attente ;
- **script de déploiement**, **règles du pare-feu**, **réglages des mises à jour du système**, **script de surveillance**, **réglages des journaux** et **fichiers d'installation du suivi des erreurs et des statistiques**, posés sur le serveur.

Aucun secret n'y est écrit (où ils sont rangés : [dossier d'architecture](docs/architecture.md), « Secrets »).

## Comment le projet est développé

Le développeur décide, Claude Code exécute. Pour en savoir plus :
- [dossier d'architecture](docs/architecture.md), « Chaîne de livraison » : le chemin d'une modification, du ticket à la production ;
- skill [`workflow-github`](.claude/skills/workflow-github/SKILL.md) : le cycle d'un ticket, de sa discussion à sa fusion ;
- skill [`ci-livraison`](.claude/skills/ci-livraison/SKILL.md) : les vérifications, la relecture IA et les déploiements automatiques ;
- fiche [0002](docs/decisions/0002-relecture-ia-des-pr.md) : pourquoi chaque pull request est relue par une IA ;
- fiche [0038](docs/decisions/0038-limites-de-reflexion-et-definition-d-une-remarque.md) : pourquoi la proposition, le travail et les corrections de chaque ticket sont relus par des agents indépendants, avec une seule règle d'arrêt, et pourquoi des contrôles automatiques précèdent l'envoi en relecture IA.

## Démarrer

```sh
git clone https://github.com/remi-leconte/dramatoons-workspace.git dramatoons
cd dramatoons
./clone-all.sh
```

Lancer ensuite Claude Code à la racine : il lit le `CLAUDE.md`, les skills et les agents, puis le `CLAUDE.md` du dépôt sur lequel il travaille, et ses règles `.claude/rules/` quand il lit un fichier qu'elles visent. Le démarrage de l'API et du front est décrit dans leurs dépôts respectifs.

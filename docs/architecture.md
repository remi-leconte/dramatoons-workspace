# Dossier d'architecture technique

Ce dossier donne une vue d'ensemble de Dramatoons : les parties du projet, leurs échanges, les environnements, la chaîne de livraison et la sécurité. Il suit le modèle [arc42](https://arc42.org), dont il ne garde que les sections utiles ; ses schémas suivent les niveaux du modèle [C4](https://c4model.com) (contexte, conteneurs, déploiement).

Il résume et renvoie : le détail est dans les [fiches de décision](decisions/), les skills du workspace et la présentation de chaque dépôt. Comme les fiches de décision, il est public : il dit le principe de chaque protection, jamais son dispositif (ni adresse, ni port, ni durée, ni seuil, ni secret). Il ne change qu'avec l'architecture : un ticket qui la modifie le met à jour.

## 1. Objectifs

Dramatoons est un site de suivi de lecture de webtoons : chaque lecteur tient sa bibliothèque, note les webtoons et retrouve le dernier chapitre lu. Il n'héberge aucun webtoon, seulement leur fiche (titres, statut, couverture) et la progression des lecteurs. Une extension de navigateur surligne, sur les pages que le lecteur visite, les webtoons qu'il suit.

Ce qui compte, par ordre d'importance :
- **la confidentialité et les droits** : chaque lecteur ne voit que ce que les règles métier lui permettent (skill [`regles-metier`](../.claude/skills/regles-metier/)) ;
- **une production qui ne reçoit que ce qui a été essayé** en recette, à l'identique ;
- **la simplicité d'exploitation** : un seul serveur, tenu par un seul développeur.

## 2. Contraintes

- Un développeur, qui développe avec Claude Code : chaque ticket est discuté, codé sans commit, validé par le développeur, puis relu par une IA dans GitHub ([0002](decisions/0002-relecture-ia-des-pr.md)).
- Code public, documentation d'exploitation privée ([0006](decisions/0006-depots-et-workspace-commun.md)).
- Tout tourne dans Docker, en développement comme sur le serveur.
- Hébergement sur un seul serveur loué, qui porte la recette et la production.

## 3. Contexte

Qui utilise Dramatoons, et avec quels systèmes extérieurs il échange.

```mermaid
flowchart TB
    lecteur(["Lecteur<br/>suit ses webtoons"])
    modo(["Modérateur, administrateur<br/>publient, administrent"])
    dev(["Développeur<br/>développe, recette, livre"])

    dramatoons["Dramatoons<br/>site, API, extension"]

    plateformes["Plateformes de lecture<br/>sites où se lisent les webtoons"]
    emails["Service d'envoi des emails"]
    github["GitHub<br/>dépôts, tickets, intégration continue,<br/>registre d'images, relecture IA"]

    lecteur -->|"consulte, suit, note"| dramatoons
    modo -->|"publie, modère"| dramatoons
    lecteur -.->|"lit les webtoons"| plateformes
    dramatoons -.->|"l'extension surligne<br/>les pages visitées"| plateformes
    dramatoons -->|"vérification de l'email,<br/>mot de passe oublié"| emails
    dev -->|"tickets, code, validation"| github
    github -->|"livre le site et l'API"| dramatoons

    classDef personne fill:#08427b,color:#fff,stroke:#052e56
    classDef systeme fill:#1168bd,color:#fff,stroke:#0b4884
    classDef externe fill:#999,color:#fff,stroke:#6b6b6b
    class lecteur,modo,dev personne
    class dramatoons systeme
    class plateformes,emails,github externe
```

Légende : bleu foncé, les personnes ; bleu, Dramatoons ; gris, les systèmes extérieurs ; en pointillé, ce qui ne passe par aucun serveur de Dramatoons.

L'extension ne transmet rien des pages visitées : elle reçoit la liste des webtoons suivis et fait la comparaison dans le navigateur (skill `regles-metier`, `extension.md`).

## 4. Conteneurs

Les parties qui tournent, et leurs échanges. Chaque dépôt décrit la sienne dans sa présentation ([README du workspace](../README.md), « Les dépôts »).

```mermaid
flowchart TB
    subgraph navigateur["Navigateur du lecteur"]
        page["Site<br/>Vue, TypeScript"]
        ext["Extension<br/>Firefox et Chromium"]
    end

    proxy["Proxy<br/>nginx, HTTPS, certificats"]

    subgraph frontc["Front"]
        frontnginx["nginx<br/>sert le site"]
    end

    subgraph apic["API"]
        apinginx["nginx<br/>serveur web"]
        php["php-fpm<br/>Symfony, API Platform"]
        worker["worker<br/>tâches planifiées"]
        mariadb[("MariaDB<br/>comptes, webtoons, suivis")]
        redis[("Redis<br/>sessions, cache,<br/>limites")]
        couv[("Couvertures<br/>volume de fichiers")]
    end

    emails["Service d'envoi des emails"]

    page -->|"HTTPS : pages, appels<br/>avec le cookie de session"| proxy
    ext -->|"HTTPS : appels, jetons"| proxy
    proxy --> frontnginx
    proxy -->|"ajoute l'adresse du visiteur"| apinginx
    apinginx -->|"couvertures"| couv
    apinginx --> php
    php --> mariadb
    php --> redis
    php -->|"enregistre"| couv
    php --> emails
    worker --> mariadb
    worker --> redis

    classDef conteneur fill:#438dd5,color:#fff,stroke:#2e6295
    classDef donnees fill:#2e6295,color:#fff,stroke:#1d4060
    classDef externe fill:#999,color:#fff,stroke:#6b6b6b
    class page,ext,proxy,frontnginx,apinginx,php,worker conteneur
    class mariadb,redis,couv donnees
    class emails externe
```

Légende : bleu clair, ce qui exécute du code ; bleu foncé, ce qui garde des données ; gris, les systèmes extérieurs.

| Partie | Rôle | Dépôt |
| --- | --- | --- |
| Site | Application d'une seule page : catalogue, fiche d'un webtoon, bibliothèque, compte, administration. Il lit l'adresse de l'API au démarrage, pour que la même image serve la recette et la production. | [dramatoons-front](https://github.com/remi-leconte/dramatoons-front) |
| Extension | Surligne les webtoons suivis dans les pages visitées ; seul son arrière-plan appelle l'API. | [dramatoons-browser-extension](https://github.com/remi-leconte/dramatoons-browser-extension) |
| API | API REST : webtoons, suivis, comptes et rôles. Elle contrôle les droits et la visibilité de chaque opération ; le site ne peut que restreindre davantage ce qu'il affiche. | [dramatoons-api](https://github.com/remi-leconte/dramatoons-api) |
| worker | Même image que l'API, exécute les tâches planifiées (nettoyage des sessions expirées de l'extension). | dramatoons-api |
| MariaDB | Données de référence : comptes, webtoons et leurs titres, suivis, sessions de l'extension et marques de coupure des sessions. | dramatoons-api |
| Redis | Sessions du site, cache des listes de webtoons, compteurs de tentatives de connexion, état des tâches planifiées : tout ce qui peut se perdre sans perte de données. | dramatoons-api |
| Couvertures | Images de couverture envoyées depuis le site, servies directement par le serveur web de l'API. | dramatoons-api |
| Proxy | Seule entrée depuis Internet : HTTPS, aiguillage vers le site ou l'API, adresse du visiteur transmise à l'API, recette réservée aux appareils autorisés. | [skeleton-reverse-proxy](https://github.com/remi-leconte/skeleton-reverse-proxy) (modèle public) |

Le site et l'API sont sur le même site (le domaine `dramatoons.ovh` et ses sous-domaines), condition pour que le navigateur envoie le cookie de session ([0003](decisions/0003-sessions-du-site-et-de-l-extension.md)).

## 5. Déploiement et environnements

```mermaid
flowchart TB
    internet(["Lecteurs<br/>Internet"])
    autorises(["Appareils autorisés<br/>développeur, testeurs"])
    ghcr["Registre d'images<br/>GitHub"]
    actions["Intégration continue<br/>GitHub Actions"]

    subgraph serveur["Serveur loué"]
        vpn["VPN de la recette"]
        proxy["Proxy"]
        subgraph prod["Production"]
            frontp["Front"]
            apip["API, worker,<br/>MariaDB, Redis, couvertures"]
        end
        subgraph recette["Recette"]
            fronts["Front"]
            apis["API, worker,<br/>MariaDB, Redis, couvertures"]
        end
        script["Script de déploiement"]
    end

    internet -->|"HTTPS"| proxy
    autorises -->|"tunnel"| vpn --> proxy
    proxy --> frontp & apip
    proxy -->|"seulement par le tunnel"| fronts & apis
    actions -->|"publie les images"| ghcr
    actions -->|"lance"| script
    script -->|"récupère l'image"| ghcr
    script -->|"redémarre"| prod & recette

    classDef noeud fill:#438dd5,color:#fff,stroke:#2e6295
    classDef externe fill:#999,color:#fff,stroke:#6b6b6b
    classDef personne fill:#08427b,color:#fff,stroke:#052e56
    class vpn,proxy,frontp,apip,fronts,apis,script noeud
    class ghcr,actions externe
    class internet,autorises personne
```

Légende : bleu foncé, les personnes ; bleu clair, ce qui tourne sur le serveur ; gris, les services de GitHub.

| | Développement | Recette | Production |
| --- | --- | --- | --- |
| Où | poste du développeur | serveur | serveur |
| Images | construites sur le poste, code monté | publiées par l'intégration continue | l'image recettée, réétiquetée |
| Accès | le poste seulement | appareils autorisés par le VPN ([0005](decisions/0005-recette-reservee-aux-appareils-autorises.md)) | tout Internet |
| Données | données de test, recréées à la demande | données de test | données réelles |
| Version | la branche en cours | la dernière fusion de la release en recette : la release en cours, ou celle d'un hotfix pendant sa recette ([0001](decisions/0001-livraison-par-version.md)) | la dernière version livrée |

La recette et la production ont chacune leurs conteneurs, leur base, leur cache et leurs couvertures : rien n'est partagé entre elles, sauf le proxy. Le serveur ne contient pas le code : il ne garde que les réglages et les fichiers nécessaires au lancement des images. Son organisation réelle (comptes, dossiers, réglages) est décrite dans la documentation d'exploitation, privée.

## 6. Chaîne de livraison

Une modification arrive en production en passant par une version ([0001](decisions/0001-livraison-par-version.md)) :

```mermaid
flowchart LR
    ticket["Ticket<br/>discuté, validé"] --> pr["Pull request<br/>vers la release"]
    pr --> checks{"Vérifications, tests,<br/>image, relecture IA"}
    checks -->|"rouge"| pr
    checks -->|"vert"| fusion["Fusion dans<br/>la release"]
    fusion --> imagerel["Image publiée"] --> recette["Recette<br/>déployée"]
    recette --> validation{"Recette<br/>réussie ?"}
    validation -->|"non"| ticket
    validation -->|"oui"| main["Fusion de la<br/>release dans main"]
    main --> version["Image recettée<br/>étiquetée vX.Y.Z"]
    version --> approbation{"Approbation<br/>du développeur"}
    approbation --> prod["Production<br/>déployée"]
```

- **Pull request** : chaque dépôt touché par un ticket a la sienne, et la relecture IA relit toutes les pull requests liées du ticket ensemble ([0002](decisions/0002-relecture-ia-des-pr.md)). Dans l'API et le front, les vérifications, les tests et la construction de l'image doivent aussi passer ; dans l'extension, les vérifications et les tests. Dans les dépôts publics, les règles de protection des branches empêchent de fusionner sans ces contrôles.
- **Recette** : chaque fusion dans la release publie une image dans le registre de GitHub et la déploie en recette.
- **Production** : la fusion de la release dans `main` étiquette l'image déjà recettée, sans la reconstruire, puis attend l'approbation du développeur. L'API est approuvée avant le front, et sa base est sauvegardée juste avant son déploiement.
- **Retour arrière** : on redéploie une image déjà publiée, celle d'une fusion précédente en recette ou de la version précédente en production. En production, une base abîmée se restaure depuis la sauvegarde faite avant le déploiement de l'API ; la base de recette n'est pas sauvegardée automatiquement : elle l'est à la main avant la fusion de toute migration irréversible, et un retour arrière qui annule cette migration restaure cette sauvegarde (skill `ci-livraison`, `retour-arriere.md`).
- **Extension, workspace, exploitation et modèle du proxy** : pas de recette automatique : la recette se fait sur `main`. L'extension est construite par l'intégration continue, puis envoyée à la main sur le store de Mozilla ; sur les navigateurs Chromium, le lecteur installe lui-même le fichier publié.

Détail des workflows, des droits et du retour arrière : skill [`ci-livraison`](../.claude/skills/ci-livraison/SKILL.md). Cycle d'un ticket : skill [`workflow-github`](../.claude/skills/workflow-github/SKILL.md).

## 7. Concepts transverses

### Comptes et rôles
Trois rôles hiérarchiques : lecteur, modérateur, administrateur. Un compte désactivé ne peut plus se connecter ; l'email se vérifie par un lien envoyé au lecteur. Un webtoon créé par un lecteur n'est pas publié : seuls les modérateurs et les administrateurs publient ou dépublient un webtoon. Un webtoon non publié n'est visible que de son créateur, de ceux qui le suivaient avant sa dépublication, et des modérateurs et administrateurs dans l'administration ; un visiteur non connecté ne voit aucun webtoon. Règles complètes : skill [`regles-metier`](../.claude/skills/regles-metier/).

L'API contrôle les droits de chaque opération : le site et l'extension n'affichent que ce qu'elle leur renvoie, et le site ne peut que restreindre davantage (hors de l'administration, un modérateur y agit comme un lecteur, sauf pour publier).

### Sessions
Deux façons de se connecter, une par client ([0003](decisions/0003-sessions-du-site-et-de-l-extension.md)) :
- **le site** : un cookie de session que les scripts de la page ne lisent pas, envoyé seulement au même site, et un contrôle de l'origine des requêtes qui modifient ;
- **l'extension** : un jeton d'accès de courte durée et une clé de renouvellement à usage unique, gardés dans le stockage propre à l'extension ; une clé réutilisée est le signe d'une copie et coupe la session.

Un nouveau mot de passe, une désactivation, un changement de login et la suppression du compte coupent toutes les sessions du compte, sur le site comme dans l'extension. Un changement de rôle ne coupe que les sessions du site ; dans l'extension, le nouveau rôle s'applique aussitôt, l'API le relisant à chaque requête ([0007](decisions/0007-coupure-des-sessions-d-un-compte.md)).

### Tentatives de connexion
Les échecs de connexion sont comptés sur un même compte depuis une même adresse, et depuis une même adresse tous comptes confondus, avec une limite commune au site et à l'extension ; le blocage se lève seul et aucun compte n'est verrouillé. L'adresse du visiteur est celle que transmet le proxy, seul intermédiaire de confiance ([0004](decisions/0004-limite-des-tentatives-de-connexion.md)).

### Échanges et chiffrement
Tout passe en HTTPS jusqu'au proxy ; l'API n'accepte les appels d'une page web que depuis le site. La base et le cache ne sont joignables que par l'API et son worker, sur un réseau interne à Docker. La recette n'est pas joignable depuis Internet ([0005](decisions/0005-recette-reservee-aux-appareils-autorises.md)).

### Secrets
Aucun secret n'est versionné, même dans la documentation privée : les réglages secrets du serveur sont sur le serveur ; les secrets du déploiement sont dans les environnements protégés de GitHub, réservés aux branches qui déploient ; le jeton de la relecture IA est un secret de dépôt, jamais utilisé pour une pull request extérieure. Chaque secret a au plus une copie de conservation : aucune s'il se régénère, sinon dans un gestionnaire de mots de passe. Les journaux de l'intégration continue, publics, n'en affichent aucun.

### Données
MariaDB garde les données de référence ; Redis ne garde que ce qui peut se perdre (une session perdue est recréée par le cookie « se souvenir de moi », un compteur perdu redonne quelques essais). Le schéma de la base évolue par migrations, appliquées au démarrage de l'API en recette et en production.

### Sauvegardes et reprise
La base de production est sauvegardée automatiquement avant chaque mise en production de l'API. Ce qui est sauvegardé, où, et la reconstruction sur un serveur neuf sont décrits dans la documentation d'exploitation privée (dossier d'exploitation et plan de reprise d'activité), présentée dans le [README du workspace](../README.md), « Exploitation ».

### Journaux
Chaque conteneur écrit ses journaux dans ceux de Docker ; l'API écrit en plus les événements de sécurité (copie de session repérée), sans adresse IP.

## 8. Choix d'architecture

Chaque choix est décrit, avec ses options écartées, dans sa fiche de décision ; la liste à jour est dans l'[index des fiches](decisions/README.md). Ce dossier cite chaque fiche là où il en parle.

## 9. Risques et limites

- **Un seul serveur** : la recette et la production partagent la même machine et le même proxy ; une panne du serveur arrête les deux, et la reprise suit le plan de reprise d'activité.
- **Un seul développeur** : la relecture humaine des changements est faite avant le commit, puis complétée par la relecture IA ; la documentation (skills, fiches, ce dossier) doit rester à jour pour qu'un autre puisse reprendre le projet.
- **Cache évincé sous pression mémoire** : les sessions, compteurs et l'état des tâches planifiées peuvent se perdre ; aucune donnée de référence n'y est gardée ([0004](decisions/0004-limite-des-tentatives-de-connexion.md), [0007](decisions/0007-coupure-des-sessions-d-un-compte.md)).
- **Dépendance à GitHub** : tickets, intégration continue, registre d'images et relecture IA y sont ; sans GitHub, plus de livraison automatique, mais le site continue de tourner.
- **Relecture IA** : chaque tour consomme un quota ; les petits tickets coûtent moins cher ([0002](decisions/0002-relecture-ia-des-pr.md)).

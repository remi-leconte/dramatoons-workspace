# Dossier d'architecture technique

Ce dossier donne une vue d'ensemble de Dramatoons : les parties du projet, leurs échanges, les environnements, la chaîne de livraison et la sécurité. Il suit le modèle [arc42](https://arc42.org), dont il ne garde que les sections utiles ; ses schémas suivent les niveaux du modèle [C4](https://c4model.com) (contexte, conteneurs, déploiement).

Il donne l'ensemble et renvoie au reste : le détail est dans les [fiches de décision](decisions/), les skills du workspace et la présentation de chaque dépôt. Il est public, avec les mêmes limites que les fiches de décision (ce qu'on n'y écrit pas : [leur présentation](decisions/README.md), « Règles »). Il ne change qu'avec l'architecture : un ticket qui la modifie le met à jour.

## 1. Objectifs

Ce que fait Dramatoons, et ce qu'il n'héberge pas : [README du workspace](../README.md). Ce que fait l'extension : ligne « Extension » du tableau de la section 4.

Ce qui compte, par ordre d'importance :
- **la confidentialité et les droits** : chaque lecteur ne voit que ce que les règles métier lui permettent (skill [`regles-metier`](../.claude/skills/regles-metier/)) ;
- **une production qui ne reçoit que ce qui a été essayé** en recette, à l'identique ;
- **la simplicité d'exploitation** : un seul serveur, tenu par un seul développeur.

## 2. Contraintes

- Un développeur, qui développe avec Claude Code (cycle d'un ticket : skill [`workflow-github`](../.claude/skills/workflow-github/SKILL.md)).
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
    fuites["Have I Been Pwned<br/>mots de passe fuités"]
    surveillance["UptimeRobot, Healthchecks.io<br/>surveillance"]

    lecteur -->|"consulte, suit, note"| dramatoons
    modo -->|"publie, modère"| dramatoons
    lecteur -.->|"lit les webtoons"| plateformes
    dramatoons -.->|"l'extension surligne<br/>les pages visitées"| plateformes
    dramatoons -->|"vérification de l'email,<br/>mot de passe oublié,<br/>avis de changement<br/>et de retrait d'adresse,<br/>email de tentative,<br/>alertes de mot de passe<br/>et de login,<br/>avis du serveur<br/>et alertes d'erreur<br/>à l'administrateur,<br/>signal quotidien<br/>à la surveillance"| emails
    dramatoons -->|"début de l'empreinte d'un mot de passe<br/>choisi ou tapé à la connexion"| fuites
    surveillance -->|"ouvre le site et l'adresse<br/>de santé de l'API"| dramatoons
    dramatoons -->|"signaux du serveur"| surveillance
    surveillance -.->|"alerte de panne"| modo
    lecteur -.->|"répond à un email du site<br/>(boîte de l'administrateur)"| modo
    dev -->|"tickets, code, validation"| github
    github -->|"livre le site et l'API"| dramatoons

    classDef personne fill:#08427b,color:#fff,stroke:#052e56
    classDef systeme fill:#1168bd,color:#fff,stroke:#0b4884
    classDef externe fill:#999,color:#fff,stroke:#6b6b6b
    class lecteur,modo,dev personne
    class dramatoons systeme
    class plateformes,emails,github,fuites,surveillance externe
```

Légende : bleu foncé, les personnes ; bleu, Dramatoons ; gris, les systèmes extérieurs ; en pointillé, ce qui ne passe par aucun serveur de Dramatoons.

Ce que l'extension lit dans les pages et ce qu'elle envoie : skill `regles-metier`, [`extension.md`](../.claude/skills/regles-metier/extension.md).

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
        worker["worker<br/>emails"]
        scheduler["scheduler<br/>tâches planifiées"]
        mariadb[("MariaDB<br/>comptes, webtoons, suivis,<br/>emails à envoyer")]
        redis[("Redis<br/>sessions, cache,<br/>limites")]
        couv[("Couvertures<br/>volume de fichiers")]
    end

    subgraph erreursc["Suivi des erreurs"]
        glitchtip["GlitchTip<br/>réception, interface, alertes"]
        erreursbase[("PostgreSQL<br/>erreurs reçues")]
    end

    subgraph statistiquesc["Statistiques"]
        goatcounter["GoatCounter<br/>réception, interface"]
        statistiquesbase[("SQLite<br/>statistiques")]
    end

    emails["Service d'envoi des emails"]
    fuites["Have I Been Pwned"]
    surveillance["Surveillance extérieure"]

    page -->|"HTTPS : pages, appels<br/>avec le cookie de session"| proxy
    ext -->|"HTTPS : appels, jetons"| proxy
    surveillance -->|"HTTPS : site,<br/>adresse de santé"| proxy
    proxy --> frontnginx
    proxy -->|"ajoute l'adresse du visiteur"| apinginx
    apinginx -->|"couvertures"| couv
    apinginx --> php
    php --> mariadb
    php --> redis
    php -->|"enregistre"| couv
    php -->|"début de l'empreinte d'un mot de passe<br/>choisi ou tapé à la connexion"| fuites
    worker --> mariadb
    worker --> redis
    worker --> emails
    scheduler --> mariadb
    scheduler --> redis
    page -->|"erreurs imprévues"| proxy
    php & worker & scheduler -->|"erreurs imprévues"| proxy
    proxy -->|"erreurs, interface"| glitchtip
    glitchtip --> erreursbase
    glitchtip -->|"alertes"| emails
    page -->|"visites, pages,<br/>webtoons ouverts"| proxy
    proxy -->|"visites et contenus séparés,<br/>adresse raccourcie ; interface"| goatcounter
    goatcounter --> statistiquesbase

    classDef conteneur fill:#438dd5,color:#fff,stroke:#2e6295
    classDef donnees fill:#2e6295,color:#fff,stroke:#1d4060
    classDef externe fill:#999,color:#fff,stroke:#6b6b6b
    class page,ext,proxy,frontnginx,apinginx,php,worker,scheduler,glitchtip,goatcounter conteneur
    class mariadb,redis,couv,erreursbase,statistiquesbase donnees
    class emails,fuites,surveillance externe
```

Légende : bleu clair, ce qui exécute du code ; bleu foncé, ce qui garde des données ; gris, les systèmes extérieurs.

| Partie | Rôle | Dépôt |
| --- | --- | --- |
| Site | Application d'une seule page : catalogue, fiche d'un webtoon, bibliothèque, compte, administration. Il lit au démarrage ses réglages propres à l'environnement, comme l'adresse de l'API, pour que la même image serve la recette et la production. | [dramatoons-front](https://github.com/remi-leconte/dramatoons-front) |
| Extension | Surligne les webtoons suivis dans les pages visitées ; seul son arrière-plan appelle l'API. | [dramatoons-browser-extension](https://github.com/remi-leconte/dramatoons-browser-extension) |
| API | API REST : webtoons, suivis, comptes et rôles. Elle contrôle les droits et la visibilité de chaque opération ; le site ne peut que restreindre davantage ce qu'il affiche. Une adresse publique dit à la surveillance si la base et le cache répondent, sans détail. | [dramatoons-api](https://github.com/remi-leconte/dramatoons-api) |
| worker | Même image que l'API. Envoie les emails que l'API a mis en file (ceux du serveur et du suivi des erreurs ne passent pas par lui : section 7, « Emails »), les liens de validation et de mot de passe oublié avant les autres, avec de nouveaux essais pendant une panne du service d'envoi. | dramatoons-api |
| scheduler | Même image que l'API. Exécute les tâches planifiées (nettoyage des sessions expirées de l'extension), à part du worker : des emails retenus par le plafond d'envoi ne les retardent pas. | dramatoons-api |
| MariaDB | Données de référence : comptes, webtoons et leurs titres, suivis, sessions de l'extension et marques de coupure des sessions. Files des emails à envoyer (liens d'abord, puis les autres), et emails gardés de côté après l'échec de tous leurs essais. | dramatoons-api |
| Redis | Sessions du site, cache des listes de webtoons, compteurs de tentatives de connexion, des emails de tentative et des limites des emails (liens de validation par adresse et pour tout le site, mot de passe oublié et emails de tentative pour tout le site, changements du compte, inscriptions, plafond d'envoi), clés de l'extension déjà utilisées, état des tâches planifiées. | dramatoons-api |
| Couvertures | Images de couverture envoyées depuis le site, servies directement par le serveur web de l'API. | dramatoons-api |
| Suivi des erreurs | GlitchTip et sa base : reçoit les erreurs imprévues du site et de l'API, et les copies de session repérées, en recette comme en production, les regroupe et prévient l'administrateur. | documentation d'exploitation, privée |
| Statistiques | GoatCounter et sa base : compte les visites du site, les pages et les webtoons ouverts, en recette comme en production, garde ces nombres et quelques données techniques ([0040](decisions/0040-mesure-de-la-frequentation.md)), et les présente à l'administrateur. | documentation d'exploitation, privée |
| Proxy | Seule entrée depuis Internet : HTTPS, imposé au navigateur, aiguillage vers le site, l'API, le suivi des erreurs ou les statistiques, adresse du visiteur transmise à l'API, pas à la réception des erreurs, et raccourcie pour les statistiques, recette, interface du suivi des erreurs et pages des statistiques réservées aux appareils autorisés. | [skeleton-reverse-proxy](https://github.com/remi-leconte/skeleton-reverse-proxy) (modèle public) |

Pourquoi le site et l'API partagent un même domaine : [0003](decisions/0003-sessions-du-site-et-de-l-extension.md). Pourquoi les emails partent en arrière-plan, par le worker : [0016](decisions/0016-envoi-des-emails-en-arriere-plan.md).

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
            apip["API, workers,<br/>MariaDB, Redis, couvertures"]
        end
        subgraph recette["Recette"]
            fronts["Front"]
            apis["API, workers,<br/>MariaDB, Redis, couvertures"]
        end
        erreurs["Suivi des erreurs"]
        statistiques["Statistiques"]
        script["Script de déploiement"]
        controles["Script de surveillance<br/>(contrôle aussi<br/>le serveur lui-même)"]
    end

    surveillance["Surveillance extérieure"]

    internet -->|"HTTPS"| proxy
    autorises -->|"tunnel"| vpn --> proxy
    proxy --> frontp & apip
    proxy -->|"seulement par le tunnel"| fronts & apis
    proxy -->|"réception publique,<br/>interface par le tunnel"| erreurs & statistiques
    actions -->|"publie les images"| ghcr
    actions -->|"lance"| script
    script -->|"récupère l'image"| ghcr
    script -->|"redémarre"| prod & recette
    surveillance -->|"ouvre le site<br/>et l'adresse de santé"| proxy
    controles -->|"signaux"| surveillance
    controles -->|"contrôle"| prod & erreurs & statistiques
    controles -->|"contrôle<br/>les certificats"| proxy

    classDef noeud fill:#438dd5,color:#fff,stroke:#2e6295
    classDef externe fill:#999,color:#fff,stroke:#6b6b6b
    classDef personne fill:#08427b,color:#fff,stroke:#052e56
    class vpn,proxy,frontp,apip,fronts,apis,erreurs,statistiques,script,controles noeud
    class ghcr,actions,surveillance externe
    class internet,autorises personne
```

Légende : bleu foncé, les personnes ; bleu clair, ce qui tourne sur le serveur ; gris, les services extérieurs.

| | Développement | Recette | Production |
| --- | --- | --- | --- |
| Où | poste du développeur | serveur | serveur |
| Images | construites sur le poste, code monté | publiées par l'intégration continue, déployées par leur empreinte | l'image recettée, par l'empreinte que le serveur a notée en recette ([0023](decisions/0023-production-par-l-empreinte-recettee.md)) |
| Accès | le poste seulement | appareils autorisés par le VPN ([0005](decisions/0005-recette-reservee-aux-appareils-autorises.md)) | tout Internet |
| Données | données de test, recréées à la demande | données de test | données réelles |
| Version | la branche en cours | la dernière fusion de la release en recette (laquelle : [0001](decisions/0001-livraison-par-version.md), « Conséquences ») | la dernière version livrée |

La recette et la production ont chacune leurs conteneurs, leur base, leur cache et leurs couvertures. Ce qui appartient au serveur lui-même leur est commun, par exemple le proxy, le suivi des erreurs, et les images des conteneurs avec leur nettoyage. Pour que ce nettoyage ne gêne pas un autre déploiement, le serveur n'en fait qu'un à la fois, quels que soient la partie du site et l'environnement : les autres attendent ([0033](decisions/0033-un-deploiement-a-la-fois.md)). Le serveur ne contient pas le code : il ne garde que les réglages et les fichiers nécessaires au lancement des images. Son organisation réelle (comptes, dossiers, réglages) est décrite dans la documentation d'exploitation, privée.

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

Ce schéma vaut pour l'API et le front. Pour en savoir plus :
- skill [`ci-livraison`](../.claude/skills/ci-livraison/SKILL.md) : contrôles de chaque dépôt, publication, approbation, sauvegarde avant la production ;
- skill `ci-livraison`, [`retour-arriere.md`](../.claude/skills/ci-livraison/retour-arriere.md) : revenir à la version précédente ;
- skill [`workflow-github`](../.claude/skills/workflow-github/SKILL.md) : cycle d'un ticket et protection des branches ; chemin du [workspace, de l'exploitation et du modèle du proxy](../.claude/skills/workflow-github/depots-main.md), dépôts sans branche `release/*` ;
- skill `ci-livraison`, [`extension.md`](../.claude/skills/ci-livraison/extension.md) : livraison de l'extension, elle aussi sans branche `release/*`, et son installation sur chaque navigateur ;
- fiche [0002](decisions/0002-relecture-ia-des-pr.md) : pourquoi une relecture IA, et ses limites ;
- fiche [0038](decisions/0038-limites-de-reflexion-et-definition-d-une-remarque.md) : relecture par des agents indépendants de la proposition, du travail et des corrections de chaque ticket, et contrôles automatiques, avant l'envoi en relecture IA ;
- fiche [0019](decisions/0019-surveillance-des-failles-hors-des-pr.md) : surveillance des failles des composants, hors des contrôles des tickets et sans rien bloquer ;
- fiche [0022](decisions/0022-actions-epinglees-sur-un-commit.md) : actions des workflows épinglées sur un commit, avec le réglage de GitHub qui l'exige ;
- fiche [0023](decisions/0023-production-par-l-empreinte-recettee.md) : images déployées par leur empreinte, la production ne reprenant que celle notée par le serveur en recette ;
- fiche [0033](decisions/0033-un-deploiement-a-la-fois.md) : un seul déploiement à la fois sur le serveur, et ce que cela change à l'ordre de l'API et du front en production.

## 7. Concepts transverses

### Comptes, rôles et droits
Qui peut voir et faire quoi : skill [`regles-metier`](../.claude/skills/regles-metier/). Où ces droits sont contrôlés : ligne « API » du tableau de la section 4. Pourquoi l'email validé est un droit à part et non un rôle : [0013](decisions/0013-email-valide-droit-a-part.md). Pourquoi l'email est facultatif, et unique en base quand il est donné : [0014](decisions/0014-email-facultatif.md). Pourquoi une adresse saisie reste en attente jusqu'à sa validation : [0015](decisions/0015-adresse-email-en-attente.md).

### Sessions
- Comment le site et l'extension gardent une session, et les protections de chacun : [0003](decisions/0003-sessions-du-site-et-de-l-extension.md).
- Comment la déconnexion de l'extension ferme sa session sur l'API : [0026](decisions/0026-deconnexion-de-l-extension.md).
- Ce qui coupe les sessions d'un compte, et la mise à jour de la protection des mots de passe à la connexion : [0012](decisions/0012-coupure-des-sessions-et-mise-a-jour-de-la-protection.md).

### Tentatives de connexion
Ce qui est limité (par adresse et par compte), et comment l'adresse du visiteur est connue : [0017](decisions/0017-limite-des-tentatives-de-connexion-par-compte.md). Les mêmes compteurs reçoivent les mots de passe actuels vérifiés par le profil : [0011](decisions/0011-mot-de-passe-actuel-avant-un-changement-sensible-login-compris.md), et par le changement imposé d'un mot de passe fuité, sans session : [0018](decisions/0018-regles-des-mots-de-passe-et-changement-impose.md).

### Mots de passe
Règles d'un nouveau mot de passe, vérification des fuites, ce qui se passe quand le service ne répond pas, et changement imposé d'un mot de passe fuité repéré à la connexion : [0018](decisions/0018-regles-des-mots-de-passe-et-changement-impose.md). Mot de passe actuel demandé avant de changer de mot de passe, d'email ou de login, ou de supprimer son compte : [0011](decisions/0011-mot-de-passe-actuel-avant-un-changement-sensible-login-compris.md).

### Échanges et chiffrement
Tout passe en HTTPS jusqu'au proxy ; l'API n'accepte les appels d'une page web que depuis le site. La base et le cache ne sont joignables que par l'API et ses workers, sur un réseau interne à Docker. Accès à la recette : [0005](decisions/0005-recette-reservee-aux-appareils-autorises.md). Le serveur refuse par défaut toute connexion entrante, pour qu'un port ou un service ouvert par erreur reste injoignable : [0028](decisions/0028-pare-feu-sur-le-serveur.md). Les mises à jour de son système (correctifs de sécurité et versions intermédiaires) s'installent seules, avec un redémarrage quand elles le demandent, et l'administrateur en est averti par email, comme d'un pare-feu inactif après un démarrage : [0029](decisions/0029-mises-a-jour-du-serveur.md). Le proxy impose HTTPS au navigateur, et le site lui dit ce que ses pages ont le droit de charger et qu'aucun autre site ne peut les afficher dans un cadre : [0025](decisions/0025-https-impose-et-politique-de-contenu.md).

### Emails
Les emails partent en arrière-plan, par une file gardée dans la base : [0016](decisions/0016-envoi-des-emails-en-arriere-plan.md). Le worker plafonne leur nombre sur 24 heures, sous le quota du service d'envoi, et des limites par adresse email, par adresse internet et pour tout le site freinent un envoi massif : [0020](decisions/0020-limites-contre-l-envoi-massif-d-emails.md). Les liens passent par une file que le worker lit en premier, et les changements du compte sont limités plutôt que leurs alertes : [0036](decisions/0036-changement-impose-dans-la-limite-des-changements.md), détail dans le skill `regles-metier` (limites des emails). Les emails écrivent le code secret d'un lien après un « # », jamais envoyé avec l'adresse de la page ; le site lit encore l'ancienne forme, où il suit un « ? » : [0032](decisions/0032-code-des-liens-apres-le-diese.md). Les emails partent de l'adresse de contact du domaine, qui reçoit aussi les réponses des lecteurs : une réponse arrive dans la boîte de l'administrateur, sans passer par les serveurs de Dramatoons. Le serveur lui-même envoie aussi quelques emails, à l'administrateur et, pour prouver qu'ils arrivent, à la surveillance ([0030](decisions/0030-surveillance-depuis-l-exterieur.md)), par le même service d'envoi mais hors de la file et du plafond de l'API : [0029](decisions/0029-mises-a-jour-du-serveur.md). Les alertes du suivi des erreurs partent de la même façon : [0035](decisions/0035-suivi-des-erreurs-installe-par-le-projet.md). Le login, recopié dans les emails, ne peut contenir ni phrase ni adresse de site, pour qu'un robot ne fasse pas porter un message trompeur par un email du site : skill `regles-metier` (nom d'utilisateur). Limite acceptée : pendant une panne de l'envoi, un email en attente garde dans la base, et dans une sauvegarde faite à ce moment, un lien encore valable (mot de passe oublié ou validation de l'adresse), jusqu'à son expiration.

### Secrets
Aucun secret n'est versionné, même dans la documentation privée : les réglages secrets du serveur sont sur le serveur ; les secrets du déploiement sont dans les environnements protégés de GitHub, réservés aux branches qui déploient ; le jeton de la relecture IA est un secret de dépôt, jamais utilisé pour une pull request extérieure. Chaque secret a au plus une copie de conservation : aucune s'il se régénère, sinon dans un gestionnaire de mots de passe. Les journaux de l'intégration continue, publics, n'en affichent aucun.

### Données
MariaDB garde les données de référence ; Redis ne garde que ce qui peut se perdre (une session perdue est recréée par le cookie « se souvenir de moi », une clé d'extension déjà utilisée et oubliée fait manquer le repérage d'une copie, un compteur perdu redonne quelques essais de connexion, un email de tentative avant la fin des 20 minutes, ou quelques liens de validation, inscriptions ou emails au-delà du plafond d'envoi : [0020](decisions/0020-limites-contre-l-envoi-massif-d-emails.md) ; ou quelques liens de mot de passe oublié, emails de tentative ou changements du compte de plus : [0036](decisions/0036-changement-impose-dans-la-limite-des-changements.md)). Le schéma de la base évolue par migrations, appliquées au démarrage de l'API en recette et en production. La version précédente doit toujours fonctionner sur la base de la nouvelle : [0008](decisions/0008-retour-a-la-version-precedente.md).

### Sauvegardes et reprise
Ce qui est sauvegardé, où, et la reconstruction sur un serveur neuf sont décrits dans la documentation d'exploitation privée (dossier d'exploitation et plan de reprise d'activité), présentée dans le [README du workspace](../README.md), « Exploitation ».

### Surveillance
Deux services extérieurs préviennent l'administrateur par email : l'un ouvre le site et l'adresse de santé de l'API, l'autre attend des signaux du serveur et alerte s'ils manquent ou annoncent un problème. La recette n'est surveillée que pour son certificat. Ils ne reçoivent aucune donnée de lecteur, et leurs alertes ne passent pas par le service d'envoi du projet : [0030](decisions/0030-surveillance-depuis-l-exterieur.md).

### Suivi des erreurs
Le site et l'API envoient leurs erreurs imprévues, et les copies de session repérées, à un outil installé sur le serveur, qui les regroupe et prévient l'administrateur par email : [0035](decisions/0035-suivi-des-erreurs-installe-par-le-projet.md). Chaque erreur porte la version, l'environnement et, si un lecteur était connecté, le numéro de son compte et son nom d'utilisateur ; ce qui n'y est pas joint, et la durée de conservation, sont annoncés dans la politique de confidentialité du site. Les refus normaux ne sont pas envoyés. Un outil arrêté ou injoignable n'empêche pas le site de fonctionner.

### Mesure de la fréquentation
Le site envoie au proxy, sur sa propre adresse, les pages et les webtoons ouverts qui sont mesurés. Le proxy raccourcit l'adresse du visiteur et sépare les visites des contenus avant de les transmettre à un outil installé sur le serveur, dont les statistiques ne sont que des nombres, sans cookie ni lien avec un compte ; les quelques données techniques qu'il garde à part : [0040](decisions/0040-mesure-de-la-frequentation.md). Ce qui est compté, et le refus que chacun peut exprimer : skill `regles-metier`, [`frequentation.md`](../.claude/skills/regles-metier/frequentation.md).

### Journaux
Chaque conteneur écrit ses journaux sur ses sorties standard et d'erreur, et Docker les transmet au journal du système, limité en taille et en durée. Exceptions : le détail des renouvellements de certificats, sans donnée de visiteur, reste dans des fichiers dont le nombre est limité ; l'outil de statistiques n'écrit aucun journal, pour ne pas y recopier une donnée de visite ; pour la même raison, le proxy ne note pas ses erreurs sur l'adresse qui reçoit la mesure. Les accès sont notés par le proxy seul, avec l'adresse internet du visiteur, sans les paramètres de l'adresse demandée ni la page d'origine ; une erreur peut recopier les deux, et contenir le login ou l'adresse email d'un lecteur : [0031](decisions/0031-journaux-dans-le-journal-du-systeme.md). L'API écrit en plus les événements de sécurité (copie de session repérée, mot de passe accepté, au choix ou à la connexion, sans vérification des fuites), sans adresse IP.

## 8. Choix d'architecture

Chaque choix est décrit, avec ses options écartées, dans sa fiche de décision ; la liste à jour est dans l'[index des fiches](decisions/README.md). Ce dossier cite chaque fiche là où il en parle.

## 9. Risques et limites

- **Un seul serveur** : la recette et la production partagent la même machine et le même proxy ; une panne du serveur arrête les deux, et la reprise suit le plan de reprise d'activité.
- **Un seul déploiement à la fois** : un déploiement bloqué retient tous les autres, mise en production et retour arrière compris ; après une longue attente, ils sont refusés, jusqu'à ce que le premier se termine ou soit arrêté à la main ([0033](decisions/0033-un-deploiement-a-la-fois.md)).
- **Mises à jour automatiques du serveur** : le site est coupé quelques minutes certaines nuits, et une mise à jour fautive s'installe aussi toute seule ([0029](decisions/0029-mises-a-jour-du-serveur.md)) ; un site qui ne revient pas est signalé, mais l'alerte peut n'être lue que le matin.
- **Surveillance** : si l'un des deux services extérieurs s'arrête, rien ne le signale ([0030](decisions/0030-surveillance-depuis-l-exterieur.md)).
- **Suivi des erreurs** : la réception est publique ; pendant un envoi massif de fausses erreurs, de vraies erreurs de page peuvent être refusées ou noyées ; la place de l'outil est limitée pour protéger le site, et une fois pleine, après une alerte à l'administrateur, elle fait refuser toute nouvelle erreur, celles du serveur comprises ; le message technique d'une erreur, lisible dans l'outil mais pas dans l'email d'alerte, peut contenir une donnée de lecteur ([0035](decisions/0035-suivi-des-erreurs-installe-par-le-projet.md)).
- **Statistiques** : la réception est publique ; de fausses visites peuvent être envoyées, et de vraies visites manquer pendant un envoi massif. La place de l'outil est limitée pour protéger le site ; une fois pleine, après une alerte à l'administrateur, plus rien n'est compté et les pages de statistiques ne s'ouvrent plus, jusqu'à ce qu'il intervienne. Le nombre de visites reste approché : bloqueurs, adresses partagées ([0040](decisions/0040-mesure-de-la-frequentation.md)).
- **Journaux** : un afflux de visites peut faire effacer ou manquer des lignes, traces de sécurité comprises ([0031](decisions/0031-journaux-dans-le-journal-du-systeme.md)).
- **Un seul développeur** : la relecture humaine des changements est faite avant le commit, sur un travail déjà relu par des agents locaux, comme sa proposition avant le développement ([0038](decisions/0038-limites-de-reflexion-et-definition-d-une-remarque.md)), puis complétée par la relecture IA des pull requests ; la documentation (skills, fiches, ce dossier) doit rester à jour pour qu'un autre puisse reprendre le projet.
- **Cache évincé sous pression mémoire** : ce que garde le cache est à la ligne « Redis » du tableau de la section 4, et l'effet d'une perte dans « Données » ; conséquences pour la sécurité dans les fiches de décision ([0017](decisions/0017-limite-des-tentatives-de-connexion-par-compte.md), [0012](decisions/0012-coupure-des-sessions-et-mise-a-jour-de-la-protection.md), [0026](decisions/0026-deconnexion-de-l-extension.md)).
- **Blocage d'un compte par un tiers** : quelqu'un qui connaît un login peut empêcher pour un temps les nouvelles connexions de ce compte ; ses sessions ouvertes continuent, et le mot de passe oublié le débloque, sauf un compte sans adresse email, ou pendant une attaque qui occupe aussi la limite des liens de mot de passe oublié : il attend alors la fin du blocage ([0036](decisions/0036-changement-impose-dans-la-limite-des-changements.md), [0017](decisions/0017-limite-des-tentatives-de-connexion-par-compte.md)).
- **Base des mots de passe fuités** : service extérieur ; s'il ne répond pas, un nouveau mot de passe est accepté sans cette vérification ; la connexion par mot de passe l'attend aussi (délai court), puis se fait sans vérification : un mot de passe fuité se connecte pendant la panne ([0018](decisions/0018-regles-des-mots-de-passe-et-changement-impose.md)).
- **Envoi massif d'emails** : lors d'un pic, les emails attendent leur tour sous le plafond d'envoi et peuvent arriver en retard ; pendant une attaque venue de nombreuses adresses internet, les nouveaux inscrits peuvent ne pas recevoir leur lien de validation tant qu'elle dure ; les liens de validation et de mot de passe oublié passent avant les autres emails, et sur le site, même pendant une attaque, ils arrivent avant d'expirer ; pendant une attaque, les lecteurs peuvent ne pas obtenir de lien de mot de passe oublié tant qu'elle dure, un titulaire dont l'adresse est saisie par un autre compte peut ne pas être prévenu, et les alertes et les avis arrivent en retard, sans être perdus ([0020](decisions/0020-limites-contre-l-envoi-massif-d-emails.md), [0036](decisions/0036-changement-impose-dans-la-limite-des-changements.md), skill `regles-metier`, limites des emails).
- **Dépendance à GitHub** : tickets, intégration continue, registre d'images et relecture IA y sont ; sans GitHub, plus de livraison automatique, mais le site continue de tourner.
- **Relecture IA** : son coût et ses limites sont dans sa fiche ([0002](decisions/0002-relecture-ia-des-pr.md)).

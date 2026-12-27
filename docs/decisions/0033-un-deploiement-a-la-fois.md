# 0033. Un seul déploiement à la fois sur le serveur

- **État** : acceptée
- **Date** : 2026-12-27
- **Tickets** : [dramatoons-workspace#269](https://github.com/remi-leconte/dramatoons-workspace/issues/269), [dramatoons-workspace#270](https://github.com/remi-leconte/dramatoons-workspace/issues/270), [dramatoons-exploitation#88](https://github.com/remi-leconte/dramatoons-exploitation/issues/88)

## Contexte
Chaque partie du site se déploie depuis son propre dépôt, en recette et en production, sur le même serveur. Le script de déploiement du serveur ne faisait attendre que les déploiements de la même partie dans le même environnement, quelle que soit leur branche.

Le 27 décembre 2026, un déploiement de l'API en recette a échoué à la réception de son image, pendant que celui du front supprimait les anciennes images. Très probablement, ce nettoyage, qui vise tout le serveur, a effacé des fichiers que l'autre était en train de recevoir. Une mise en production peut croiser de la même façon un déploiement de la recette, qui part seul à chaque fusion.

## Critères du choix
- Aucun déploiement n'en fait échouer un autre, quels que soient la partie et l'environnement.
- Un déploiement lancé à la main sur le serveur est protégé aussi.
- Des outils standards, sans service de plus à entretenir.

## Options étudiées
- Garder une attente par partie et par environnement.
- La [concurrence de GitHub Actions](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-workflow-concurrency).
- Une attente limitée à la réception et au nettoyage des images.
- Une seule attente pour tout le serveur, dans le script de déploiement.

## Décision
Le script de déploiement ne laisse passer qu'un déploiement à la fois, quels que soient la partie et l'environnement. C'est la seule option qui sépare tous les déploiements, y compris ceux lancés à la main, avec un mécanisme simple.

Un déploiement qui attend l'écrit dans son journal. Si l'attente est trop longue, il est refusé avant d'avoir rien changé.

## Conséquences
- Un déploiement de la recette peut retarder une mise en production ou un retour arrière, et les faire refuser s'il reste bloqué ou dure trop longtemps. Pour limiter ce risque, les étapes qui dépendent du réseau ont une durée limitée, et la documentation d'exploitation dit comment arrêter un déploiement bloqué.
- L'ordre d'arrivée n'est pas garanti : l'ordre de l'API et du front en production reste à respecter en attendant la fin du premier.
- Les déploiements durent moins d'une minute en temps normal : l'attente se remarque à peine.

## Avantages et inconvénients des options
### Une attente par partie et par environnement
- Avantage : la recette ne retarde jamais la production.
- Inconvénient : c'est la situation qui a causé l'échec.

### Concurrence de GitHub Actions
- Avantage : visible dans GitHub, sans code sur le serveur.
- Inconvénient : ne vaut qu'à l'intérieur d'un dépôt, alors que l'API et le front en ont chacun un ; ne voit pas un déploiement lancé à la main.

### Attente limitée aux images
- Avantage : attente plus courte.
- Inconvénient : la réception et le nettoyage sont au début et à la fin d'un déploiement, qui devrait donc attendre deux fois et pourrait être refusé une fois l'application déjà remplacée.

### Une seule attente pour tout le serveur
- Avantage : un seul mécanisme, qui couvre tous les cas et se libère seul à la fin d'un déploiement, même en échec.
- Inconvénient : un déploiement bloqué retient tous les autres.

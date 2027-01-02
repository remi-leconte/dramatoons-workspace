# Résultat des checks (étape 5 du cycle d'un ticket)

Ce qui bloque une PR et le calcul du compteur des mineures : skill `ci-livraison`, [relecture-ia.md](../ci-livraison/relecture-ia.md), « Verdict ». Le compte rendu suit **toujours** ce modèle, au vert comme au rouge, une PR après l'autre, avant tout autre propos :
```
**API (#<n>) : relecture bloquée ; prochaines relectures bloquées par des mineures seules : 2**
- Relecture 1 : 2 bloquantes, 1 mineure
- Relecture 2 (actuelle) : 1 bloquante, 2 mineures

1. **<sujet> (bloquante)**
   - De quoi il s'agit : <la partie du code ou du ticket concernée>
   - Problème relevé : <ce que dit la relecture, redit en entier>
   - Mon avis : <d'accord ou non, et pourquoi ; sécurité, cas réaliste ou cas écarté par les consignes>
   - Ce que je fais : <corrigé ainsi | rien, parce que…>

**Front (#<n>) : relecture bloquée ; prochaines relectures bloquées par des mineures seules : 0 (la suivante passera avec des mineures seules)**
- Relecture 1 : 0 bloquante, 1 mineure
- Relecture 2 (actuelle) : 0 bloquante, 1 mineure

1. **<sujet> (mineure)**
   - …

**Extension (#<n>) : relecture validée ; prochaines relectures bloquées par des mineures seules : 2**
- Relecture 1 (actuelle) : 0 bloquante, 0 mineure

**Pour que cela n'arrive plus**
1. **<sujet de la remarque bloquante>**
   - La relecture a-t-elle raison : <oui | non, et pourquoi>
   - Règle existante : <ce qu'elle dit | aucune>
   - Pourquoi l'erreur a été faite, et pas vue avant : <… ; si la relecture a tort, pourquoi elle s'est trompée>
   - Ce que je propose : <règle améliorée, nouvelle règle, limite ou autre changement, comparé aux règles et aux limites existantes, avec le lien de sa source ou « vient du projet » | rien à changer, parce que…>
```
Le nombre du titre est celui de la dernière ligne du commentaire de la relecture : le nombre de relectures à venir que des mineures seules bloqueront encore, jamais celles déjà faites. À 0, et seulement à 0, le compte rendu annonce que la relecture suivante passera avec des mineures seules. Si le commentaire de la relecture actuelle n'a pas été publié, ce nombre est celui du dernier commentaire publié de la PR (2 s'il n'y en a aucun), pas celui du journal du run. Le compte rendu ne prédit rien d'autre.
Historique : un commentaire `relecture-ia gravite` par relecture sur la PR, plus une relecture au commentaire non publié (journal du run).
Relecture validée avec la marque `gravite=mineure` (nombre déjà à 0, remarques mineures non publiées) : sa ligne devient « Relecture N (actuelle) : 0 bloquante », sans compte des mineures. Ces remarques ne se cherchent pas (ni dans le journal du run ni ailleurs), ne se traitent pas et ne donnent lieu à aucune proposition de ticket.
« Pour que cela n'arrive plus » n'est présent que si une relecture actuelle a une remarque bloquante, une seule fois, après toutes les PR ; recherche à faire : [regles-et-limites.md](regles-et-limites.md), « Après un retour bloquant de la relecture IA ». Cette partie rappelle que « je valide le ticket xxx » accepte aussi ce qu'elle propose, sauf une limite, dont l'accord se demande à part ([SKILL.md](SKILL.md), « Règles de base », « Question dont dépend la suite ») ; ce rappel n'est pas donné dans un compte rendu qui pose une question (« Un check rouge », étape 3).
Les autres checks ne sont cités que s'ils sont rouges. Jamais « la remarque est juste » ni un renvoi à ce qui a été dit plus tôt sans le redire. Puis :
- **Tout vert sur toutes les PR** : Claude vérifie d'abord que le petit ticket qui enregistre les règles générales, les limites de réflexion et les autres changements acceptés nés de ce ticket existe, s'il y en a ([regles-et-limites.md](regles-et-limites.md)). Il remet en `In Review` tout ticket qui ne l'est plus (sinon le déploiement ne le passe pas en `In QA`). Il fusionne ensuite toutes les PR, l'API d'abord (`gh pr merge <n> --merge`) : la fusion est tout ou rien. C'est lui qui fusionne, pas la fusion automatique de GitHub (elle ferait entrer l'API pendant que le front est bloqué). Si une fusion échoue, il s'arrête et dit ce qui est fusionné ou non. Il se place sur la release à jour, supprime les branches locales du ticket (`git branch -d`, qui refuse une branche non fusionnée ; GitHub supprime les distantes) et fait `git fetch --prune`. Il suit le job « Déploiement recette » de chaque dépôt (run « Publication » de la fusion, `gh run watch`), vérifie que les tickets techniques sont passés en `In QA`, y passe le ticket fonctionnel et le dit : c'est fini. Dans un dépôt sans release, ce que Claude fait après la fusion est différent : voir [extension.md](extension.md) pour l'extension, et [depots-main.md](depots-main.md) pour le workspace, l'exploitation et le modèle du proxy. Déploiement en échec : les tickets restent en `In Review`, il le signale. Statut non posé par le workflow : il le corrige à la main (cas : skill `ci-livraison`, « Statuts des tickets posés par les workflows »).
- **Un check rouge, sur n'importe quelle PR** : rien n'est fusionné, et « je valide le ticket xxx » ne couvre pas les corrections.
  1. Claude repasse les tickets en `In Progress` (ou `Rework`) et lit le commentaire de la relecture (`gh pr view <n> --json comments --jq '.comments[-1].body'`) ou le journal du check.
  2. Il vérifie chaque remarque ([relectures.md](relectures.md), règle 3) et la classe (de même pour un cas limite qu'il repère lui-même) : un cas que `relecture/consignes.md` (« Décision ») écarte n'est **ni corrigé, ni écrit comme limite** ([relectures.md](relectures.md), règles 3 et 7) ; sinon, sécurité, fuite ou perte de données, ou cas réaliste, il corrige le code, ou la documentation si c'est elle qui décrit mal ce qui existe. Une question de la relecture est un problème : le code est faux ou une précision manque (`.md`, `CLAUDE.md`, skill, commentaire « pourquoi ») ; il la corrige là où elle manque au lieu d'y répondre.
  3. Il cherche la cause de chaque remarque bloquante de la relecture IA ([regles-et-limites.md](regles-et-limites.md), « Après un retour bloquant de la relecture IA »). Si la correction d'une remarque dépend d'une décision de l'utilisateur, Claude lui donne aussitôt le compte rendu selon le modèle ci-dessus, étude de chaque remarque bloquante comprise ; « Ce que je fais » y dit la correction prévue ou la réponse attendue. La question suit, dans une partie à part. Ce message ne demande ni validation, ni accord sur ce que propose l'étude, et ne donne pas le rappel sur « je valide le ticket xxx » : tout cela vient à l'étape 5, après les corrections. L'accord sur une limite de réflexion se demande toujours à part, et avant de corriger si la correction en dépend.
  4. Il corrige **sans commiter ni pousser**, en simplifiant, et fait relire les corrections ([relectures.md](relectures.md)).
  5. Il rend compte selon le modèle ci-dessus, suivi des passages de `relecteur` sur les corrections ([relectures.md](relectures.md), « Rendre compte »), puis **retour à l'étape 3 du cycle** ([SKILL.md](SKILL.md)) : l'utilisateur relit les corrections, et seul un nouveau « je valide le ticket xxx » relance l'étape 4 (commit, push, checks).

  **Blocage sur un point qu'écarte une limite de réflexion acceptée dans ce ticket** : le petit ticket qui l'enregistre est traité et fusionné d'abord, puis la relecture est relancée (`gh run rerun`).

  Une limite acceptée par le ticket s'écrit dans le ticket, dans la PR, et à l'endroit que donne `relecture/consignes.md` (« Décision »).
- **Correction poussée sur une partie seulement des PR** : le push relance la relecture des PR corrigées, dont chacune vérifie son effet sur les PR liées. Parmi les autres, relancer seulement (`gh run rerun <run> -R remi-leconte/<dépôt>`, dernier run « Relecture ») celles dont le check de relecture est rouge (la correction attendue a pu être faite ailleurs), et celle de `dramatoons-exploitation`, que les relectures des dépôts publics ne lisent pas. Une PR inchangée au check vert le garde : chaque relance compterait une relecture de plus.

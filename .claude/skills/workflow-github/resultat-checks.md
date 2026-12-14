# Résultat des checks (étape 5 du cycle d'un ticket)

La relecture bloque sur toute remarque bloquante, et sur les mineures pendant 2 relectures (skill `ci-livraison`, [relecture-ia.md](../ci-livraison/relecture-ia.md), « Verdict »). Le compte rendu suit **toujours** ce modèle, au vert comme au rouge, une PR après l'autre, avant tout autre propos :
```
**API (#<n>) : relecture bloquée ; prochaines relectures bloquées par des mineures seules : 2**
- Relecture 1 : 2 bloquantes, 1 mineure
- Relecture 2 (actuelle) : 1 bloquante, 2 mineures

1. **<sujet> (bloquante)**
   - De quoi il s'agit : <la partie du code ou du ticket concernée>
   - Problème relevé : <ce que dit la relecture, redit en entier>
   - Mon avis : <d'accord ou non, et pourquoi ; sécurité, cas réaliste ou cas marginal>
   - Ce que je fais : <corrigé ainsi | proposé comme limite, à toi de choisir | rien, parce que…>

**Front (#<n>) : relecture bloquée ; prochaines relectures bloquées par des mineures seules : 0 (la suivante passera avec des mineures seules)**
- Relecture 1 : 0 bloquante, 1 mineure
- Relecture 2 (actuelle) : 0 bloquante, 1 mineure

1. **<sujet> (mineure)**
   - …

**Extension (#<n>) : relecture validée ; prochaines relectures bloquées par des mineures seules : 2**
- Relecture 1 (actuelle) : 0 bloquante, 0 mineure
```
Le nombre du titre est celui de la dernière ligne du commentaire de la relecture : les relectures à venir où des mineures seules bloquent encore, jamais celles déjà faites. Au-dessus de 0, une relecture à mineures seules sera rouge et le fera baisser de 1 : le compte rendu n'annonce pas qu'elle passera. À 0, il le dit : la relecture suivante passera avec des mineures seules. Une bloquante le remet à 2 ; une relecture sans remarque ne le change pas. Un run de relecture relancé compte une relecture de plus ; une relecture au commentaire non publié ne compte pas : si c'est la relecture actuelle, le nombre du titre est celui du dernier commentaire publié de la PR (2 s'il n'y en a aucun), pas celui du journal du run. Le compte rendu ne prédit rien d'autre.
Historique : un commentaire `relecture-ia gravite` par relecture sur la PR, plus une relecture au commentaire non publié (journal du run).
Relecture validée avec la marque `gravite=mineure` (nombre déjà à 0, remarques mineures non publiées) : sa ligne devient « Relecture N (actuelle) : 0 bloquante », sans compte des mineures. Ces remarques ne se cherchent pas (ni dans le journal du run ni ailleurs), ne se traitent pas et ne donnent lieu à aucune proposition de ticket.
Les autres checks ne sont cités que s'ils sont rouges. Jamais « la remarque est juste » ni un renvoi à ce qui a été dit plus tôt sans le redire. Puis :
- **Tout vert sur toutes les PR** : Claude remet en `In Review` tout ticket qui ne l'est plus (sinon le déploiement ne le passe pas en `In QA`). Si une PR de l'API ajoute une migration irréversible (définition : [SKILL.md](SKILL.md), étape 1), il s'arrête avant toute fusion : la base de recette n'est pas sauvegardée automatiquement, et il demande à l'utilisateur de la sauvegarder (dépôt privé `exploitation/`, « Sauvegardes et restauration »), puis attend sa confirmation. Il fusionne ensuite toutes les PR, l'API d'abord (`gh pr merge <n> --merge`) : la fusion est tout ou rien. C'est lui qui fusionne, pas la fusion automatique de GitHub (elle ferait entrer l'API pendant que le front est bloqué). Si une fusion échoue, il s'arrête et dit ce qui est fusionné ou non. Il se place sur la release à jour, supprime les branches locales du ticket (`git branch -d`, qui refuse une branche non fusionnée ; GitHub supprime les distantes) et fait `git fetch --prune`. Il suit le job « Déploiement recette » de chaque dépôt (run « Publication » de la fusion, `gh run watch`), vérifie que les tickets techniques sont passés en `In QA`, y passe le ticket fonctionnel et le dit : c'est fini (extension : pas de recette, Claude la passe en `In QA` à la main, [extension.md](extension.md) ; workspace, exploitation, modèle du proxy : ni release ni déploiement, [depots-main.md](depots-main.md)). Déploiement en échec : les tickets restent en `In Review`, il le signale. Étape « Statuts des tickets » en erreur, avertissement ou notice, ou run annulé par la concurrence (fusions rapprochées : le run suivant déploie le code mais ne change que le statut de son propre ticket) : il corrige les statuts à la main.
- **Un check rouge, sur n'importe quelle PR** : rien n'est fusionné, et « je valide le ticket xxx » ne couvre pas les corrections.
  1. Claude repasse les tickets en `In Progress` (ou `Rework`) et lit le commentaire de la relecture (`gh pr view <n> --json comments --jq '.comments[-1].body'`) ou le journal du check.
  2. Il classe chaque remarque (de même pour un cas limite qu'il repère lui-même) : sécurité, fuite de données ou cas réaliste, il corrige le code ; **cas marginal** (enchaînement improbable, comportement rare), il **ne le corrige pas d'office** : il propose de l'écrire comme limite, et l'utilisateur choisit. Une question de la relecture est un problème : le code est faux ou une précision manque (`.md`, `CLAUDE.md`, skill, commentaire « pourquoi ») ; il la corrige là où elle manque au lieu d'y répondre.
  3. Il corrige **sans commiter ni pousser**, et vérifie selon « Après une modification » ([SKILL.md](SKILL.md)).
  4. Il rend compte selon le modèle ci-dessus, puis **retour à l'étape 3 du cycle** ([SKILL.md](SKILL.md)) : l'utilisateur relit les corrections, et seul un nouveau « je valide le ticket xxx » relance l'étape 4 (commit, push, checks).

  Une limite s'écrit dans le ticket et la PR, et le plus souvent en commentaire à côté du code ; dans la règle `.claude/rules/` de la partie si elle ne sert qu'à elle ; dans le `CLAUDE.md` du dépôt seulement si elle concerne toute une partie et sert à presque toutes les tâches.
- **Correction poussée sur une partie seulement des PR** : le push relance la relecture des PR corrigées, dont chacune vérifie son effet sur les PR liées. Parmi les autres, relancer seulement (`gh run rerun <run> -R remi-leconte/<dépôt>`, dernier run « Relecture ») celles dont le check de relecture est rouge (la correction attendue a pu être faite ailleurs), et celle de `dramatoons-exploitation`, que les relectures des dépôts publics ne lisent pas. Une PR inchangée au check vert le garde : chaque relance compterait une relecture de plus.

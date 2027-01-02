# Règles générales et limites de réflexion

Comment s'appuyer, dans un ticket, sur les règles générales et les limites de réflexion, et comment en ajouter, y compris après un retour bloquant de la relecture IA. Leur définition et leur texte sont dans le `CLAUDE.md` du workspace, « Règles générales » et « Limites de réflexion ». Écrire une règle ou une limite n'est jamais obligatoire.

## Pour chaque demande d'un ticket
À l'étape 1 (« Chercher la solution »), Claude rattache chaque demande du ticket à l'un de ces quatre cas, et le dit dans la proposition :
- **une règle ou une limite existe déjà** : il l'applique et dit laquelle ;
- **il n'y en a pas, mais la question reviendra** : il propose une règle courte, prise dans une source reconnue ([ticket-fonctionnel.md](ticket-fonctionnel.md), « Comparer aux pratiques professionnelles ») ; sans source, il dit que la règle vient du projet ;
- **l'utilisateur trouve que la réflexion va trop loin** : Claude lui propose une limite courte ;
- **la demande est propre au ticket** : elle est traitée sans règle.

## Pendant le développement
Une question qui apparaît suit la même démarche : la règle ou la limite existante, sinon une pratique professionnelle reconnue, dont Claude tire une règle si elle resservira. Il n'interrompt l'utilisateur que dans ces cas :
- ni règle, ni limite, ni pratique reconnue n'y répond ;
- le choix change ce que voient les lecteurs, une règle du site ou le périmètre du ticket ;
- une procédure se révèle trop compliquée ([SKILL.md](SKILL.md), étape 2).

Sinon, la nouvelle règle est présentée dans une partie à part du compte rendu, qui dit que « je valide le ticket xxx » l'accepte aussi.

## Après un retour bloquant de la relecture IA
Pour chaque remarque que la relecture IA d'une PR classe `bloquante`, Claude cherche, sans attendre que l'utilisateur le demande, ce qui éviterait ce type d'erreur dans les tickets suivants, en plus de corriger le problème relevé. L'étude de chaque remarque bloquante est faite avant de poser une question à l'utilisateur, et elle est donnée avec cette question.
1. **La relecture a-t-elle raison ?** Si elle a tort, la suite de la recherche porte sur son erreur à elle (par exemple une phrase ambiguë ou une précision manquante).
2. **Une règle existait-elle déjà ?** Claude cherche si le retour répond à une règle générale.
3. **Pourquoi cette erreur ?** Claude cherche pourquoi elle a été faite, et pourquoi ni lui ni les agents de relecture ne l'ont vue avant.
4. **Qu'est-ce qui l'éviterait ?** Améliorer une règle existante passe avant en créer une nouvelle. Le changement est une règle ou une limite générale, ou un autre changement de la façon de travailler quand il convient mieux. Il s'appuie de préférence sur une source reconnue ([ticket-fonctionnel.md](ticket-fonctionnel.md), « Comparer aux pratiques professionnelles »), donnée avec son lien ; sans source, Claude dit qu'il vient du projet.
5. **Contredit-il une autre règle ?** Claude compare le changement aux règles et aux limites existantes avant de le proposer.

« Rien à changer » est une réponse possible, avec sa raison. Le changement n'est pas essayé avant d'être proposé : son effet se voit dans les tickets suivants. Sa place dans le compte rendu : [resultat-checks.md](resultat-checks.md).

## Accepter et enregistrer
Cette partie ne vaut que pour une règle générale, une limite de réflexion, ou un autre changement de la façon de travailler né d'un retour bloquant.
- **Accord** : une règle ou un autre changement est accepté avec la proposition ou le compte rendu qui le présente, sauf un compte rendu qui pose une question ([resultat-checks.md](resultat-checks.md), « Un check rouge », étape 3). Une limite demande toujours un accord séparé, car elle fait taire les relectures : « je valide » ne suffit pas.
- **Dans le ticket en cours** : une fois acceptée, et pas avant, la règle ou la limite est écrite dans le ticket fonctionnel, avec la mention « acceptée le <date> », et s'applique à ce ticket. Un autre changement ne s'applique qu'une fois son petit ticket fusionné.
- **Petit ticket** : une règle ou une limite est ensuite enregistrée dans le `CLAUDE.md` du workspace, un autre changement dans le document dont c'est le sujet, par un ticket séparé qui réunit tout ce qui est né du même ticket. L'accord sur la règle, la limite ou le changement vaut accord pour le créer. Il est créé avant que le ticket en cours passe en `In QA`, et traité juste après lui.
- **Seule exception à cet ordre** : la relecture IA bloque sur un point que la nouvelle limite écarte ([resultat-checks.md](resultat-checks.md), « Un check rouge »).

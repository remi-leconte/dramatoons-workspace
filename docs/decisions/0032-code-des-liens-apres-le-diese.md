# 0032. Code des liens reçus par email après un « # », jamais envoyé avec l'adresse de la page

- **État** : acceptée
- **Date** : 2026-12-27
- **Tickets** : [dramatoons-workspace#266](https://github.com/remi-leconte/dramatoons-workspace/issues/266), [dramatoons-workspace#267](https://github.com/remi-leconte/dramatoons-workspace/issues/267), [dramatoons-api#283](https://github.com/remi-leconte/dramatoons-api/issues/283), [dramatoons-front#287](https://github.com/remi-leconte/dramatoons-front/issues/287)

## Contexte
Le lien d'un email (mot de passe oublié, validation de l'adresse) contient un code secret, valable peu de temps. Écrit après un « ? », ce code fait partie de l'adresse que le navigateur demande au serveur quand le lecteur ouvre le lien.

Le journal des accès ne note pas les paramètres d'une adresse, mais une erreur la recopie en entier, dans un format qui ne se règle pas ([0031](0031-journaux-dans-le-journal-du-systeme.md)). Qui lirait les journaux à temps pourrait se servir d'un code encore valable.

## Critères du choix
- L'adresse de la page, telle que le serveur la reçoit et la note, ne contient pas le code, sans dépendre du réglage de chaque programme qui écrit un journal.
- Aucun lien déjà envoyé ne cesse de fonctionner, pendant une livraison comme après un retour à la version précédente ([0008](0008-retour-a-la-version-precedente.md)).
- Le lecteur ne voit aucune différence : la page se recharge, les messages et la durée des liens restent les mêmes.

## Options étudiées
- Garder le code après le « ? », et compter sur le réglage des journaux.
- Écrire le code après un « # », en changeant les emails et leur lecture dans la même version.
- Écrire le code après un « # », en deux versions : le site apprend d'abord à lire cette forme, les emails changent ensuite.

## Décision
Le code suit un « # », en deux versions. Un navigateur n'envoie jamais cette partie de l'adresse, ni dans une demande ([RFC 9110, section 17.11](https://www.rfc-editor.org/rfc/rfc9110.html#section-17.11)), ni dans la page d'origine ([section 10.1.3](https://www.rfc-editor.org/rfc/rfc9110.html#section-10.1.3)) : aucun journal ne peut la recopier depuis l'adresse, quel que soit son réglage. La page lit le code, puis l'envoie à l'API dans le contenu de sa demande, et non dans son adresse.

La première version lit les deux formes et n'envoie que l'ancienne. Les emails ne changent qu'une fois cette version en production : la version précédente sait alors lire elle aussi les liens déjà envoyés.

## Conséquences
- Tant que les emails gardent l'ancienne forme, une erreur peut encore recopier un code.
- L'API reçoit le code dans le contenu de la demande, qu'aucun journal ne note : aucun ne doit se mettre à le noter.
- La page lit elle-même le code : sans JavaScript, le lien ne fonctionne pas. C'est déjà le cas de tout le site.
- Coller un autre lien dans le même onglet ne recharge pas la page quand seule la partie après le « # » change : la page doit suivre ce changement.
- Le service d'envoi remplace les liens des emails par les siens. Sa redirection doit garder ce qui suit le « # » : c'est vérifié par un essai, et à vérifier de nouveau si le service change. Ce service connaît toujours le code, puisqu'il transporte l'email.
- Le code reste dans la barre d'adresse et l'historique du navigateur du lecteur, comme avant, pour que la page puisse se recharger.
- La lecture de l'ancienne forme se retire une fois expirés tous les liens qui l'utilisent, quand plus aucun retour à une version qui l'envoie n'est prévu.

## Avantages et inconvénients des options
### Code après le « ? »
- Avantage : rien à changer.
- Inconvénient : le format des erreurs ne se règle pas, et un nouveau programme qui écrit des journaux peut recopier le code.

### Code après le « # », en une seule version
- Avantage : une seule livraison.
- Inconvénient : après un retour à la version précédente, les liens déjà envoyés sous la nouvelle forme ne fonctionneraient plus.

### Code après le « # », en deux versions
- Avantage : aucun lien ne casse, dans un sens comme dans l'autre.
- Inconvénient : deux livraisons, et deux formes à lire pendant la transition.

# 0039. Couverture retirée à la demande d'un ayant droit : bloquée sur le webtoon

- **État** : acceptée
- **Date** : 2027-01-01
- **Tickets** : [dramatoons-workspace#383](https://github.com/remi-leconte/dramatoons-workspace/issues/383), [dramatoons-front#209](https://github.com/remi-leconte/dramatoons-front/issues/209), [dramatoons-api#318](https://github.com/remi-leconte/dramatoons-api/issues/318), [dramatoons-workspace#382](https://github.com/remi-leconte/dramatoons-workspace/issues/382), [dramatoons-exploitation#111](https://github.com/remi-leconte/dramatoons-exploitation/issues/111)

## Contexte
Les mentions légales et la FAQ promettent à un ayant droit que la couverture de son webtoon est retirée sur demande justifiée ; d'après les mentions légales, le webtoon reste. On ne pouvait que la remplacer, et rien ne gardait la trace du retrait : un modérateur, ou le créateur du webtoon, pouvait la remettre de bonne foi. Un second webtoon de la même œuvre pouvait aussi être publié avec elle.

## Critères du choix
- La couverture ne revient pas par une erreur de bonne foi.
- L'image retirée ne reste pas sur le serveur.
- La personne qui essaie de la remettre sait pourquoi c'est refusé.
- Une œuvre sans rapport n'est pas bloquée.
- La solution reste simple pour un site tenu par une seule personne.

## Options étudiées
- Bloquer l'envoi de toute couverture sur le webtoon
- Garder l'image retirée dans une liste d'images interdites
- Garder seulement l'empreinte de l'image retirée
- Reconnaître les images ressemblantes
- Refuser automatiquement la couverture de tout webtoon de même titre

## Décision
L'envoi de toute couverture est bloqué sur le webtoon, et l'image est effacée. Les couvertures officielles d'une œuvre appartiennent en général au même ayant droit : c'est l'œuvre qu'il faut protéger, pas un fichier. C'est aussi ce que fait Wikipédia, qui [protège une page contre l'envoi ou la recréation](https://en.wikipedia.org/wiki/Wikipedia:Protection_policy), protection que seul un administrateur lève.

Un second webtoon qui a un titre en commun n'est pas bloqué, mais signalé aux modérateurs et aux administrateurs, seuls à pouvoir publier.

## Conséquences
- Aucune couverture n'est possible sur ce webtoon tant qu'un administrateur n'a pas levé le blocage, même une image libre de droits.
- Un webtoon bloqué n'est supprimé que par un administrateur, car sa suppression efface le blocage. Exception : la suppression du compte de son créateur supprime ses webtoons dépubliés que personne d'autre ne suit, même bloqués.
- Un second webtoon de la même œuvre sans titre en commun n'est pas signalé.
- Le blocage est dans la base : la restaurer, ou revenir à une version qui ne le connaît pas, demande de vérifier les retraits.

## Avantages et inconvénients des options
### Bloquer l'envoi sur le webtoon
- Avantage : ne dépend pas de l'image envoyée ; rien à garder de l'image retirée ; la raison s'affiche à la place de l'envoi.
- Inconvénient : ne protège que ce webtoon, d'où l'avertissement pour un titre en commun.

### Liste d'images interdites
- Avantage : vaut pour tous les webtoons.
- Inconvénient : l'image contestée reste sur le serveur ; la même couverture redimensionnée, ou une autre couverture officielle, passe.

### Empreinte de l'image
- Avantage : l'image n'est pas gardée.
- Inconvénient : même contournement, l'empreinte changeant avec le moindre octet.

### Images ressemblantes
- Avantage : reconnaît une image redimensionnée.
- Inconvénient : un composant de plus à maintenir, des erreurs possibles dans les deux sens, et une autre couverture officielle de la même œuvre passe toujours.

### Refus automatique par titre
- Avantage : aucun jugement à demander au modérateur.
- Inconvénient : bloque une œuvre sans rapport qui porte le même titre, et se contourne en changeant le titre après l'envoi.

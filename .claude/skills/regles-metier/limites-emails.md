# Règles métier : limites des emails

Pourquoi ces limites : qu'une personne mal intentionnée ne puisse pas faire envoyer par Dramatoons autant d'emails qu'elle veut à l'adresse de son choix, ni épuiser le quota d'envoi du site, partagé par le site et le staging. Pourquoi ces limites-là : fiche de décision [0020](../../../docs/decisions/0020-limites-contre-l-envoi-massif-d-emails.md).

### utilisateur - liens de validation par adresse
1. Une même adresse reçoit au plus 3 liens de validation, puis un de plus toutes les 20 minutes, quelle que soit leur origine (inscription, profil, administrateur, lien redemandé depuis le profil) et quel que soit le nombre de comptes qui l'attendent. Deux adresses qui ne diffèrent que par les majuscules sont la même adresse. Une adresse déjà l'email d'un autre compte, qui ne reçoit jamais de lien, compte dans cette limite et dans celle de tout le site comme une autre, et reçoit le même refus : le site ne révèle pas si une adresse a un compte.
2. Au-delà, rien ne part. L'inscription, le profil et l'administration répondent comme d'habitude. Le lien redemandé depuis le profil affiche « Un lien a déjà été envoyé récemment à cette adresse. Réessayez dans N minutes. » (« dans une minute » pour une minute ou moins, « plus tard » si l'attente n'est pas lisible), au lieu du message qui dit qu'un lien est parti.

### site - liens de validation pour tout le site
1. Le site envoie au plus 5 liens de validation d'un coup, puis un de plus toutes les 12 minutes, toutes adresses confondues, en plus de la limite de chaque adresse. Un lien refusé par la limite de son adresse ne compte pas ici.
2. Au-delà, rien ne part. L'inscription, le profil et l'administration répondent comme d'habitude. Le lien redemandé depuis le profil affiche « Trop de demandes en ce moment. Réessayez dans N minutes. » (mêmes variantes que ci-dessus), au lieu du message qui dit qu'un lien est parti.
3. Limite acceptée : pendant une attaque, un nouvel inscrit peut ne pas recevoir son lien tant qu'elle dure, et un lien refusé ici a quand même compté dans la limite de son adresse.

### utilisateur - inscriptions par adresse internet
1. Une même adresse internet (en IPv6, un même réseau `/64`) crée au plus 5 comptes par heure. Au-delà, l'inscription est refusée avec « Trop d'inscriptions depuis votre connexion. Réessayez dans N minutes. » (mêmes variantes que ci-dessus), et aucun compte n'est créé ; le refus se lève seul à la fin de l'attente.
2. Une inscription refusée pour une autre raison (login déjà pris, mot de passe refusé) ne compte pas. Limite acceptée : deux inscriptions envoyées au même instant avec le même login comptent toutes les deux, même celle qui est refusée.
3. Limite acceptée : des lecteurs qui partagent une même adresse internet (box, réseau d'entreprise, accès mobile) partagent cette limite.

### site - plafond d'envoi
1. Le site envoie au plus 250 emails par période de 24 heures, et le staging au plus 50, tous emails confondus : pour le site, jusqu'à 5 d'un coup, puis environ un toutes les 6 minutes. Au-delà, les emails attendent leur tour et partent dès que le plafond le permet : aucun n'est perdu.
2. Limite acceptée : lors d'un pic, les emails partent en retard. Un lien reste valable 1 h à partir de la demande : arrivé en retard, il peut être expiré, et le lecteur le redemande.
3. Limite acceptée : une attaque qui fait partir en grand nombre d'autres emails que les liens de validation (mot de passe oublié, email de tentative, alertes et avis d'un compte) peut retarder sans fin tous les emails : les liens des lecteurs arrivent alors expirés tant qu'elle dure, et les redemander n'y change rien. Ces emails seront limités par remi-leconte/dramatoons-workspace#205.

### Limite acceptée commune
Dans de rares cas (mémoire du serveur saturée), une limite peut être oubliée avant la fin de son attente et laisser partir quelques emails de plus.

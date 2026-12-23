# Règles métier : limites des emails

Pourquoi ces limites : qu'une personne mal intentionnée ne puisse pas faire envoyer par Dramatoons autant d'emails qu'elle veut à l'adresse de son choix, ni épuiser le quota d'envoi du site, partagé par le site et le staging.

### utilisateur - liens de validation par adresse
1. Une même adresse reçoit au plus 3 liens de validation, puis un de plus toutes les 20 minutes, quelle que soit leur origine (inscription, profil, administrateur, lien redemandé depuis le profil) et quel que soit le nombre de comptes qui l'attendent. Deux adresses qui ne diffèrent que par les majuscules sont la même adresse.
2. Au-delà, rien ne part. L'inscription, le profil et l'administration répondent comme d'habitude. Le lien redemandé depuis le profil affiche « Un lien a déjà été envoyé récemment à cette adresse. Réessayez dans N minutes. » (« dans une minute » pour une minute ou moins, « plus tard » si l'attente n'est pas lisible), au lieu du message qui dit qu'un lien est parti.

### utilisateur - inscriptions par adresse internet
1. Une même adresse internet (en IPv6, un même réseau `/64`) crée au plus 5 comptes par heure. Au-delà, l'inscription est refusée avec « Trop d'inscriptions depuis votre connexion. Réessayez dans N minutes. » (mêmes variantes que ci-dessus), et aucun compte n'est créé ; le refus se lève seul à la fin de l'attente.
2. Une inscription refusée pour une autre raison (login déjà pris, mot de passe refusé) ne compte pas.
3. Limite acceptée : des lecteurs qui partagent une même adresse internet (box, réseau d'entreprise, accès mobile) partagent cette limite.

### site - plafond d'envoi
1. Le site envoie au plus 250 emails par période de 24 heures, et le staging au plus 50, tous emails confondus : jusqu'à 5 d'un coup, puis environ un toutes les 6 minutes (toutes les 33 minutes pour le staging). Au-delà, les emails attendent leur tour et partent dès que le plafond le permet : aucun n'est perdu.
2. Limite acceptée : une personne qui attaque depuis beaucoup d'adresses internet et vise beaucoup d'adresses email peut encore faire partir des emails jusqu'au plafond. Les emails des lecteurs partent alors en retard, mais le compte d'envoi n'est jamais suspendu. Un lien de validation reste valable 1 h à partir de la demande : arrivé en retard, il peut être expiré, et le lecteur le redemande depuis son profil.

### Limite acceptée commune
Dans de rares cas (mémoire du serveur saturée), une limite peut être oubliée avant la fin de son attente et laisser partir quelques emails de plus.

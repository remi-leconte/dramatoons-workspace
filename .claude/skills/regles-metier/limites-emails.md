# Règles métier : limites des emails

Pourquoi ces limites : qu'une personne mal intentionnée ne puisse pas faire envoyer par Dramatoons autant d'emails qu'elle veut à l'adresse de son choix, ni épuiser le quota d'envoi, partagé par tous les emails de Dramatoons. Pourquoi ces limites-là : fiches de décision [0020](../../../docs/decisions/0020-limites-contre-l-envoi-massif-d-emails.md) et [0036](../../../docs/decisions/0036-changement-impose-dans-la-limite-des-changements.md).

### utilisateur - liens de validation par adresse
1. Une même adresse reçoit au plus 3 liens de validation, puis un de plus toutes les 20 minutes, quelle que soit leur origine (inscription, profil, administrateur, lien redemandé depuis le profil) et quel que soit le nombre de comptes qui l'attendent. Deux adresses qui ne diffèrent que par les majuscules sont la même adresse. Une adresse déjà l'email d'un autre compte, qui ne reçoit jamais de lien, compte dans cette limite et dans celle de tout le site comme une autre, et reçoit le même refus : le site ne révèle pas si une adresse a un compte.
2. Au-delà, rien ne part. L'inscription, le profil et l'administration répondent comme d'habitude. Le lien redemandé depuis le profil affiche « Un lien a déjà été envoyé récemment à cette adresse. Réessayez dans N minutes. » (« dans une minute » pour une minute ou moins, « plus tard » si l'attente n'est pas lisible), au lieu du message qui dit qu'un lien est parti.

### site - liens de validation pour tout le site
1. Le site envoie au plus 5 liens de validation d'un coup, puis un de plus toutes les 12 minutes, toutes adresses confondues, en plus de la limite de chaque adresse. Un lien refusé par la limite de son adresse ne compte pas ici.
2. Au-delà, rien ne part. L'inscription, le profil et l'administration répondent comme d'habitude. Le lien redemandé depuis le profil affiche « Trop de demandes en ce moment. Réessayez dans N minutes. » (mêmes variantes que ci-dessus), au lieu du message qui dit qu'un lien est parti.
3. Limite acceptée : pendant une attaque, un nouvel inscrit peut ne pas recevoir son lien tant qu'elle dure, et un lien refusé ici a quand même compté dans la limite de son adresse.

### utilisateur - mot de passe oublié
1. Un compte ne reçoit pas plus d'un lien toutes les 20 minutes : une demande plus rapprochée reçoit la même réponse, sans email.

### site - liens de mot de passe oublié pour tout le site
1. Le site envoie au plus un lien de mot de passe oublié d'un coup, puis un de plus toutes les 15 minutes, toutes adresses confondues, en plus de la limite de chaque compte. Chaque demande dont l'adresse est acceptée (adresse-email.md) compte, que l'adresse ait un compte ou non, celles d'un administrateur depuis l'administration comprises.
2. Au-delà, rien ne part. La page de mot de passe oublié et le bouton de l'administration affichent « Trop de demandes en ce moment. Réessayez dans N minutes. » (mêmes variantes que ci-dessus). Ce refus ne révèle pas si une adresse a un compte.
3. Limite acceptée : pendant une attaque, les lecteurs ne peuvent pas obtenir de lien de mot de passe oublié tant qu'elle dure ; ils voient le message et réessaient plus tard. Un lecteur dont le login est bloqué exprès par la même personne ne peut donc pas se débloquer par ce lien, et attend la fin du blocage (connexion.md, « tentatives de connexion » 1). Autre limite acceptée : même sans attaque, un lecteur qui demande un lien moins de 15 minutes après un autre demandeur voit le message et réessaie plus tard.

### utilisateur - email de tentative
1. L'email qui prévient le titulaire d'une adresse saisie par un autre compte (utilisateurs.md, « vérification de l'email » 1) part au plus une fois toutes les 20 minutes par compte : les tentatives suivantes reçoivent la même réponse, sans email (limite acceptée : dans de rares cas, mémoire du serveur saturée, un second email part avant la fin des 20 minutes).
2. Le site envoie au plus 3 emails de tentative d'un coup, puis un de plus toutes les 20 minutes, tous titulaires confondus. Une tentative refusée par la limite de son titulaire ne compte pas ici. Au-delà, la réponse ne change pas, mais aucun email ne part.
3. Limite acceptée : pendant une attaque, un titulaire dont l'adresse est saisie par un autre compte peut ne pas être prévenu.

### utilisateur - changements du compte
1. Un utilisateur enregistre au plus 5 changements de son mot de passe, de son login ou de son email (ajout, changement ou retrait) par heure, tous comptés ensemble, quelle que soit la page où il les fait. Un enregistrement compte pour un, même s'il change plusieurs de ces champs. Un changement refusé pour une autre raison, quelle qu'elle soit, ne compte pas. Limite acceptée : un changement refusé parce que le login a été pris au même instant par une autre requête, ou perdu à cause d'une panne à l'enregistrement, compte quand même.
2. Au-delà, rien n'est enregistré, aucun email ne part, et la page où il est refusé affiche « Trop de modifications de votre compte. Réessayez dans N minutes. » (mêmes variantes que ci-dessus) ; le refus se lève seul à la fin de l'attente.
3. Seules exceptions, ni limitées ni comptées : les changements faits par un administrateur sur le compte d'un autre, le nouveau mot de passe choisi par le lien de mot de passe oublié, la validation d'une adresse par son lien et l'annulation d'une adresse en attente.
4. C'est le changement qui est limité, jamais son alerte ou son avis : chaque changement accepté envoie toujours le sien (alertes.md).

### utilisateur - inscriptions par adresse internet
1. Une même adresse internet (en IPv6, un même réseau `/64`) crée au plus 5 comptes par heure. Au-delà, l'inscription est refusée avec « Trop d'inscriptions depuis votre connexion. Réessayez dans N minutes. » (mêmes variantes que ci-dessus), et aucun compte n'est créé ; le refus se lève seul à la fin de l'attente.
2. Une inscription refusée pour une autre raison, quelle qu'elle soit, ne compte pas. Limite acceptée : deux inscriptions envoyées au même instant avec le même login comptent toutes les deux, même celle qui est refusée, et une inscription perdue à cause d'une panne à l'enregistrement compte aussi.
3. Limite acceptée : des lecteurs qui partagent une même adresse internet (box, réseau d'entreprise, accès mobile) partagent cette limite.

### site - plafond d'envoi
1. Le site envoie au plus 245 emails par période de 24 heures, et le staging au plus 25, tous emails confondus, sur un quota partagé de 300 ; les 30 qui restent sont pour les emails du serveur (« serveur - emails du serveur »). Pour le site, jusqu'à 5 d'un coup, puis environ un toutes les 6 minutes. Au-delà, les emails attendent leur tour et partent dès que le plafond le permet : aucun n'est perdu.
2. Limite acceptée : lors d'un pic, les emails partent en retard. Un lien reste valable 1 h à partir de la demande : sur le site, il arrive encore valable (règle 3) ; sur le staging, il peut arriver expiré, et un lien redemandé aussi tant que le plafond retient les envois ; le lecteur le redemande plus tard.
3. Les liens de validation et de mot de passe oublié partent avant tous les autres emails. Sur le site, leurs limites pour tout le site les gardent sous le plafond d'envoi : même pendant une attaque, un lien attend au plus une quarantaine de minutes et arrive encore valable. Limite acceptée : le staging, au plafond plus bas, peut faire attendre ses liens plus longtemps, jusqu'à les livrer expirés.
4. Limite acceptée : pendant une attaque menée avec beaucoup de comptes à l'adresse validée, les alertes et les avis arrivent en retard tant qu'elle dure, mais aucun n'est perdu ; ils donnent la date et l'heure du changement.
5. Limite acceptée : un lien demandé au moment même d'un retour à la version précédente du site ne part qu'une fois la version suivante remise en place, souvent expiré : le lecteur le redemande.

### serveur - emails du serveur
1. Tout email que le serveur envoie lui-même, alertes du suivi des erreurs comprises, quel que soit son destinataire, échappe au plafond d'envoi. Ces emails prennent la part du quota partagé que les plafonds du site et du staging laissent libre (« site - plafond d'envoi », règle 1). Raison : fiches de décision [0029](../../../docs/decisions/0029-mises-a-jour-du-serveur.md), [0030](../../../docs/decisions/0030-surveillance-depuis-l-exterieur.md) et [0035](../../../docs/decisions/0035-suivi-des-erreurs-installe-par-le-projet.md).
2. Limite acceptée : rien n'empêche le serveur de dépasser cette part, même s'il envoie d'ordinaire 28 emails par jour au plus, dont 24 alertes du suivi des erreurs. S'il la dépasse un jour où le site et le staging atteignent tous les deux leur plafond, le quota est épuisé et des emails de lecteurs peuvent être bloqués jusqu'au lendemain.

### Limite acceptée commune
Dans de rares cas (mémoire du serveur saturée), une limite peut être oubliée avant la fin de son attente et laisser partir quelques emails de plus.

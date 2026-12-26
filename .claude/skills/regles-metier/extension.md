# Règles métier : extension navigateur

Ces règles valent pour l'extension `dramatoons-browser-extension` (version 2.5.0 et suivantes), commune à Firefox et aux navigateurs Chromium.

### extension - base
1. L'extension s'utilise sur n'importe quel site : elle surligne, dans la page affichée, les titres des webtoons de la bibliothèque de l'utilisateur, avec leur note et leur dernier chapitre lu.
2. Elle fonctionne de la même façon sur Firefox, Chrome et les autres navigateurs basés sur Chromium. Elle s'appelle « Dramatoons Highlighter ».
3. Elle n'utilise que l'API de Dramatoons : aucune donnée de la page visitée n'est envoyée nulle part.

### extension - fenêtre
1. Un clic sur le bouton de l'extension ouvre sa fenêtre. En haut, le logo et « Dramatoons » ouvrent le site dans un nouvel onglet.
2. Déconnecté, la fenêtre affiche le formulaire de connexion : « Login », « Mot de passe », bouton « Se connecter ».
3. Connecté, elle affiche, dans cet ordre :
   - « Utilisateur : » et le login de l'utilisateur ;
   - « Webtoons suivis : » et le nombre de webtoons de sa bibliothèque, c'est-à-dire de webtoons que l'extension peut surligner ;
   - l'interrupteur « Extension activée : » de l'onglet courant ;
   - le bouton « Rafraîchir : », seulement si l'onglet est activé et que l'accès aux sites est accordé (voir « liste des webtoons » et « activation » 6) ;
   - le bouton « Déconnexion ».
4. Si l'API ne répond pas à l'ouverture de la fenêtre, celle-ci affiche « Erreur de connexion au serveur. », sans déconnecter l'utilisateur ; seul le message d'accès aux sites (« activation » 6) peut s'y ajouter.
5. Ouvrir la fenêtre fait un seul appel à l'API, `GET /me`, qui donne le login et ce nombre (`total`, compté comme la bibliothèque). La liste des webtoons n'est chargée que pour un onglet activé ; les appels qui ouvrent, prolongent ou ferment la session ne dépendent d'aucun onglet.
6. Sa présentation : cartes blanches sur fond gris clair, interrupteur et bouton « rafraîchir » verts, bouton de déconnexion rouge.

### extension - connexion
1. L'utilisateur se connecte avec son compte Dramatoons, avec les mêmes règles que sur le site (voir utilisateurs.md, « compte » 3 à 5).
2. Si la connexion est refusée, la fenêtre affiche le message de l'API pour un refus qu'elle reconnaît à son identifiant, quel que soit son code : compte désactivé (connexion.md, « compte désactivé » 1) ou mot de passe fuité (connexion.md, « mot de passe fuité » 1) ; pour tout autre refus, « Identifiants invalides. » ; après trop d'essais, le message de la règle « tentatives de connexion » 1 (connexion.md) ; si l'API ne répond pas ou est en erreur, « Erreur de connexion au serveur. ».
3. Après la connexion, aucun onglet n'est activé (voir règles 4 et 6) : chacun s'active avec son interrupteur.
4. La session se prolonge automatiquement (durées : utilisateurs.md, « compte » 6) : quand l'API refuse le jeton, qu'il ait expiré ou que l'API ait coupé la session (cas : utilisateurs.md, « compte » 6 et 7, « profil » 1 et 2 ; administration-utilisateurs.md, « administration » 5), l'extension tente un renouvellement ; s'il échoue (session expirée, arrivée à sa durée maximale ou coupée), l'utilisateur est déconnecté dans son navigateur comme par le bouton « Déconnexion » (règle 6) et doit se reconnecter. Si l'API refuse encore le jeton tout juste renouvelé, il est déconnecté de même, et la session est aussi fermée sur l'API.
5. La session est gardée à la fermeture du navigateur : l'utilisateur reste connecté jusqu'à sa déconnexion ou l'échec du renouvellement.
6. La déconnexion, demandée ou due à une session expirée, efface la session, retire le surlignage de tous les onglets activés, les désactive et oublie leur liste : après une reconnexion, avec le même compte ou un autre, aucun onglet ne surligne avant d'être réactivé, et la liste d'un utilisateur ne s'affiche jamais chez un autre.
7. La déconnexion demandée est immédiate dans le navigateur, puis ferme la session sur l'API, sans que l'utilisateur attende l'API ni voie de message : une copie de la clé de renouvellement ne sert plus, et une copie qui avait déjà servi est repérée (utilisateurs.md, « compte » 6) et coupée. Seule la session de ce navigateur est fermée, et une reconnexion immédiate n'est pas touchée. Limites acceptées :
   - un jeton déjà émis reste valable jusqu'à sa fin ;
   - si l'API ne répond pas à ce moment, ou si le navigateur est fermé juste après, la session reste ouverte sur l'API jusqu'à la fin prévue par « compte » 6, ou jusqu'à une coupure de toutes les sessions du compte ;
   - si l'API a oublié qu'une clé avait déjà servi (mémoire saturée), la copie n'est pas coupée ;
   - si une copie prolonge la session au même instant que la déconnexion, elle peut ne pas être repérée ni coupée.

### extension - activation
1. L'extension s'active onglet par onglet, avec l'interrupteur de sa fenêtre. Un nouvel onglet est désactivé.
2. Tant qu'un onglet n'est pas activé, l'extension n'y fait rien, même si l'utilisateur est connecté : aucun script dans la page, aucun appel à l'API.
3. L'activation surligne aussitôt la page. Déconnecté, l'extension ne surligne rien.
4. Un onglet activé le reste quand on y change de page ou qu'on recharge la page, jusqu'à ce qu'on le désactive ou qu'on le ferme. Chaque nouvelle page de l'onglet est surlignée.
5. La désactivation retire le surlignage de la page.
6. Si l'accès aux sites n'est pas accordé à l'extension (refusé ou retiré par l'utilisateur dans les réglages du navigateur), la fenêtre de l'extension le signale et propose de l'autoriser. Ce message s'affiche dans tous les cas, connecté ou non, même quand l'API ne répond pas : sur certains navigateurs, retirer l'accès aux sites peut aussi bloquer l'API. Tant que l'accès manque, un onglet désactivé ne peut pas être activé et « Rafraîchir » est caché : seule la désactivation d'un onglet activé reste possible.

### extension - liste des webtoons
1. Les webtoons surlignés sont ceux de la bibliothèque de l'utilisateur, sans autre filtre (règle identique à la bibliothèque, voir webtoons.md), quel que soit leur état, avec ou sans note ou chapitre lu.
2. La liste est chargée à l'activation d'un onglet et à chaque clic sur « rafraîchir », jamais à chaque page : les pages suivantes de l'onglet utilisent la liste déjà chargée.
3. « Rafraîchir » recharge la liste (après un changement fait sur le site : nouveau suivi, note, chapitre, état, titre), retire le surlignage de la page puis la surligne de nouveau, et met à jour le nombre de webtoons de la fenêtre.
4. La liste chargée pour un onglet est oubliée à sa désactivation, à sa fermeture et à la déconnexion (« connexion » 6) : l'extension ne la garde que pour les onglets activés.

### extension - surlignage
1. Chaque titre d'un webtoon, principal ou secondaire, est cherché dans le texte de la page, de la même façon. Le texte des scripts et des styles n'est pas lu.
2. La recherche ne tient compte ni de la casse, ni des accents, ni de la ponctuation (« solo leveling ragnarok » trouve « Solo Leveling : Ragnarök »).
3. Seuls des mots entiers sont surlignés : « Solo » ne surligne pas le début de « Solomon ». Un titre fait d'un mot courant (« Love », « Home ») est surligné partout où ce mot apparaît.
4. Le titre doit apparaître en entier dans le texte de la page, sauf s'il y est tronqué (règle 5). Un titre que le site coupe seulement à l'affichage (« … » ajouté par la mise en page, texte complet dans la page) est bien trouvé.
5. Un titre tronqué dans le texte de la page est surligné : un texte suivi de « ... » ou « … » (en fin de texte ou au milieu d'une phrase), qui est le début d'un titre plus long et fait au moins 10 lettres ou chiffres (espaces, casse, accents et ponctuation non comptés), même coupé au milieu d'un mot (« Solo Leveling: Rag… »). Sans « ... » ni « … », un début de titre n'est pas surligné. Si ce début correspond à plusieurs webtoons de la bibliothèque, il est quand même surligné, avec la couleur, la note et le chapitre du premier webtoon par ordre alphabétique. Un texte tronqué égal à un titre complet désigne le titre plus long qui le prolonge : « Solo Leveling… » désigne « Solo Leveling : Ragnarok » si la bibliothèque contient les deux ; s'il n'y a pas de titre plus long, c'est le titre complet qui est surligné.
6. Quand plusieurs titres se chevauchent au même endroit, c'est le plus long qui l'emporte : si la bibliothèque contient « Solo Leveling » et « Solo Leveling : Ragnarok », chacun est surligné là où il apparaît, avec sa propre note et son propre chapitre.
7. Le titre trouvé est surligné tel qu'il est écrit sur la page. La couleur du fond dépend de l'état du suivi, avec les couleurs du site : en cours en bleu, en pause en orange, pas intéressé en rouge, terminé en vert, et en gris si le webtoon n'a pas d'état. Le texte surligné est écrit en blanc, et le curseur prend la forme d'un point d'interrogation à son survol.
8. Juste après chaque titre surligné, une pastille blanche aux bords arrondis, en texte noir, affiche « ⭐ <note> 📌 <chapitre> ». Une valeur absente n'est pas affichée (« ⭐ 8 » ou « 📌 42 » seuls) ; s'il n'y a ni note ni chapitre, il n'y a pas de pastille.
9. Le même texte s'affiche en infobulle au survol du titre surligné, pour les sites qui coupent les titres à l'affichage et cachent ainsi la pastille. Sans note ni chapitre, il n'y a pas d'infobulle.
10. Le texte ajouté à la page après son chargement (défilement infini, page suivante chargée sans recharger l'onglet) est surligné lui aussi, au fur et à mesure, sans clic sur « rafraîchir » ni ralentissement visible de la page.
11. Un titre dans un lien est surligné, et le lien fonctionne toujours. Le surlignage ne change rien d'autre à la page : mise en page, texte des champs de saisie, liens.

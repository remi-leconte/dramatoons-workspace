# Règles métier : utilisateurs

### utilisateur - compte
1. Tout le monde peut créer un compte avec un login, un email et un mot de passe. Le login et l'email sont uniques.
2. Un nouveau compte a le rôle utilisateur (ROLE_USER), il est actif (user.publish = 1) et son email n'est pas vérifié (user.verified = 0).
3. On se connecte avec son login (pas son email) et son mot de passe.
4. Un compte désactivé (user.publish = 0) ne peut pas se connecter (message « Votre compte a été désactivé. »).
5. Un email non vérifié n'empêche pas de se connecter ni d'utiliser le site.
6. La session ne finit que si l'utilisateur ne revient pas, ou se déconnecte :
   - site : elle est gardée dans un cookie qu'aucun script de la page ne peut lire, toujours mémorisée (sans case « Se souvenir de moi »), et dure tant que l'utilisateur revient au moins une fois tous les 15 jours, sans durée maximale. Tous les onglets d'un navigateur partagent la même session : une déconnexion dans l'un vaut pour tous, qui l'affichent à leur prochaine action ; un onglet resté ouvert sans être connecté n'affiche une connexion faite dans un autre qu'une fois rechargé ;
   - extension : le jeton dure 15 min et se renouvelle automatiquement ; la session dure tant que l'extension sert au moins une fois tous les 15 jours, et au plus 60 jours après la connexion (même utilisée chaque jour, il faut alors se reconnecter). Chaque renouvellement remplace la clé de renouvellement : une clé déjà utilisée et présentée de nouveau est le signe d'une copie, et coupe cette session (pas les autres sessions du compte) ; la copie est notée dans le journal du serveur (login, nombre de sessions coupées, sans adresse IP), sans prévenir l'utilisateur.
   La déconnexion du site ne déconnecte pas l'extension, et inversement.
7. Un nouveau mot de passe, choisi depuis le profil ou par le lien de mot de passe oublié, coupe toutes les sessions du compte, celle qui l'a choisi comprise : chaque appareil doit se reconnecter. Après un changement depuis le profil, le site renvoie vers la page de connexion avec le message « Votre mot de passe a changé. Veuillez vous reconnecter. ». Un changement de rôle déconnecte l'utilisateur du site sur tous ses appareils (pas de l'extension) : il se reconnecte avec son nouveau rôle. Un changement d'email, ou l'envoi du lien de mot de passe oublié, ne coupe rien.
8. Les tentatives de connexion par mot de passe sont limitées, sur le site et dans l'extension ensemble (un seul compteur) : après 5 échecs en une minute sur un même login depuis une même adresse internet (en IPv6, un même réseau `/64`), ou 25 échecs en une minute depuis une même adresse tous logins confondus, les essais suivants sont refusés, même avec le bon mot de passe, avec le message « Trop de tentatives de connexion. Réessayez dans une minute. ». Le blocage se lève seul au bout de la minute ; aucun compte n'est verrouillé. Une connexion réussie remet à zéro le compteur de son login depuis cette adresse, pas celui de l'adresse. Le même compteur reçoit les mots de passe actuels faux tapés dans le profil (« profil » 1 et 2 ; un mot de passe actuel vide ne compte pas, puisque rien n'est essayé) : leur blocage a le message « Trop de tentatives. Réessayez dans une minute. », et un mot de passe actuel juste remet à zéro le compteur du login depuis cette adresse, comme une connexion réussie. Le blocage ne vise que les nouvelles connexions et les vérifications du mot de passe actuel : une session ouverte du site (reconnexion par « se souvenir de moi » comprise) ou de l'extension (requêtes et renouvellement) continue. Limite acceptée : des lecteurs qui partagent une même adresse (box, réseau d'entreprise, accès mobile) partagent la limite de 25.
9. Un nouveau mot de passe, choisi à l'inscription, depuis le profil ou par le lien de mot de passe oublié, fait de 15 à 1 000 caractères, comptés en caractères Unicode (une lettre accentuée ou un emoji simple compte pour un ; un emoji composé, comme un drapeau ou une couleur de peau, ou une lettre dont l'accent est tapé à part, en compte plusieurs) et ne doit pas figurer dans une fuite de données connue (base publique Have I Been Pwned) ; aucune autre règle (ni chiffre, ni majuscule, ni symbole imposés), et il est enregistré tel qu'il a été tapé, espaces compris. Messages : « Le mot de passe doit contenir au moins 15 caractères. », « Le mot de passe doit contenir au plus 1 000 caractères. », « Ce mot de passe figure dans une fuite de données connue : choisissez-en un autre. ». Si la base des fuites ne répond pas, répond en erreur ou répond trop lentement, le mot de passe est accepté sans cette vérification, et l'API le note dans son journal de sécurité. La connexion n'applique pas ces règles : un compte au mot de passe plus court ou fuité, choisi avant elles, se connecte toujours.

### utilisateur - vérification de l'email
1. Un lien de vérification, valable 1 h, est envoyé à l'inscription et à chaque changement d'email. Après un changement d'email, le compte repasse à « non vérifié ».
   - Le lien reste valable 1 h, même après avoir servi ou après l'envoi d'un autre lien : le réutiliser redit que l'email est vérifié.
   - Un changement d'email rend inutilisables les liens envoyés à l'ancienne adresse.
2. L'utilisateur peut redemander un lien depuis son profil. La réponse est la même, que l'email soit inconnu, déjà vérifié ou non : le site ne révèle pas si une adresse a un compte.

### utilisateur - mot de passe oublié
1. L'utilisateur saisit son email et reçoit un lien, valable 1 h, pour choisir un nouveau mot de passe. Si l'email est inconnu, le site ne le signale pas.
   - Un compte ne reçoit pas plus d'un lien toutes les 20 minutes : une demande plus rapprochée reçoit la même réponse, sans email.
   - Un lien ne sert qu'une fois : choisir un nouveau mot de passe, par le lien ou depuis le profil, rend inutilisables tous les liens déjà envoyés au compte. Un changement d'email, par l'utilisateur ou par un administrateur, aussi : un lien envoyé à l'ancienne adresse ne permet plus de prendre le compte.
2. Le nouveau mot de passe suit les règles de « compte » 9.
3. Le lien de mot de passe oublié et le lien de vérification de l'email sont indépendants : chacun ne sert qu'à son usage, et demander l'un n'invalide pas l'autre.

### utilisateur - profil
1. Un utilisateur, quel que soit son rôle, peut modifier son login, son email et son mot de passe. Changer de login, d'email ou de mot de passe demande son mot de passe actuel (sinon, une personne devant une session restée ouverte pourrait prendre le compte, directement ou par le lien de mot de passe oublié envoyé à son adresse, ou empêcher le titulaire de se connecter en changeant son login) ; le lien de mot de passe oublié ne le demande pas. Un mot de passe actuel faux ou vide ne modifie rien (ni mot de passe, ni login, ni email), avec le message « Le mot de passe actuel est incorrect. ». Un changement de login, par lui ou par un administrateur, coupe toutes les sessions du compte, sur le site et dans l'extension, celle qui l'a fait comprise : il doit se reconnecter avec le nouveau login. Revenir ensuite à l'ancien login ne rend pas ces sessions.
2. Un utilisateur peut supprimer son compte, depuis son profil, avec son mot de passe actuel (même message s'il est faux ou vide, et rien n'est supprimé) ; un administrateur aussi : l'administration ne supprime que le compte d'un autre. Ses suivis (webtoonUser) sont supprimés avec lui, et toutes ses sessions, sur le site et dans l'extension, sont coupées.
   - Un login libéré (changé ou supprimé) peut être pris par un nouveau compte, qui n'hérite d'aucune session de l'ancien.
3. Les webtoons qu'il a créés :
   - dépubliés et suivis par personne, ou uniquement par lui (voir webtoons.md, webtoon - base : règle 3) : ils sont supprimés ;
   - publiés, ou dépubliés mais suivis par au moins une autre personne : ils sont attribués au compte « Utilisateur supprimé » (créé à l'installation par `app:create-deleted-user`).
4. Le compte « Utilisateur supprimé » ne peut pas être supprimé.

### utilisateur - administration
1. Seuls les administrateurs ont accès à l'administration des utilisateurs (les modérateurs n'y ont pas accès).
2. Un administrateur peut lister, filtrer et trier les utilisateurs, et voir leurs suivis.
3. Un administrateur peut modifier le login, l'email et le rôle d'un utilisateur (un seul rôle : utilisateur, modérateur ou administrateur). Il ne peut pas modifier son mot de passe : il peut seulement lui envoyer l'email de mot de passe oublié (règle 4). Son propre login et son propre email, il les change depuis son profil, avec son mot de passe actuel (« profil » 1) : l'administration le refuse et renvoie vers le profil (« Pour changer votre propre login ou email, passez par votre profil. »).
4. Un administrateur peut envoyer à un utilisateur l'email de mot de passe oublié, et supprimer son compte. Il n'envoie pas de lien de vérification : seul un changement d'email en envoie un (voir « vérification de l'email » 1), et l'utilisateur peut le redemander depuis son profil.
5. Un administrateur peut activer ou désactiver un compte (user.publish). Un compte désactivé est refusé dès sa requête suivante, et ses sessions sont coupées : réactivé, il doit se reconnecter.
6. Le premier administrateur est créé en ligne de commande (`app:create-admin`).

### utilisateur - rôles
1. Trois rôles hiérarchiques : utilisateur < modérateur < administrateur. Chaque rôle a tous les droits du rôle inférieur.
2. Le modérateur a des droits étendus sur les webtoons (voir webtoons.md). Ce qu'il peut voir et faire des suivis des autres utilisateurs : voir webtoons.md, « webtoon - autres » 1. Sur les comptes, il n'a que les droits d'un utilisateur (voir « administration » 1).

### utilisateur - données visibles
1. Le login, le rôle le plus haut et la date de création d'un compte sont lisibles par tout utilisateur connecté (pas par un visiteur non connecté).
2. Toutes les autres informations (email, état de vérification, état du compte, liste des rôles, dates de modification et de dernière connexion) ne sont visibles que par l'utilisateur lui-même et les administrateurs.
3. Qui a accès à la liste des utilisateurs : voir « administration » 1 et 2.

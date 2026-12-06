# Règles métier : utilisateurs

### utilisateur - compte
1. Tout le monde peut créer un compte avec un login, un email et un mot de passe. Le login et l'email sont uniques.
2. Un nouveau compte a le rôle utilisateur (ROLE_USER), il est actif (user.publish = 1) et son email n'est pas vérifié (user.verified = 0).
3. On se connecte avec son login (pas son email) et son mot de passe.
4. Un compte désactivé (user.publish = 0) ne peut pas se connecter (message « Votre compte a été désactivé. »).
5. Un email non vérifié n'empêche pas de se connecter ni d'utiliser le site.
6. La session dure 1 h et se renouvelle automatiquement. Chaque renouvellement repart pour 30 jours : la session ne finit que si l'utilisateur ne revient pas pendant 30 jours.
7. Un nouveau mot de passe, choisi depuis le profil ou par le lien de mot de passe oublié, coupe toutes les sessions du compte, celle qui l'a choisi comprise : chaque appareil doit se reconnecter. Après un changement depuis le profil, le site renvoie vers la page de connexion avec le message « Votre mot de passe a changé. Veuillez vous reconnecter. ». Un changement d'email ou de rôle, ou l'envoi du lien de mot de passe oublié, ne coupe rien.

### utilisateur - vérification de l'email
1. Un lien de vérification, valable 1 h, est envoyé à l'inscription et à chaque changement d'email. Après un changement d'email, le compte repasse à « non vérifié ».
   - Le lien reste valable 1 h, même après avoir servi ou après l'envoi d'un autre lien : le réutiliser redit que l'email est vérifié.
   - Un changement d'email rend inutilisables les liens envoyés à l'ancienne adresse.
2. L'utilisateur peut redemander un lien depuis son profil. La réponse est la même, que l'email soit inconnu, déjà vérifié ou non : le site ne révèle pas si une adresse a un compte.

### utilisateur - mot de passe oublié
1. L'utilisateur saisit son email et reçoit un lien, valable 1 h, pour choisir un nouveau mot de passe. Si l'email est inconnu, le site ne le signale pas.
   - Un compte ne reçoit pas plus d'un lien toutes les 20 minutes : une demande plus rapprochée reçoit la même réponse, sans email.
   - Un lien ne sert qu'une fois : choisir un nouveau mot de passe, par le lien ou depuis le profil, rend inutilisables tous les liens déjà envoyés au compte. Un changement d'email, par l'utilisateur ou par un administrateur, aussi : un lien envoyé à l'ancienne adresse ne permet plus de prendre le compte.
2. Le nouveau mot de passe doit faire au moins 6 caractères.
3. Le lien de mot de passe oublié et le lien de vérification de l'email sont indépendants : chacun ne sert qu'à son usage, et demander l'un n'invalide pas l'autre.

### utilisateur - profil
1. Un utilisateur, quel que soit son rôle, peut modifier son login, son email et son mot de passe. Après un changement de login, il est déconnecté et doit se reconnecter.
2. Un utilisateur peut supprimer son compte. Ses suivis (webtoonUser) sont supprimés avec lui.
3. Les webtoons qu'il a créés :
   - dépubliés et suivis par personne, ou uniquement par lui (voir webtoons.md, webtoon - base : règle 3) : ils sont supprimés ;
   - publiés, ou dépubliés mais suivis par au moins une autre personne : ils sont attribués au compte « Utilisateur supprimé » (créé à l'installation par `app:create-deleted-user`).
4. Le compte « Utilisateur supprimé » ne peut pas être supprimé.

### utilisateur - administration
1. Seuls les administrateurs ont accès à l'administration des utilisateurs (les modérateurs n'y ont pas accès).
2. Un administrateur peut lister, filtrer et trier les utilisateurs, et voir leurs suivis.
3. Un administrateur peut modifier le login, l'email et le rôle d'un utilisateur (un seul rôle : utilisateur, modérateur ou administrateur). Il ne peut pas modifier son mot de passe : il peut seulement lui envoyer l'email de mot de passe oublié (règle 4).
4. Un administrateur peut envoyer à un utilisateur l'email de mot de passe oublié, et supprimer son compte. Il n'envoie pas de lien de vérification : seul un changement d'email en envoie un (voir « vérification de l'email » 1), et l'utilisateur peut le redemander depuis son profil.
5. Un administrateur peut activer ou désactiver un compte (user.publish). Un compte désactivé est refusé dès sa requête suivante, et ses sessions sont coupées : réactivé, il doit se reconnecter.
6. Le premier administrateur est créé en ligne de commande (`app:create-admin`).

### utilisateur - rôles
1. Trois rôles hiérarchiques : utilisateur < modérateur < administrateur. Chaque rôle a tous les droits du rôle inférieur.
2. Le modérateur a des droits étendus sur les webtoons (voir webtoons.md). Il voit les suivis de tous les utilisateurs (voir webtoons.md, suivis 1) mais ne peut pas les modifier. Sur les comptes, il n'a que les droits d'un utilisateur : pas d'accès à l'administration des utilisateurs.

### utilisateur - données visibles
1. Le login, le rôle le plus haut et la date de création d'un compte sont lisibles par tout utilisateur connecté (pas par un visiteur non connecté).
2. Toutes les autres informations (email, état de vérification, état du compte, liste des rôles, dates de modification et de dernière connexion) ne sont visibles que par l'utilisateur lui-même et les administrateurs.
3. La liste des utilisateurs (avec ses filtres et tris) n'est accessible qu'aux administrateurs.

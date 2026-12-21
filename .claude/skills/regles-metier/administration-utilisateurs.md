# Règles métier : administration des utilisateurs

### utilisateur - administration
1. Seuls les administrateurs dont l'email est vérifié ont accès à l'administration des utilisateurs (les modérateurs n'y ont pas accès ; voir utilisateurs.md, « vérification de l'email » 3).
2. Un administrateur peut lister, filtrer et trier les utilisateurs, et voir leurs suivis.
3. Un administrateur peut modifier le login, l'email (retrait compris) et le rôle d'un utilisateur (un seul rôle : utilisateur, modérateur ou administrateur). Dans la liste des utilisateurs, un compte sans email affiche un tiret à la place de l'adresse. Il ne peut pas modifier son mot de passe : il peut seulement lui envoyer l'email de mot de passe oublié (règle 4). Son propre login et son propre email, il les change depuis son profil, avec son mot de passe actuel (utilisateurs.md, « profil » 1) : l'administration le refuse et renvoie vers le profil (« Pour changer votre propre login ou email, passez par votre profil. »).
4. Un administrateur peut envoyer à un utilisateur l'email de mot de passe oublié (bouton grisé pour un compte sans email), et supprimer son compte. Il n'envoie pas de lien de vérification : seul un changement d'email en envoie un (voir utilisateurs.md, « vérification de l'email » 1), et l'utilisateur peut le redemander depuis son profil.
5. Un administrateur peut activer ou désactiver un compte (user.publish). Un compte désactivé est refusé dès sa requête suivante, et ses sessions sont coupées : réactivé, il doit se reconnecter.
6. Le premier administrateur est créé en ligne de commande (`app:create-admin`), avec un email non vérifié : il le vérifie depuis son profil (utilisateurs.md, « vérification de l'email » 2) avant d'accéder à l'administration.

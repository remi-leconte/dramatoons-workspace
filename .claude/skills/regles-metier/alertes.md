# Règles métier : alertes par email

### utilisateur - alertes
1. Un email d'alerte part à l'email du compte (toujours une adresse validée) après chacun de ces changements acceptés :
   - un nouveau mot de passe, choisi depuis le profil, par le lien de mot de passe oublié ou à la connexion quand l'actuel a fuité : « Votre mot de passe a été modifié » ;
   - un nouveau login, choisi par le lecteur depuis son profil ou par un administrateur : « Votre nom d'utilisateur a été modifié », qui donne le nouveau login.
2. L'alerte donne la date et l'heure du changement, à l'heure de Paris, même si elle part plus tard ; elle ne contient jamais le mot de passe. Elle dit d'utiliser le lien « Mot de passe oublié » de la page de connexion si ce n'est pas le lecteur qui a fait le changement. Quand un administrateur a changé le login, elle le dit, pour que le lecteur ne croie pas à un piratage, et l'invite à se connecter avec son nouveau login, sans le conseil du mot de passe oublié : le lecteur sait qui a fait le changement.
3. Chaque changement a sa propre alerte : un nouveau mot de passe et un nouveau login enregistrés ensemble en envoient deux. Un enregistrement qui ne change ni le mot de passe ni le login (changement d'email seul, changement de rôle ou d'état du compte) n'envoie pas d'alerte ; un changement d'email envoie ses propres avis (utilisateurs.md, « vérification de l'email » 1). Un changement refusé, quelle qu'en soit la raison, n'envoie rien. Une alerte n'est jamais retenue par une limite : c'est le changement qui l'est. Pendant une attaque, elle peut partir en retard (limites-emails.md, « plafond d'envoi »).
4. Si l'envoi échoue, le changement reste fait, sans erreur affichée, et l'alerte repart automatiquement pendant une quinzaine de minutes.
5. Un compte sans email ne reçoit aucune alerte ; ses changements sont faits quand même (limite acceptée). Un changement qui retire l'email en même temps n'envoie pas d'alerte : l'adresse retirée reçoit l'avis de retrait.
6. Limite acceptée : une alerte encore en attente d'envoi au moment d'un retour à la version précédente du site ne part pas, comme les avis d'adresse.

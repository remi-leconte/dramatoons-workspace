# Règles métier : webtoons

### webtoon - base
1. Tout utilisateur dont l'email est vérifié peut créer un webtoon (voir utilisateurs.md, « vérification de l'email » 3). Tout webtoon créé depuis le site est dépublié (webtoon.publish = 0), quel que soit le rôle : un modérateur/administrateur le publie ensuite depuis l'administration. L'API accepte toutefois qu'un modérateur/administrateur le crée directement publié, puisqu'il a le droit de le publier ; le site ne s'en sert pas (la fenêtre d'un webtoon n'envoie jamais la publication).
2. Un webtoon est une entrée dans la table webtoon et une ou plusieurs dans la table webtoonTitle. Il a obligatoirement un titre principal, qui peut être corrigé ou remplacé par un autre titre de ce webtoon, mais jamais supprimé seul. Un titre ne change jamais de webtoon. Ces règles valent pour tous les rôles. Aucun titre (principal ou secondaire) ne peut être vide ou fait uniquement d'espaces.
3. Si un utilisateur suit un webtoon cela signifie qu'il existe une entrée dans la table webtoonUser avec l'id du webtoon et l'id de l'utilisateur et qu'au moins 1 champ (rate, state ou bookmark) est renseigné. Un bookmark à 0 équivaut à un bookmark null.
   - Donner une note, un état ou un bookmark (différent de 0) à un webtoon crée l'entrée webtoonUser si elle n'existe pas.
   - Un utilisateur a au plus une entrée webtoonUser par webtoon, même après deux choix très rapprochés sur la vignette d'un webtoon pas encore suivi (les deux choix sont enregistrés, dans l'ordre, sans message) ou deux demandes simultanées (depuis deux onglets : la seconde est refusée, et sa vignette revient au choix précédent en affichant « Changement non enregistré. » ; le suivi apparaît au rechargement). L'API refuse un second suivi du même webtoon (« Vous suivez déjà ce webtoon. »).
   - Retirer la note, l'état et le bookmark (bookmark à 0 ou vide) supprime l'entrée webtoonUser : il n'existe jamais d'entrée webtoonUser vide. C'est le front qui envoie alors la suppression : l'API refuse (422) de vider un suivi.
4. Un utilisateur non connecté n'a accès à aucun webtoon.
5. Un webtoon peut être visible via : l'onglet bibliothèque, l'onglet catalogue, l'administration, les extensions navigateurs et la barre de recherche principale du site dans l'entête.
6. Dans ces règles, « modifier/supprimer un webtoon » porte sur la table webtoon (y compris sa couverture, champ image) et ses titres (webtoonTitle). Le suivi (webtoonUser) n'en fait pas partie. Le blocage de la couverture non plus : qui peut bloquer et débloquer est dit dans « couverture retirée à la demande d'un ayant droit » 1 et 3.
7. Le créateur d'un webtoon est l'utilisateur qui l'a créé. Personne ne peut créer un webtoon au nom d'un autre, ni le réattribuer ou le donner à quelqu'un d'autre. Seule exception : la suppression d'un compte (voir les règles utilisateurs).
8. La couverture d'un webtoon est une image JPEG de 1 Mo (1 000 000 octets) au maximum. Tout autre fichier est refusé, comme tout envoi vers un webtoon dont la couverture est bloquée (voir « couverture retirée à la demande d'un ayant droit »).
### webtoon - administration
1. Seuls les modérateurs ou administrateurs dont l'email est vérifié ont accès à l'administration des webtoons (voir utilisateurs.md, « vérification de l'email » 3). Qui a accès à l'administration des utilisateurs : voir administration-utilisateurs.md, « administration » 1. Dans l'administration des webtoons, un modérateur voit le login des lecteurs mais pas leur fiche.
2. Tous les webtoons sont visibles dans l'administration et les modo/admin ont un accès complet au webtoon (modification/suppression), sauf si sa couverture est bloquée (voir « couverture retirée à la demande d'un ayant droit » 2 et 4).
3. Les modérateurs/administrateurs peuvent publier/dépublier un webtoon (webtoon.publish), depuis l'administration seulement. Dans la bibliothèque, le catalogue et la recherche, la fenêtre d'un webtoon déjà enregistré leur propose un bouton « Administrer le webtoon », qui ouvre sa fiche dans l'administration.
4. En dehors de l'administration, un modérateur/administrateur a les mêmes droits qu'un utilisateur normal : il ne peut modifier/supprimer un webtoon que s'il en est le créateur (voir « modification/suppression »), et ne peut pas le publier/dépublier (règle 3). Exception : un administrateur garde le droit de supprimer un webtoon bloqué dont il est le créateur (voir « couverture retirée à la demande d'un ayant droit » 4). Cette règle est appliquée par le front : l'API ne sait pas d'où vient la requête, et accorde toujours à un modérateur/administrateur dont l'email est vérifié ses droits d'administration. Sans email vérifié, un modérateur/administrateur n'a que les droits d'un utilisateur, y compris dans l'API.
### webtoon - bibliothèque
1. Un utilisateur, quel que soit son rôle, ne verra dans l'onglet bibliothèque que les webtoons qu'il suit (voir webtoon - base: règle 3) et les webtoons, dépubliés, qu'il a créés (dans le cas où il ne les suit pas)
### webtoon - catalogue
1. Un utilisateur, quel que soit son rôle, ne verra dans l'onglet catalogue que les webtoons publiés (webtoon.publish = 1).
### webtoon - recherche
1. règles identiques au catalogue.
### webtoon - extension navigateur
1. règle identique à la bibliothèque.
### webtoon - modification/suppression
1. Seuls le créateur d'un webtoon dépublié et les modo/admin pourront le modifier/supprimer (webtoon, webtoonTitle), à condition que leur email soit vérifié (voir utilisateurs.md, « vérification de l'email » 3). Exception, pour cette règle comme pour le « cas spécifique » : la couverture et la suppression d'un webtoon dont la couverture est bloquée (voir « couverture retirée à la demande d'un ayant droit » 2 et 4).
2. Si le webtoon est publié alors le créateur ne pourra plus le modifier/supprimer (webtoon, webtoonTitle) et il apparaitra dans le catalogue et dans la bibliothèque de ceux qui le suivent.
### webtoon - couverture retirée à la demande d'un ayant droit
Les mentions légales et la FAQ promettent ce retrait ; le webtoon reste sur le site.
1. Seuls un modérateur ou un administrateur peuvent retirer et bloquer la couverture d'un webtoon, depuis sa fiche d'administration, même s'il n'en a pas. L'image est effacée du serveur ; si elle ne peut pas l'être, rien ne change et la fiche le dit.
2. Le blocage porte sur le webtoon, pas sur l'image : tant qu'il dure, personne ne peut envoyer de couverture à ce webtoon, quels que soient son rôle et l'image. Seuls ceux qui peuvent le modifier voient, à la place de l'envoi, la date et la raison du retrait.
3. Seul un administrateur peut lever le blocage. L'ancienne image ne revient pas.
4. Seul un administrateur peut supprimer un webtoon bloqué, car le supprimer effacerait le blocage. Exception : la suppression du compte de son créateur (voir utilisateurs.md).
5. Quand deux webtoons ont un titre en commun (principal ou secondaire, sans tenir compte des majuscules ni des accents) et qu'un seul est bloqué, la fiche d'administration de chacun le signale, avec un lien vers l'autre. Ce n'est qu'un avertissement : deux œuvres peuvent porter le même titre, et c'est le modérateur qui juge. Limite acceptée : un second webtoon de la même œuvre sans titre en commun n'est pas signalé.
6. Les droits cités ici demandent un email vérifié, comme toute l'administration.
### webtoon - cas spécifique (webtoon publié, suivi par quelqu'un d'autre que le créateur, puis dépublié)
1. Dans le cas où un utilisateur suit un webtoon dépublié et qu'il n'en est pas le créateur alors il le verra dans sa bibliothèque et pourra continuer à modifier les données de suivi.
2. Si au moins 1 utilisateur (autre que le créateur) suit un webtoon dépublié alors personne ne pourra modifier/supprimer le webtoon à part un modérateur/administrateur dont l'email est vérifié.
3. Si le webtoon est publié puis dépublié mais que personne d'autre que le créateur ne suit le webtoon alors le créateur peut continuer à le modifier/supprimer.
### webtoon - autres
1. Les données de la table webtoonUser ne doivent être visibles que par l'utilisateur concerné (webtoonUser.reader) et les modérateurs/administrateurs dont l'email est vérifié (voir utilisateurs.md, « vérification de l'email » 3). Seuls les totaux stockés dans webtoon (règle 2) en dérivent. Seul l'utilisateur concerné peut créer, modifier ou supprimer son suivi : personne d'autre, pas même un modérateur/administrateur.
2. La note moyenne et le nombre de lecteurs (webtoon.averageRating et webtoon.readersCount) sont recalculés à partir de tous les suivis à chaque modification d'un suivi, que le webtoon soit publié ou non. Ils sont visibles par tous ceux qui voient le webtoon. Un lecteur est un suivi dont l'état n'est pas « Pas intéressé » (break) ; la note moyenne porte sur toutes les notes.

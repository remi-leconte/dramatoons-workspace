# Règles métier : mesure de la fréquentation

Le site compte ses visites, sans cookie ni bandeau. Pourquoi ces choix, et pourquoi les statistiques sont anonymes : fiche [0040](../../../docs/decisions/0040-mesure-de-la-frequentation.md).

### fréquentation - ce qui est mesuré
1. Une visite est comptée avec le nom du site d'origine (jamais la page exacte), le navigateur, le système, la taille d'écran, le pays et la langue. Elle se termine après 8 heures sans rien de nouveau.
2. Toute page du site est comptée, sauf exceptions de « ce qui n'est pas mesuré ». Sur l'accueil, la page d'un visiteur, la bibliothèque et le catalogue sont comptés séparément.
3. Un webtoon publié est compté avec son titre quand un lecteur l'ouvre depuis une liste ou la recherche rapide.
4. Une page ou un webtoon rouvert pendant la même visite n'est compté qu'une fois.
5. Les visites (règle 1) et les contenus (règles 2 et 3) sont dans deux ensembles séparés : l'outil ne permet ni de filtrer ni de croiser l'un par l'autre. Ce qu'on peut encore deviner quand il n'y a presque aucune visite : fiche 0040, « Pourquoi ces statistiques sont anonymes ». Aucune statistique n'est reliée à un compte.
6. Seuls les appareils autorisés à ouvrir la recette peuvent lire les statistiques, avec le compte de l'administrateur. Elles sont gardées environ 750 jours.
7. Un échec de la mesure (outil arrêté, bloqueur de publicités) n'affiche rien et ne change rien au site.
### fréquentation - ce qui n'est pas mesuré
1. L'administration.
2. Une page dont le lien, reçu par email, contient un code secret, et une adresse qui n'existe pas.
3. Un webtoon dépublié, que seules quelques personnes peuvent voir, et un webtoon qui vient d'être créé.
4. Depuis une page des règles 1 et 2, rien n'est envoyé, même un webtoon ouvert par la recherche rapide.
5. L'extension.
6. Les robots connus.
7. L'accueil affiché quand la session se termine sur la bibliothèque ou le catalogue, par exemple par une déconnexion : le lecteur n'est pas venu le voir. Après une déconnexion depuis une autre page, l'accueil est compté.
### fréquentation - refus
1. Toute personne, avec ou sans compte, peut refuser d'être comptée, puis revenir sur ce choix, par un bouton de la politique de confidentialité. Après un refus, le site n'envoie plus rien.
2. Le navigateur retient ce choix, que la personne soit connectée ou non, jusqu'à ce que les données du site soient effacées, par elle ou par lui. Il est à refaire sur chaque navigateur.
3. Si le navigateur ne permet pas de le retenir, un message le dit près du bouton, et le choix vaut jusqu'au prochain chargement du site.
### fréquentation - politique de confidentialité
1. Elle dit ce qui est compté, ce qui sert à reconnaître une visite, ce qui est gardé et combien de temps. Une donnée ajoutée à la mesure, ou gardée plus longtemps, s'y annonce dans le même ticket.

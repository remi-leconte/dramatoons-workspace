# Livraison de l'extension (`extension/.github/workflows/livraison.yml`)
Déclenché par un tag `vX.Y.Z`, que Claude pose sur `main` à la demande de l'utilisateur. Refuse un tag d'une autre forme, un tag dont le commit n'est pas posé directement sur `main` (`git rev-list --first-parent` : fusion d'une PR relue), ou dont la version n'est pas celle du manifeste. Deux jobs :
- « Construction » (`contents: read`) : contrôles, `npm run ci`, `npm test`, zip de production transmis comme artefact ; cache npm désactivé (`package-manager-cache: false`), le zip ne dépend que du lockfile installé à neuf ;
- « Release GitHub » (`contents: write`, seul jeton en écriture) : n'installe ni n'exécute rien du dépôt, récupère le zip et crée la release du tag (notes générées par GitHub).

Actions épinglées sur un commit. Un tag déjà livré fait échouer la création de la release : supprimer d'abord la release dans GitHub pour relivrer. L'envoi sur le store de Mozilla reste manuel, depuis le zip de la release ; sur Chrome et les autres navigateurs Chromium, l'utilisateur installe ce zip lui-même.

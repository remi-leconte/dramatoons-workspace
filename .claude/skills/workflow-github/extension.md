# Workflow de l'extension navigateur

L'extension (`dramatoons-browser-extension`) n'a ni branche `release/*`, ni recette, ni déploiement automatiques : elle est publiée à la main sur les stores, par l'utilisateur.
- **Branches et PR** : la branche de ticket part de `main`, et sa PR vise `main`. Le cycle d'un ticket est le même (brouillon, `gh pr ready`, checks, fusion par Claude avec les PR liées des autres dépôts, l'API d'abord). Les PR vers `main` ont les checks `Vérifications`, `Tests` et « Relecture IA », tous obligatoires.
- **Version** : le champ Release d'un ticket de l'extension est la version du site avec laquelle elle sera publiée, et la version de `manifest.json` et de `package.json` est la même. Le premier ticket d'une nouvelle version la change dans les deux fichiers.
- **Statuts**, posés à la main : `In QA` par Claude à la fusion (l'utilisateur teste alors `main`), `Ready to Deploy` par l'utilisateur, `Done` par Claude quand l'utilisateur dit l'avoir publiée sur les stores.
- **Dépendance à l'API** : une version de l'extension qui utilise un changement de l'API ne se publie qu'après la mise en production de cette API.
- **Publication** : sur la demande de l'utilisateur (« je publie la X.Y.Z »), Claude vérifie que la version de `manifest.json` est `X.Y.Z` et qu'aucun ticket de l'extension de cette Release n'est avant `Ready to Deploy`, puis pose le tag `vX.Y.Z` sur `main` et le pousse (`git tag vX.Y.Z origin/main && git push origin vX.Y.Z`). S'il manque quelque chose, il le signale et ne pose rien.

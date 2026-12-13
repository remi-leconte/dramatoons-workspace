# 0005. Recette réservée aux appareils autorisés par VPN, plutôt que protégée par mot de passe

- **État** : acceptée
- **Date** : 2026-12-11
- **Tickets** : [dramatoons-workspace#18](https://github.com/remi-leconte/dramatoons-workspace/issues/18), [skeleton-reverse-proxy#1](https://github.com/remi-leconte/skeleton-reverse-proxy/issues/1) ; retrait de l'ancien mot de passe du site : [dramatoons-workspace#19](https://github.com/remi-leconte/dramatoons-workspace/issues/19)

## Contexte
La recette ([0001](0001-livraison-par-version.md)) fait tourner la version en cours de test, avant la production, sur le même serveur. Elle était ouverte à tout Internet, protégée seulement par un mot de passe commun demandé par le navigateur, que l'on pouvait essayer de deviner sans limite. Les couvertures des webtoons de la recette s'affichaient sans mot de passe pour qui connaissait leur adresse, et le site devait envoyer un en-tête particulier pour passer la protection. Les testeurs sont peu nombreux, avec des appareils connus (un PC et un téléphone).

## Critères du choix
- La recette est invisible depuis Internet, couvertures comprises.
- Rien à deviner : l'accès ne repose pas sur un mot de passe commun.
- Un appareil perdu ou volé se retire seul, sans changer l'accès des autres.
- La production et le reste de la navigation des testeurs ne changent pas.
- Application gratuite, sur PC comme sur téléphone.

## Options étudiées
- Mot de passe commun demandé par le navigateur (situation d'avant).
- VPN WireGuard entre le serveur et chaque appareil autorisé, la recette n'étant servie qu'aux adresses du tunnel.
- Autres moyens (liste d'adresses autorisées, certificat client, service d'accès d'un tiers) : non documentée.

## Décision
Un VPN WireGuard : chaque appareil autorisé a sa propre clé, et le proxy du serveur ne sert la recette qu'aux appareils connectés par le tunnel. Les noms de la recette ne désignent plus le serveur sur Internet, si bien que, sans le tunnel, la page ne se charge pas du tout : il n'y a plus rien à essayer. Le tunnel ne transporte que la recette : le reste de la navigation des testeurs, production comprise, passe comme avant, et l'application peut rester active en permanence. Le navigateur ne demande plus de mot de passe.

## Conséquences
- Un nouvel appareil doit être ajouté par un administrateur avant de voir la recette, même pour une démonstration rapide ; un appareil perdu en est retiré.
- La recette n'étant plus joignable depuis Internet, son certificat est obtenu par validation DNS, à part de celui de la production.
- Application désactivée, la recette semble en panne : c'est voulu.
- Le site n'envoie plus l'en-tête de l'ancienne protection ([dramatoons-workspace#19](https://github.com/remi-leconte/dramatoons-workspace/issues/19)).

## Avantages et inconvénients des options
### Mot de passe commun
- Avantage : rien à installer sur les appareils.
- Inconvénient : recette visible de tout Internet, mot de passe à deviner sans limite, couvertures exemptées, en-tête à faire envoyer par le site.

### VPN WireGuard
- Avantage : recette invisible depuis Internet ; une clé par appareil, retirable seule ; application gratuite, sur PC et téléphone.
- Inconvénient : une application à installer et un échange de clé par appareil ; un service de plus à tenir sur le serveur ; sur un réseau qui filtre certaines réponses DNS, un réglage du tunnel s'applique à toute la navigation de l'appareil.

### Autres moyens
- Non documentée.

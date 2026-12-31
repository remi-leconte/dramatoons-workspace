#!/bin/sh
# Toujours en succès : une faille ne bloque rien (docs/decisions/0019).

proprietaire=remi-leconte
age_max=$((2 * 24 * 3600))

a_signaler=non
lignes=""
raisons=""

ligne() {
    lignes="$lignes| **$1** : $2 | $3 |
"
}

# Lit des lignes « état nombre gravité » et donne les quatre cases de l'état demandé.
# Une faille sans gravité connue compte comme grave.
cases() {
    awk -v etat="$1" '
        $1 == etat {
            g = $3
            if (g == "moderate") g = "medium"
            if (g != "low" && g != "medium" && g != "critical") g = "high"
            n[g] += $2
        }
        END {
            split("low medium high critical", ordre, " ")
            for (i = 1; i <= 4; i++) {
                v = n[ordre[i]] + 0
                if (etat == "nouvelle" && v > 0) v = "**" v "**"
                printf "%s%s", (i > 1 ? " | " : ""), v
            }
        }'
}

partie() {
    [ -z "$2" ] || a_signaler=oui
    ligne "$1" étudiées "$(printf '%s\n' "$2" | cases étudiée)"
    ligne "$1" nouvelles "$(printf '%s\n' "$2" | cases nouvelle)"
}

illisible() {
    a_signaler=oui
    ligne "$1" étudiées "? | ? | ? | ?"
    ligne "$1" nouvelles "? | ? | ? | ?"
    raisons="$raisons- $1 : lecture impossible ($2).
"
}

# Alertes ouvertes seulement, dépendances de développement comprises : seules celles à faible impact sont classées
# auto_dismissed par la règle prédéfinie de GitHub
dependabot() {
    if ! failles=$(gh api "repos/$proprietaire/$2/dependabot/alerts?state=open&per_page=100" --paginate \
        --jq '.[] | "\(if (.assignees | length) > 0 then "étudiée" else "nouvelle" end) 1 \(.security_advisory.severity)"' 2>/dev/null); then
        illisible "$1" "alertes de GitHub illisibles"
        return
    fi
    partie "$1" "$failles"
}

# « 6 (1 high, 5 medium) » donne une ligne « état nombre gravité » par élément entre parenthèses
detail() {
    case $2 in
        *"("*) printf '%s\n' "$2" | sed 's/^[^(]*(//; s/)$//; s/, /\n/g' | sed "s/^/$1 /" ;;
    esac
}

api() {
    depot=$proprietaire/dramatoons-api
    if ! run=$(gh run list -R "$depot" --workflow failles.yml --branch main --status completed --limit 1 \
        --json databaseId,conclusion,startedAt --jq '.[0] // empty | "\(.databaseId) \(.conclusion) \(.startedAt)"' 2>/dev/null); then
        illisible API "vérifications illisibles"
        return
    fi
    if [ -z "$run" ]; then
        illisible API "aucune vérification en production"
        return
    fi
    set -- $run
    jour=$(date -d "$3" +%d/%m/%Y)
    if [ $(($(date +%s) - $(date -d "$3" +%s))) -gt $age_max ]; then
        illisible API "dernière vérification le $jour, à réactiver ou relancer"
        return
    fi
    if [ "$2" != success ]; then
        illisible API "vérification du $jour en échec, à relancer"
        return
    fi
    if ! message=$(gh api "repos/$depot/actions/runs/$1/jobs" --jq '.jobs[0].check_run_url | split("/") | last' 2>/dev/null |
        xargs -I{} gh api "repos/$depot/check-runs/{}/annotations" --jq '.[] | select(.title == "Failles") | .message' 2>/dev/null) ||
        [ -z "$message" ]; then
        illisible API "résultat de la vérification du $jour illisible"
        return
    fi
    decompte='[0-9]+( \([0-9]+ [a-z]+(, [0-9]+ [a-z]+)*\))?'
    if [ "$message" = 0 ]; then
        partie API ""
    elif printf '%s\n' "$message" | grep -Eqx "Étudiées : $decompte ; nouvelles : $decompte"; then
        etudiees=${message%% ; nouvelles : *}
        partie API "$(detail étudiée "$etudiees"; detail nouvelle "${message##* ; nouvelles : }")"
    # Ancienne forme, donnée par main jusqu'à la mise en production de la v2.15.0
    elif printf '%s\n' "$message" | grep -Eqx "$decompte"; then
        partie API "$(detail nouvelle "$message")"
    else
        illisible API "résultat de la vérification du $jour : $message"
    fi
}

dependabot Front dramatoons-front
api
# Dependabot ne lit que main, qui précède la publication de l'extension sur les stores
dependabot Extension dramatoons-browser-extension

if [ "$a_signaler" = oui ]; then
    printf '%s\n' "| Failles | Faible | Moyenne | Grave | Critique |" "| --- | --- | --- | --- | --- |"
    printf '%s' "$lignes"
    [ -z "$raisons" ] || printf '\n%s' "$raisons"
fi

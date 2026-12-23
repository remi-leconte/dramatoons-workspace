#!/bin/sh
# Toujours en succès : une faille ne bloque rien (docs/decisions/0019).

proprietaire=remi-leconte
age_max=$((2 * 24 * 3600))

en_clair() {
    awk '
        { n[$2] += $1 }
        END {
            split("critical high medium low inconnue", ordre, " ")
            libelle["critical"] = "critique"; libelle["high"] = "grave"; libelle["medium"] = "moyenne"
            libelle["low"] = "faible"; libelle["inconnue"] = "de gravité inconnue"
            n["medium"] += n["moderate"]
            texte = ""
            for (i = 1; i <= 5; i++) {
                g = ordre[i]
                if (n[g] > 0) {
                    mot = libelle[g]
                    if (n[g] > 1 && g != "inconnue") mot = mot "s"
                    texte = texte (texte == "" ? "" : ", ") n[g] " " mot
                }
            }
            print texte
        }'
}

a_signaler=non
morceaux=""

ajoute() {
    morceaux="$morceaux${morceaux:+ ; }$1"
}

# Alertes ouvertes seulement, dépendances de développement comprises : seules celles à faible impact sont classées
# auto_dismissed par la règle prédéfinie de GitHub
dependabot() {
    if ! gravites=$(gh api "repos/$proprietaire/$2/dependabot/alerts?state=open&per_page=100" --paginate \
        --jq '.[].security_advisory.severity' 2>/dev/null); then
        a_signaler=oui
        ajoute "$1 : décompte impossible (alertes de GitHub illisibles)"
        return
    fi
    if [ -z "$gravites" ]; then
        ajoute "$1 : aucune"
        return
    fi
    a_signaler=oui
    ajoute "$1 : $(printf '%s\n' "$gravites" | sort | uniq -c | en_clair)"
}

api() {
    depot=$proprietaire/dramatoons-api
    if ! run=$(gh run list -R "$depot" --workflow failles.yml --branch main --status completed --limit 1 \
        --json databaseId,conclusion,startedAt --jq '.[0] // empty | "\(.databaseId) \(.conclusion) \(.startedAt)"' 2>/dev/null); then
        a_signaler=oui
        ajoute "API : décompte impossible (vérifications illisibles)"
        return
    fi
    if [ -z "$run" ]; then
        a_signaler=oui
        ajoute "API : décompte impossible (vérification quotidienne pas encore en production)"
        return
    fi
    set -- $run
    jour=$(date -d "$3" +%d/%m/%Y)
    if [ $(($(date +%s) - $(date -d "$3" +%s))) -gt $age_max ]; then
        a_signaler=oui
        ajoute "API : décompte impossible (dernière vérification le $jour, à réactiver ou relancer)"
        return
    fi
    if [ "$2" != success ]; then
        a_signaler=oui
        ajoute "API : décompte impossible (vérification du $jour en échec, à relancer)"
        return
    fi
    if ! message=$(gh api "repos/$depot/actions/runs/$1/jobs" --jq '.jobs[0].check_run_url | split("/") | last' 2>/dev/null |
        xargs -I{} gh api "repos/$depot/check-runs/{}/annotations" --jq '.[] | select(.title == "Failles") | .message' 2>/dev/null) ||
        [ -z "$message" ]; then
        a_signaler=oui
        ajoute "API : décompte impossible (résultat de la vérification du $jour illisible)"
        return
    fi
    case $message in
        0)
            ajoute "API : aucune (vérifiée le $jour)"
            ;;
        [0-9]*"("*")")
            a_signaler=oui
            # « 61 (22 high, 11 low, 28 medium) » : une ligne « nombre gravité » par élément entre parenthèses
            ajoute "API : $(printf '%s\n' "$message" | sed 's/^[^(]*(//; s/)$//; s/, /\n/g' | en_clair) (vérifiée le $jour)"
            ;;
        "Vérification impossible ("*")")
            a_signaler=oui
            code=${message#*(}
            ajoute "API : décompte impossible (vérification du $jour sans résultat, ${code%)})"
            ;;
        *)
            a_signaler=oui
            ajoute "API : décompte impossible (résultat inattendu de la vérification du $jour : $message)"
            ;;
    esac
}

dependabot Front dramatoons-front
api
# Dependabot ne lit que main, qui précède la publication de l'extension sur les stores
dependabot "Extension (prochaine version)" dramatoons-browser-extension

if [ "$a_signaler" = oui ]; then
    echo "Failles ouvertes en production : $morceaux"
fi

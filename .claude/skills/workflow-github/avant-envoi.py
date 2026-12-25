#!/usr/bin/env python3
"""Contrôle d'un ticket avant de passer ses PR en relecture IA (skill workflow-github, étape 4).

Usage : avant-envoi.py <numéro du ticket fonctionnel dans dramatoons-workspace>
Sortie vide et code 0 si tout va bien ; une ligne par problème et code 1 sinon ; code 2 si l'argument est invalide ;
code 3 si le contrôle n'a pas pu se faire (gh absent ou en échec, réponse inattendue).
Mêmes critères que la collecte des PR liées de relecture.yml, pour annoncer ce que la relecture IA réclamera,
en plus strict sur deux points : la cible des PR de l'API et du front est comparée au champ Release de chaque sous-ticket,
et non à la release de la PR relue ; 50 sous-tickets sont lus, contre 20 dans relecture.yml.
"""
# Python 3.7 au minimum : avant, cette ligne arrête le script avec le code 1 sans rien avoir contrôlé.
from __future__ import annotations

import json
import re
import subprocess
import sys

PROPRIETAIRE = "remi-leconte"
NOMS_COURTS = {
    "api": "dramatoons-api",
    "front": "dramatoons-front",
    "extension": "dramatoons-browser-extension",
    "exploitation": "dramatoons-exploitation",
    "workspace": "dramatoons-workspace",
    "proxy": "skeleton-reverse-proxy",
}
LIVRES_PAR_RELEASE = {"dramatoons-api", "dramatoons-front"}
# Un numéro compte comme une PR annoncée quand le mot le plus proche avant lui, sur la ligne, est « PR » et non « ticket ».
# Limites : un numéro d'une liste à puces sous une ligne « PR liées : » n'est pas lu, et « PR #45, qui ferme front#300 »
# prend front#300 pour une PR annoncée ; un numéro juste après « ( », comme « PR (#45) », n'est pas lu
MOT_OU_REFERENCE = re.compile(
    r"\b((?i:PRs?)|(?i:tickets?|sous-tickets?))\b"
    r"|(?:(?:remi-leconte/)?(?i:(dramatoons-[a-z-]+|skeleton-reverse-proxy))|\b(?i:(" + "|".join(NOMS_COURTS) + r")))?(?<![/(])#(\d+)"
)


class ErreurGh(Exception):
    def __init__(self, message: str, introuvable: bool = False):
        super().__init__(message)
        self.introuvable = introuvable


def gh(*arguments: str, tolerer_erreurs: bool = False) -> str:
    """tolerer_erreurs : une requête GraphQL qui touche un sous-ticket non lisible échoue tout en renvoyant les données."""
    resultat = subprocess.run(["gh", *arguments], capture_output=True, text=True, encoding="utf-8")
    if resultat.returncode and not (tolerer_erreurs and resultat.stdout.strip()):
        erreur = resultat.stderr.strip()
        raise ErreurGh(f"gh {' '.join(arguments[:2])} : {(erreur.splitlines() or ['échec'])[0]}", bool(re.search(r"HTTP 4(04|10)", erreur)))
    return resultat.stdout


def sous_tickets(numero: str) -> tuple[list[tuple[str, int, str | None]], int]:
    """(dépôt, numéro, champ Release du projet) de chaque sous-ticket lisible, et le nombre de sous-tickets non lisibles."""
    # Au-delà de 50 sous-tickets, ceux qui ne sont pas lus sont annoncés comme non lisibles.
    requete = (
        f'{{repository(owner:"{PROPRIETAIRE}",name:"dramatoons-workspace"){{issue(number:{numero})'
        "{subIssuesSummary{total} subIssues(first:50){nodes{number repository{name} projectItems(first:10){nodes"
        "{project{number} fieldValueByName(name:\"Release\"){... on ProjectV2ItemFieldSingleSelectValue{name}}}}}}}}}"
    )
    ticket = (json.loads(gh("api", "graphql", "-f", f"query={requete}", tolerer_erreurs=True)).get("data") or {}).get("repository", {}).get("issue")
    if ticket is None:
        raise ErreurGh(f"dramatoons-workspace#{numero} introuvable")
    lus = []
    for n in filter(None, ticket["subIssues"]["nodes"]):
        releases = [i["fieldValueByName"]["name"] for i in filter(None, n["projectItems"]["nodes"]) if i["project"]["number"] == 4 and i["fieldValueByName"]]
        lus.append((n["repository"]["name"], n["number"], releases[0] if releases else None))
    return lus, ticket["subIssuesSummary"]["total"] - len(lus)


def cible_attendue(depot: str, release: str | None) -> str | None:
    if depot not in LIVRES_PAR_RELEASE:
        return "main"
    return f"release/{release}" if release else None


def prs_du_ticket(depot: str, numero: int, etat: str, cible: str | None) -> list[dict]:
    prs = json.loads(gh(
        "pr", "list", "-R", f"{PROPRIETAIRE}/{depot}", "--state", etat, "--limit", "1000",
        "--json", "number,headRefName,baseRefName,isCrossRepository,author,body",
    ))
    return [
        pr for pr in prs
        if re.match(rf"[a-z]+/#{numero}-", pr["headRefName"])
        and not pr["isCrossRepository"] and pr["author"]["login"] == PROPRIETAIRE
        and (pr["baseRefName"].startswith("release/") if cible is None else pr["baseRefName"] == cible)
    ]


def est_une_pr(depot: str, numero: str, cache: dict) -> bool | None:
    """None quand le numéro n'existe pas dans ce dépôt."""
    if (depot, numero) not in cache:
        try:
            cache[(depot, numero)] = gh("api", f"repos/{PROPRIETAIRE}/{depot}/issues/{numero}", "--jq", ".pull_request != null").strip() == "true"
        except ErreurGh as erreur:
            if not erreur.introuvable:
                raise
            cache[(depot, numero)] = None
    return cache[(depot, numero)]


def references_de_pr(depot: str, description: str) -> list[tuple[str, str]]:
    trouvees = []
    for ligne in description.splitlines():
        if ligne.lstrip().lower().startswith("refs"):
            continue
        dernier_mot = None
        for m in MOT_OU_REFERENCE.finditer(ligne):
            if m.group(1):
                dernier_mot = m.group(1)
            elif dernier_mot and dernier_mot.upper().startswith("PR"):
                trouvees.append(((m.group(2) or "").lower() or NOMS_COURTS.get((m.group(3) or "").lower(), depot), m.group(4)))
    return trouvees


def controle(fonctionnel: str) -> list[str]:
    problemes, cache = [], {}
    tickets, caches = sous_tickets(fonctionnel)
    if not tickets and not caches:
        problemes.append(f"dramatoons-workspace#{fonctionnel} n'a aucun sous-ticket : est-ce bien le ticket fonctionnel ?")
    if caches:
        problemes.append(f"{caches} sous-ticket(s) non lisible(s) avec ce compte gh : non contrôlé(s)")
    releases = sorted({release for depot, _, release in tickets if depot in LIVRES_PAR_RELEASE and release})
    if len(releases) > 1:
        problemes.append(f"sous-tickets de l'API et du front dans des versions différentes ({', '.join(releases)}) : la relecture IA réclamera leurs PR vers une seule release")
    for depot, numero, release in tickets:
        cible = cible_attendue(depot, release)
        if cible is None:
            problemes.append(f"{depot}#{numero} : champ Release vide dans le projet, cible de la PR non contrôlée")
        prs = prs_du_ticket(depot, numero, "open", cible)
        if not prs:
            fusionnees = prs_du_ticket(depot, numero, "merged", cible)
            if fusionnees:
                problemes.append(f"{depot}#{numero} : PR déjà fusionnée (#{fusionnees[0]['number']}), aucune ouverte : la relecture IA la réclamera")
            else:
                problemes.append(f"{depot}#{numero} : aucune PR ouverte vers {cible or 'une release'} (PR à ouvrir, ou à fermer et rouvrir vers la bonne cible, jamais recibler : relecture-ia.md du skill ci-livraison ; ou ticket à détacher)")
        elif len(prs) > 1:
            problemes.append(f"{depot}#{numero} : plusieurs PR ouvertes ({', '.join('#' + str(pr['number']) for pr in prs)})")
        for pr in prs:
            for cite, n in references_de_pr(depot, pr["body"]):
                nature = est_une_pr(cite, n, cache)
                if nature is None:
                    problemes.append(f"{depot} PR #{pr['number']} : la description cite {cite}#{n} comme une PR, mais ce numéro n'existe pas")
                elif not nature:
                    problemes.append(f"{depot} PR #{pr['number']} : la description annonce {cite}#{n} comme une PR, mais c'est un ticket")
    return problemes


def main() -> int:
    if len(sys.argv) != 2 or not sys.argv[1].isdigit():
        print(__doc__.strip(), file=sys.stderr)
        return 2
    try:
        problemes = controle(sys.argv[1])
    except ErreurGh as erreur:
        print(f"Contrôle impossible : {erreur}", file=sys.stderr)
        return 3
    except Exception as erreur:  # le code 1 doit toujours venir d'un contrôle fait
        print(f"Contrôle impossible : erreur inattendue ({type(erreur).__name__} : {erreur})", file=sys.stderr)
        return 3
    for probleme in problemes:
        print(probleme)
    return 1 if problemes else 0


if __name__ == "__main__":
    sys.exit(main())

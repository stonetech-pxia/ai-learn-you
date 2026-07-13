#!/bin/bash
# ============================================================================
#  Générateur de défis Git — recrée 10 dépôts dans un état problématique.
#  Usage :  bash generer.sh            → régénère TOUS les défis
#           bash generer.sh 03         → régénère uniquement le défi 03
# ============================================================================
set -e
cd "$(dirname "$0")"
RACINE="$(pwd)"

export GIT_AUTHOR_NAME="Camille Dupont"
export GIT_AUTHOR_EMAIL="camille@exemple.fr"
export GIT_COMMITTER_NAME="Camille Dupont"
export GIT_COMMITTER_EMAIL="camille@exemple.fr"

CIBLE="${1:-tous}"

# ---------- helpers ----------------------------------------------------------
init_depot() {            # init_depot <chemin>
  rm -rf "$1"; mkdir -p "$1"; cd "$1"
  git init -q
  git symbolic-ref HEAD refs/heads/main
  git config user.name "Camille Dupont"
  git config user.email "camille@exemple.fr"
  git config commit.gpgsign false
}
c() { git add -A; git commit -q -m "$1"; }   # commit rapide
faire() { [ "$CIBLE" = "tous" ] || [ "$CIBLE" = "$1" ]; }

# =============================================================================
# 01 — COMMITS FANTÔMES  (reflog)
# =============================================================================
if faire 01; then
echo "→ 01-commits-fantomes"
D="$RACINE/01-commits-fantomes"; mkdir -p "$D"; rm -rf "$D/depot" "$D/remote.git"
init_depot "$D/depot"
  echo "# Facturation" > README.md; c "chore: init du projet"
  echo "def total(l): return sum(l)" > facture.py; c "feat: calcul du total"
  echo "TVA = 0.20" >> facture.py;               c "feat(tva): ajoute le taux de TVA"
  echo "def ttc(h): return h*(1+TVA)" >> facture.py; c "feat(tva): calcul du montant TTC"
  echo "def remise(m,p): return m*(1-p)" >> facture.py; c "feat: applique les remises client"
  echo "# tests a venir" > test_facture.py;      c "test: squelette des tests"
  # Le "drame" : un reset --hard qui efface 4 commits de travail
  git reset -q --hard HEAD~4
  echo "note: j'ai voulu revenir en arriere..." > NOTES.txt
cd "$RACINE"
fi

# =============================================================================
# 02 — BRANCHE DISPARUE  (git fsck --lost-found, reflog effacé)
# =============================================================================
if faire 02; then
echo "→ 02-branche-disparue"
D="$RACINE/02-branche-disparue"; mkdir -p "$D"; rm -rf "$D/depot" "$D/remote.git"
init_depot "$D/depot"
  echo "# Moteur de recherche" > README.md; c "chore: init"
  echo "def index(): pass" > moteur.py;     c "feat: squelette de l'indexeur"
  git switch -q -c experimental/tri-rapide
  echo "def tri_rapide(t): ..." > tri.py;   c "feat: implemente le tri rapide O(n log n)"
  echo "def tri_rapide_v2(t): ..." > tri.py; c "perf: version optimisee du tri rapide"
  echo "# benchmarks: 12x plus rapide" > BENCH.md; c "docs: resultats des benchmarks"
  git switch -q main
  git branch -q -D experimental/tri-rapide
  # On efface le reflog : impossible de s'en sortir avec git reflog
  git reflog expire --expire=now --all
  echo "reste: retrouver le travail sur le tri rapide" > NOTES.txt
cd "$RACINE"
fi

# =============================================================================
# 03 — CONFLIT TRIPLE  (contenu + modify/delete + rename/edit)
# =============================================================================
if faire 03; then
echo "→ 03-conflit-triple"
D="$RACINE/03-conflit-triple"; mkdir -p "$D"; rm -rf "$D/depot" "$D/remote.git"
init_depot "$D/depot"
  printf 'timeout: 30\nretries: 3\nhost: localhost\n' > config.yml
  printf 'MIT License\nCopyright 2024\n' > LICENSE.txt
  printf 'def deploy():\n    print("v1")\n' > deploy.py
  c "chore: configuration initiale"

  git switch -q -c feature/production
  printf 'timeout: 120\nretries: 5\nhost: prod.exemple.fr\n' > config.yml
  printf 'def deploy():\n    print("v2 - production")\n    verifier_sante()\n' > deploy.py
  printf 'Apache License 2.0\nCopyright 2024-2025\n' > LICENSE.txt
  c "feat(prod): configuration de production"

  git switch -q main
  mkdir -p config
  printf 'timeout: 60\nretries: 3\nhost: staging.exemple.fr\ntls: true\n' > config/app.yml
  git rm -q config.yml
  git rm -q LICENSE.txt
  printf 'def deploy():\n    print("v1")\n    log("deploiement")\n' > deploy.py
  c "refactor: deplace la config et supprime LICENSE.txt"
cd "$RACINE"
fi

# =============================================================================
# 04 — HISTORIQUE SALE  (rebase -i : squash / reword / drop / reorder)
# =============================================================================
if faire 04; then
echo "→ 04-historique-sale"
D="$RACINE/04-historique-sale"; mkdir -p "$D"; rm -rf "$D/depot" "$D/remote.git"
init_depot "$D/depot"
  echo "# Panier" > README.md; c "chore: init"
  git switch -q -c feature/panier
  echo "class Panier: pass" > panier.py;             c "wip"
  echo "  def ajouter(self,a): ..." >> panier.py;    c "ajoute methode ajouter"
  echo "  def suprimer(self,a): ..." >> panier.py;   c "typo"
  echo "print('DEBUG panier')" > debug.py;           c "debug temporaire NE PAS GARDER"
  echo "  def total(self): ..." >> panier.py;        c "wip total"
  echo "  # corrige suprimer -> supprimer" >> panier.py; c "fix typo encore"
  echo "def tva(m): return m*1.2" > tva.py;          c "feat: calcul TVA"
  echo "  # oubli d'un espace" >> panier.py;         c "aaa"
cd "$RACINE"
fi

# =============================================================================
# 05 — FUITE DE SECRET  (réécriture d'historique)
# =============================================================================
if faire 05; then
echo "→ 05-secret-fuite"
D="$RACINE/05-secret-fuite"; mkdir -p "$D"; rm -rf "$D/depot" "$D/remote.git"
init_depot "$D/depot"
  echo "# API Paiement" > README.md;  c "chore: init"
  echo "import stripe" > paiement.py; c "feat: integration stripe"
  printf 'STRIPE_SECRET_KEY=FAUSSE_CLE_STRIPE_EXERCICE\nDB_PASSWORD=FAUX_MOT_DE_PASSE_EXERCICE\n' > .env
  c "feat: ajoute la configuration"
  echo "def charger(): ..." >> paiement.py; c "feat: fonction de charge"
  echo "def rembourser(): ..." >> paiement.py; c "feat: remboursements"
  echo "# tests" > test_paiement.py;   c "test: ajoute des tests"
  echo "def webhook(): ..." >> paiement.py; c "feat: webhook stripe"
cd "$RACINE"
fi

# =============================================================================
# 06 — CHASSE AU BUG  (git bisect sur 15 commits)
# =============================================================================
if faire 06; then
echo "→ 06-chasse-au-bug"
D="$RACINE/06-chasse-au-bug"; mkdir -p "$D"; rm -rf "$D/depot" "$D/remote.git"
init_depot "$D/depot"
  printf '#!/bin/sh\n# usage: sh calc.sh 2 3  -> 5\necho $(( $1 + $2 ))\n' > calc.sh
  echo "# Changelog" > CHANGELOG.md
  c "chore: init de la calculatrice"
  git tag -a v1.0.0 -m "Version 1.0.0 stable" -q 2>/dev/null || git tag -a v1.0.0 -m "Version 1.0.0 stable"
  for i in $(seq 1 6); do
    echo "- entree $i" >> CHANGELOG.md; c "docs: entree changelog $i"
  done
  # ⬇ le commit fautif, noyé au milieu
  printf '#!/bin/sh\n# usage: sh calc.sh 2 3  -> 5\necho $(( $1 + $2 + 1 ))\n' > calc.sh
  echo "- refonte interne" >> CHANGELOG.md
  c "refactor: simplifie la routine d'addition"
  for i in $(seq 7 14); do
    echo "- entree $i" >> CHANGELOG.md; c "docs: entree changelog $i"
  done
  # script de test NON versionné (survit aux checkouts de bisect)
  printf '#!/bin/sh\n# Renvoie 0 si OK, 1 si le bug est present\n[ "$(sh calc.sh 2 3)" = "5" ]\n' > test.sh
  chmod +x test.sh 2>/dev/null || true
  echo "test.sh" >> .git/info/exclude
cd "$RACINE"
fi

# =============================================================================
# 07 — MAUVAISE BASE  (rebase --onto)
# =============================================================================
if faire 07; then
echo "→ 07-mauvaise-base"
D="$RACINE/07-mauvaise-base"; mkdir -p "$D"; rm -rf "$D/depot" "$D/remote.git"
init_depot "$D/depot"
  echo "# App" > README.md; c "chore: init"
  echo "v1" > app.py;       c "feat: application de base"
  git switch -q -c dev
  echo "experimental_flag = True" > flags.py; c "feat(dev): flag experimental instable"
  echo "import broken_lib" > broken.py;       c "feat(dev): dependance non mergeable"
  git switch -q -c feature/export-pdf
  echo "def export_pdf(): ..." > export.py;   c "feat(export): generation PDF"
  echo "def entete(): ..." >> export.py;      c "feat(export): entete du document"
  echo "def pied(): ..." >> export.py;        c "feat(export): pied de page"
  git switch -q main
  echo "v2" > app.py; c "feat: refonte du coeur applicatif"
  git switch -q feature/export-pdf
cd "$RACINE"
fi

# =============================================================================
# 08 — HOTFIX À PORTER  (cherry-pick sélectif)
# =============================================================================
if faire 08; then
echo "→ 08-hotfix-a-porter"
D="$RACINE/08-hotfix-a-porter"; mkdir -p "$D"; rm -rf "$D/depot" "$D/remote.git"
init_depot "$D/depot"
  echo "# Boutique" > README.md; c "chore: init"
  printf 'def prix(p):\n    return p.ht * 1.2\n' > prix.py
  c "feat: calcul du prix TTC"
  git branch -q release/2.4
  # main continue d'evoluer
  echo "def nouvelle_ui(): ..." > ui.py;         c "feat: nouvelle interface (incompatible 2.4)"
  printf 'def prix(p):\n    if p.ht < 0: raise ValueError("prix negatif")\n    return p.ht * 1.2\n' > prix.py
  c "fix(securite): rejette les prix negatifs (CVE-2025-001)"
  echo "def analytics(): ..." > analytics.py;    c "feat: tracking analytics"
  echo "def beta(): ..." > beta.py;              c "feat: fonctions beta non testees"
cd "$RACINE"
fi

# =============================================================================
# 09 — PUSH DIVERGENT  (force-with-lease vs force)
# =============================================================================
if faire 09; then
echo "→ 09-push-divergent"
D="$RACINE/09-push-divergent"; mkdir -p "$D"; rm -rf "$D/depot" "$D/remote.git"
git init -q --bare "$D/remote.git"
# reflog actif cote serveur : indispensable pour restaurer apres un push --force
git -C "$D/remote.git" config core.logAllRefUpdates true
git -C "$D/remote.git" config user.name "Camille Dupont"
git -C "$D/remote.git" config user.email "camille@exemple.fr"

init_depot "$D/depot"
  echo "# Service" > README.md; c "chore: init"
  echo "def api(): ..." > api.py; c "feat: endpoint api"
  git remote add origin ../remote.git
  git push -q -u origin main
  git switch -q -c feature/cache
  echo "cache = {}" > cache.py;           c "wip cache"
  echo "def get(k): ..." >> cache.py;     c "wip get"
  echo "def set(k,v): ..." >> cache.py;   c "wip set"
  git push -q -u origin feature/cache
cd "$RACINE"

# un "collègue" pousse un commit sur la même branche
git clone -q "$D/remote.git" "$D/.tmp-collegue"
cd "$D/.tmp-collegue"
  git switch -q feature/cache
  echo "def invalider(k): ..." >> cache.py
  git add -A
  # les variables d'env priment sur git config : il faut les surcharger ici
  GIT_AUTHOR_NAME="Alex Martin"    GIT_AUTHOR_EMAIL="alex@exemple.fr" \
  GIT_COMMITTER_NAME="Alex Martin" GIT_COMMITTER_EMAIL="alex@exemple.fr" \
    git commit -q -m "feat(cache): ajoute l'invalidation - travail d'Alex"
  git push -q origin feature/cache
cd "$RACINE"; rm -rf "$D/.tmp-collegue"

# ...pendant que toi, tu réécris ton historique en local (sans le savoir)
cd "$D/depot"
  git reset -q --soft HEAD~3
  git commit -q -m "feat(cache): implemente le cache LRU"
cd "$RACINE"
fi

# =============================================================================
# 10 — LE GRAND MÉNAGE  (boss final : rebase + conflits + push)
# =============================================================================
if faire 10; then
echo "→ 10-le-grand-menage"
D="$RACINE/10-le-grand-menage"; mkdir -p "$D"; rm -rf "$D/depot" "$D/remote.git"
git init -q --bare "$D/remote.git"
git -C "$D/remote.git" config core.logAllRefUpdates true
git -C "$D/remote.git" config user.name "Camille Dupont"
git -C "$D/remote.git" config user.email "camille@exemple.fr"

init_depot "$D/depot"
  printf 'VERSION = "1.0"\nDEBUG = False\n' > settings.py
  printf 'def login(u, p):\n    return u == "admin"\n' > auth.py
  echo "# Auth service" > README.md
  c "chore: init du service d'authentification"
  git remote add origin ../remote.git
  git push -q -u origin main

  git switch -q -c feature/oauth
  printf 'def login(u, p):\n    return u == "admin"\n\ndef oauth_google():\n    pass\n' > auth.py
  c "wip oauth"
  echo "print('TOKEN DEBUG', token)" > debug_oauth.py; c "debug"
  printf 'def login(u, p):\n    return u == "admin"\n\ndef oauth_google():\n    return "token"\n' > auth.py
  c "oauth marche enfin"
  printf 'VERSION = "1.0"\nDEBUG = True\nOAUTH_CLIENT_ID = "1234"\n' > settings.py
  c "conf"
  echo "def oauth_github(): pass" >> auth.py; c "github aussi"
  echo "# oubli" >> auth.py; c "typo"
  git push -q -u origin feature/oauth

  # main a avancé entre-temps, sur les mêmes lignes
  git switch -q main
  printf 'VERSION = "2.0"\nDEBUG = False\nRATE_LIMIT = 100\n' > settings.py
  c "feat: passage en version 2.0 avec rate limiting"
  printf 'def login(u, p):\n    if not u or not p:\n        raise ValueError("champs requis")\n    return u == "admin"\n' > auth.py
  c "fix(securite): valide les champs de connexion"
  git push -q origin main
  git switch -q feature/oauth
cd "$RACINE"
fi

echo ""
echo "✅ Défis générés dans $RACINE"
